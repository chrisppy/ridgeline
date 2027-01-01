{ config, ... }:
let
  inherit (config.flake.meta.owner) username;
in
{
  flake.modules = {
    nixos.base =
      { lib, ... }:
      {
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
              # "client" can use exit nodes and subnet routes. Only a host that
              # offers them should forward packets (sideling, in its network.nix).
              useRoutingFeatures = lib.mkDefault "client";
            };
      };
  };
}
