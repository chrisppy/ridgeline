_: {
  # blueridge's own state on top of modules/features/preservation.nix.
  configurations.nixos.blueridge.module =
    { config, ... }:
    {
      preservation.preserveAt."/persist".directories = [
        # ARM's config, database, logs and rips in progress. With its
        # owner and mode, or preservation's rule (root, 0755) would fight
        # ARM's own tmpfiles rule for the same path.
        {
          directory = config.services.arm.dataDir;
          inherit (config.services.arm) user group;
          mode = "0750";
        }
        "/var/lib/birdland-gate" # the greeter's remembered user and session
        "/var/lib/bluetooth"
        # ACME certificates and account; reissuing every boot hits rate limits
        {
          directory = config.services.caddy.dataDir;
          inherit (config.services.caddy) user group;
          mode = "0750";
        }
        "/var/lib/cups"
        "/var/lib/ntfy-alerts"
      ];
    };
}
