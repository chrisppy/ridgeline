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
    { config, unstable, ... }:
    let
      inherit (config.sops) secrets;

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
        arm_makemkv_key = { };
        ntfy_alerts_token = { };
        # linedrive_tmdb_key = { };
      };

      services.linedrive = {
        enable = true;
        # As the owner, so files written over NFS to sideling carry the same
        # UID there.
        user = owner;
        group = "users";
        # MakeMKV deletes old releases from its server; unstable tracks the
        # current one.
        makemkvPackage = unstable.makemkv;
        makemkvKeyFile = secrets.arm_makemkv_key.path;
        # Discs TheDiscDb doesn't list are looked up on TMDb. To turn that on,
        # add linedrive_tmdb_key to secrets.yaml and uncomment both lines.
        # tmdbKeyFile = secrets.linedrive_tmdb_key.path;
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
