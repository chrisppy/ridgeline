# ARM rips on blueridge (it has the drive) and drops finished movies straight
# into sideling's Jellyfin library over NFS; TV goes to sideling's Rips/TV for
# Sonarr to number and file. Raw rips, transcodes and unidentified discs stay
# local under /var/lib/arm.
_: {
  configurations.nixos.blueridge.module =
    let
      mounts = {
        "/mnt/sideling/media" = "sideling:/stillhouse/data/media";
        "/mnt/sideling/music" = "sideling:/stillhouse/data/music";
      };
    in
    {
      # Automount so blueridge boots even if sideling is down.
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

      services.arm = {
        # ARM files finished jobs under completed/{movies,tv}; those become
        # symlinks into the library.
        completedDirs = {
          movies = "/mnt/sideling/media/Movies";
          # Staging for Sonarr's manual import (episodes need numbering).
          tv = "/mnt/sideling/media/Rips/TV";
        };
        musicDir = "/mnt/sideling/music";
      };
    };
}
