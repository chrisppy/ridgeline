# ARM rips on blueridge (it has the drive). Video rips are encoded to AV1
# on the B580 by arm-av1, which then moves them into sideling's Jellyfin
# library over NFS; CDs go straight there. Raw rips and unidentified discs
# stay local under /var/lib/arm.
_: {
  configurations.nixos.blueridge.module =
    let
      mounts = {
        "/mnt/sideling/media" = "sideling:/stillhouse/data/media";
        "/mnt/sideling/music" = "sideling:/stillhouse/data/music";
      };
    in
    {
      # Automount so blueridge boots (and ARM waits) even if sideling is down.
      fileSystems = builtins.mapAttrs (_: device: {
        inherit device;
        fsType = "nfs";
        options = [
          "nfsvers=4.2"
          "x-systemd.automount"
          "noauto"
          "x-systemd.idle-timeout=600"
          "_netdev"
        ];
      }) mounts;

      arm = {
        musicDir = "/mnt/sideling/music";
        av1 = {
          device = "/dev/dri/by-path/pci-0000:2d:00.0-render"; # B580
          moviesDir = "/mnt/sideling/media/Movies";
          tvDir = "/mnt/sideling/media/TV Shows";
        };
      };
    };
}
