# linedrive rips on blueridge (it has the drive) and files into sideling's
# Jellyfin library over NFS. Rips in progress stay local under
# /var/lib/linedrive.
_: {
  configurations.nixos.blueridge.module = {
    # Automount so blueridge boots even if sideling is down.
    fileSystems."/mnt/sideling/media" = {
      device = "sideling:/stillhouse/data/media";
      fsType = "nfs";
      options = [
        "nfsvers=4.2"
        "x-systemd.automount"
        "noauto"
        "x-systemd.idle-timeout=600"
        "_netdev"
      ];
    };

    services.linedrive.library = {
      movies = "/mnt/sideling/media/Movies";
      shows = "/mnt/sideling/media/TV Shows";
    };
  };
}
