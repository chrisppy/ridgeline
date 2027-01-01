_: {
  configurations.nixos.sideling.module = {
    networking = {
      hostId = "5954f78e";
      hostName = "sideling";
    };

    # Keeps packet forwarding on, in case this is the tailnet's subnet router or
    # exit node. That is chosen with `tailscale set`, not in this repo.
    services.tailscale.useRoutingFeatures = "both";

    systemd.network.networks."10-lan" = {
      matchConfig.Name = "enp3s0";
      networkConfig.DHCP = "ipv4";
    };
  };
}
