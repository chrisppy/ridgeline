# Automatic Ripping Machine: rips any disc put in the drive (Blu-ray/DVD
# through MakeMKV + HandBrake, CDs through abcde) and serves a web UI.
# ARM isn't in nixpkgs, so this runs upstream's image under podman.
{ config, ... }:
let
  owner = config.flake.meta.owner.username;
in
{
  flake.modules.nixos.arm =
    {
      config,
      lib,
      ...
    }:
    let
      cfg = config.arm;
      user = config.users.users.${cfg.user};
      uid = if user.uid != null then user.uid else 1000;
      gid = config.users.groups.${user.group}.gid;
    in
    {
      options.arm = {
        image = lib.mkOption {
          type = lib.types.str;
          # Bump by hand; tags: hub.docker.com/r/automaticrippingmachine/automatic-ripping-machine/tags
          default = "docker.io/automaticrippingmachine/automatic-ripping-machine:2.24.4";
          description = "ARM container image.";
        };
        drives = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ "sr0" ];
          description = "Optical drives (/dev names) to hand to ARM; see `lsscsi -g`.";
        };
        user = lib.mkOption {
          type = lib.types.str;
          default = owner;
          description = "Host user that owns ARM's files (passed as ARM_UID/ARM_GID).";
        };
        dataDir = lib.mkOption {
          type = lib.types.str;
          default = "/var/lib/arm";
          description = "ARM's home (raw rips, transcodes in progress, database).";
        };
        mediaDir = lib.mkOption {
          type = lib.types.str;
          default = "${cfg.dataDir}/media";
          description = "Where finished movies and shows land.";
        };
        musicDir = lib.mkOption {
          type = lib.types.str;
          default = "${cfg.dataDir}/music";
          description = "Where ripped CDs land.";
        };
        port = lib.mkOption {
          type = lib.types.port;
          default = 8080;
          description = "Host port for the web UI (localhost and Tailscale only).";
        };
      };

      config = {
        # MakeMKV inside the container reaches drives through /dev/sg*.
        boot.kernelModules = [ "sg" ];

        virtualisation = {
          podman.enable = true;
          oci-containers = {
            backend = "podman";
            containers.arm = {
              inherit (cfg) image;
              # Port isn't in the firewall; Tailscale is a trusted interface.
              ports = [ "${toString cfg.port}:8080" ];
              environment = {
                ARM_UID = toString uid;
                ARM_GID = toString gid;
                TZ = config.time.timeZone;
              };
              volumes = [
                "${cfg.dataDir}:/home/arm"
                "${cfg.dataDir}/logs:/home/arm/logs"
                "${cfg.dataDir}/config:/etc/arm/config"
                "${cfg.mediaDir}:/home/arm/media"
                "${cfg.musicDir}:/home/arm/music"
              ];
              # Upstream's start_arm_container.sh runs privileged: ARM runs its
              # own udev rule to notice disc inserts and needs raw SCSI access.
              # /dev/dri gives HandBrake QuickSync on the Arc GPU.
              extraOptions = [
                "--privileged"
                "--device=/dev/dri:/dev/dri"
              ]
              ++ map (d: "--device=/dev/${d}:/dev/${d}") cfg.drives;
            };
          };
        };

        systemd.tmpfiles.settings.arm =
          lib.genAttrs
            [
              cfg.dataDir
              "${cfg.dataDir}/logs"
              "${cfg.dataDir}/config"
              cfg.mediaDir
              cfg.musicDir
            ]
            (_: {
              d = {
                inherit (cfg) user;
                group = user.group;
                mode = "0755";
              };
            });
      };
    };
}
