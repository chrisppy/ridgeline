_: {
  flake.modules.nixos.base = {
    # journald's default cap is 10% of the filesystem, up to 4G. 1G is weeks
    # of logs on these hosts, and keeps smoky's /persist and sideling's root
    # from filling up.
    services.journald.settings.Journal.SystemMaxUse = "1G";

    # Crash dumps go to /var/lib/systemd/coredump (`coredumpctl`). Keep a
    # handful, not gigabytes of old ones.
    systemd.coredump.settings.Coredump = {
      MaxUse = "1G";
      ExternalSizeMax = "512M";
      ProcessSizeMax = "512M";
    };
  };
}
