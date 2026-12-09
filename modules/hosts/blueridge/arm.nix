# ARM rips on blueridge (it has the drive) and drops finished rips straight
# into sideling's Jellyfin library over NFS. Raw rips, transcodes and
# unidentified discs stay local under /var/lib/arm.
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
        moviesDir = "/mnt/sideling/media/Movies";
        tvDir = "/mnt/sideling/media/TV Shows";
        musicDir = "/mnt/sideling/music";
      };
    };
}
