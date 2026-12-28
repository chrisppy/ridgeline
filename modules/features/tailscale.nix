{ config, ... }:
let
  inherit (config.flake.meta.owner) username;
in
{
  flake.modules = {
    nixos.base = {
      # The tailnet in the topology diagram; the Tailscale interface isn't
      # one nix-topology finds by itself.
      topology.self.interfaces.tailscale0 = {
        network = "tailnet";
        type = "wireguard";
        virtual = true;
      };

      # tailscale0 is not a trusted interface: every tailnet device
      # (phones, anything shared in) would reach every port on every
      # host. Services meant for the tailnet open their own ports with
      # networking.firewall.interfaces.tailscale0 (sideling's NFS).
      services.tailscale =
        let
          flags = [
            "--operator=${username}"
            "--accept-dns=true"
          ];
        in
        {
          enable = true;
          extraUpFlags = flags;
          extraSetFlags = flags;
          openFirewall = true;
          useRoutingFeatures = "both";
        };
    };
  };
}
