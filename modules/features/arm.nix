# Automatic Ripping Machine: rips any disc put in the drive (Blu-ray/DVD
# through MakeMKV + HandBrake, CDs through abcde) and serves a web UI on
# :8080 (Tailscale only). Runs natively from chrisppy/arm-flake, so
# HandBrake gets the system's Intel drivers and encodes AV1 on the Arc GPU
# (ARM's container image is too old for Battlemage).
{ config, inputs, ... }:
let
  owner = config.flake.meta.owner.username;
in
{
  flake.modules.nixos.arm =
    { config, unstable, ... }:
    {
      imports = [ inputs.arm-flake.nixosModules.default ];

      # API and MakeMKV keys, merged into arm.yaml at start (root reads the
      # rendered file; it never enters the store).
      sops = {
        secrets = {
          arm_omdb_api_key = { };
          arm_makemkv_key = { };
        };
        templates."arm-secrets.yaml" = {
          restartUnits = [
            "arm-setup.service"
            "arm-ui.service"
          ];
          content = ''
            OMDB_API_KEY: "${config.sops.placeholder.arm_omdb_api_key}"
            MAKEMKV_PERMA_KEY: "${config.sops.placeholder.arm_makemkv_key}"
          '';
        };
      };

      # The web UI, on the tailnet only.
      networking.firewall.interfaces.tailscale0.allowedTCPPorts = [
        config.services.arm.settings.WEBSERVER_PORT
      ];

      services.arm = {
        enable = true;
        # As the owner, so rips written over NFS to sideling carry the same
        # UID there. The owner is already in cdrom, video and render.
        user = owner;
        group = "users";
        # MakeMKV deletes old releases from its server; unstable tracks the
        # current one (see the media feature).
        makemkvPackage = unstable.makemkv;
        secretsFile = config.sops.templates."arm-secrets.yaml".path;
        settings = {
          METADATA_PROVIDER = "omdb";
          # 10-bit AV1 on the GPU (QSV); lower -q is better and bigger.
          HB_ARGS_DVD = "--subtitle scan -F -e qsv_av1_10bit -q 30";
          HB_ARGS_BD = "--subtitle scan -F --subtitle-burned --audio-lang-list eng --all-audio -e qsv_av1_10bit -q 28";
        };
      };
    };
}
