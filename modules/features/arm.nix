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
      # Library dirs that are set, as host folder -> container folder.
      libraryMounts = lib.filter (m: m.host != null) [
        {
          host = cfg.moviesDir;
          container = "/home/arm/media/completed/movies";
        }
        {
          host = cfg.tvDir;
          container = "/home/arm/media/completed/tv";
        }
        {
          host = cfg.musicDir;
          container = "/home/arm/music";
        }
      ];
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
          description = "ARM's media tree: raw rips, transcodes and completed/.";
        };
        # Optional homes for finished rips (e.g. an NFS share). ARM sorts
        # completed jobs into completed/{movies,tv,unidentified}; these are
        # mounted over the first two, so unidentified discs stay local.
        moviesDir = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Host folder for finished movies (ARM's completed/movies).";
        };
        tvDir = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Host folder for finished shows (ARM's completed/tv).";
        };
        musicDir = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "Host folder for ripped CDs (ARM's /home/arm/music).";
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
              ]
              ++ map (m: "${m.host}:${m.container}") libraryMounts;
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

        # Order after the library folders' filesystems, but only want them:
        # a hard Requires= on an NFS mount that fails at boot (Tailscale not
        # up yet) fails ARM for good, with no retry. If a share is missing,
        # podman can't bind its folder, the start fails and Restart= tries
        # again until the share is back.
        systemd.services.podman-arm = {
          unitConfig = {
            WantsMountsFor = map (m: m.host) libraryMounts;
            StartLimitIntervalSec = 0;
          };
          serviceConfig = {
            Restart = lib.mkDefault "always";
            RestartSec = "30s";
          };
        };

        # Only ARM's local folders; library dirs belong to whoever serves them.
        systemd.tmpfiles.settings.arm =
          lib.genAttrs
            [
              cfg.dataDir
              "${cfg.dataDir}/logs"
              "${cfg.dataDir}/config"
              cfg.mediaDir
              "${cfg.mediaDir}/completed"
            ]
            (_: {
              d = {
                inherit (cfg) user;
                inherit (user) group;
                mode = "0755";
              };
            });
      };
    };
}
