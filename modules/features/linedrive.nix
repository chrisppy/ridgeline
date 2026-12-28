# linedrive: rips DVDs and Blu-rays with MakeMKV, encodes AV1 on the Arc GPU
# and files them for Jellyfin. Each disc waits for approval: run `linedrive`
# on the host (or over ssh -t) to check it. Jobs are announced on ntfy's
# `discs` topic.
{ config, inputs, ... }:
let
  owner = config.flake.meta.owner.username;
  inherit (config.flake.lib) mkDomain;
in
{
  flake.modules.nixos.linedrive =
    {
      config,
      pkgs,
      unstable,
      ...
    }:
    let
      inherit (config.sops) secrets;
      inherit (inputs.linedrive.packages.${pkgs.stdenv.hostPlatform.system}) handbrake-qsv;

      # 10-bit AV1 with Quick Sync, original audio, every track. A lower
      # quality number is better and bigger.
      av1 = quality: [
        "--encoder"
        "qsv_av1_10bit"
        "--quality"
        quality
        "--all-audio"
        "--aencoder"
        "copy"
        "--audio-fallback"
        "opus"
        "--all-subtitles"
        "--markers"
      ];
    in
    {
      imports = [ inputs.linedrive.nixosModules.default ];

      sops.secrets = {
        linedrive_omdb_key = { };
        linedrive_opensubtitles_key = { };
        makemkv_key = { };
        ntfy_alerts_token = { };
      };

      # Folders it makes in the library group-writable, so Sonarr and Radarr
      # (the media group on sideling) can add to them.
      systemd.services.linedrive.serviceConfig.UMask = "0002";

      services.linedrive = {
        enable = true;
        # As the owner, so files written over NFS to sideling carry the same
        # UID there.
        user = owner;
        group = "users";
        # MakeMKV deletes old releases from its server; unstable tracks the
        # current one.
        makemkvPackage = unstable.makemkv;
        # linedrive builds HandBrake from nixos-unstable, where ffmpeg 8.1.4
        # already has one of HandBrake's patches (A26), so it fails to apply.
        # The release still has 8.1.3. Drop this once linedrive's nixpkgs pin
        # has a HandBrake without that patch.
        handbrakePackage = handbrake-qsv.override {
          inherit (pkgs)
            handbrake
            libdrm
            libva
            libvpl
            ;
        };
        makemkvKeyFile = secrets.makemkv_key.path;
        # Where discs that TheDiscDb doesn't list are looked up.
        omdbKeyFile = secrets.linedrive_omdb_key.path;
        # Episodes whose numbers are only guesses are transcribed here and
        # compared with subtitles before they're filed.
        listen = {
          enable = true;
          opensubtitles.keyFile = secrets.linedrive_opensubtitles_key.path;
        };
        ntfy = {
          url = "https://${mkDomain "ntfy"}/discs";
          tokenFile = secrets.ntfy_alerts_token.path;
        };
        # 4K discs keep their original video.
        encode = {
          dvd = av1 "30";
          bluray = av1 "28";
        };
      };
    };
}
