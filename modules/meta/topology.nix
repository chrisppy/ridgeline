# A diagram of the hosts and how they connect, from their NixOS configurations
# (github.com/oddlama/nix-topology): `just topology` builds main.svg and
# network.svg into ./result. Each host fills in its own interfaces and
# services (meta/nixos.nix imports the module on all of them); this adds what
# the configurations can't know: the internet, the router and the networks.
{ inputs, self, ... }:
{
  imports = [ inputs.nix-topology.flakeModule ];

  perSystem =
    { system, ... }:
    {
      # A check, so CI's flake check renders it and catches a broken diagram.
      checks.topology = self.topology.${system}.config.output;

      topology = {
        # The install ISO isn't a machine on the network.
        nixosConfigurations = removeAttrs self.nixosConfigurations [ "iso" ];

        modules = [
          (
            { config, ... }:
            let
              inherit (config.lib.topology) mkConnection mkInternet mkRouter;
            in
            {
              networks = {
                home.name = "Home LAN";
                tailnet = {
                  name = "Tailnet";
                  cidrv4 = "100.64.0.0/10";
                };
              };

              nodes = {
                internet = mkInternet { connections = mkConnection "router" "wan"; };

                router = mkRouter "Router" {
                  interfaceGroups = [
                    [ "wan" ]
                    [
                      "lan1"
                      "lan2"
                      "wifi"
                    ]
                  ];
                  connections = {
                    lan1 = mkConnection "blueridge" "enp4s0";
                    lan2 = mkConnection "sideling" "enp3s0";
                    wifi = mkConnection "smoky" "wifi";
                  };
                  # Where the home network starts; the hosts pick it up from
                  # their connections.
                  interfaces.lan1.network = "home";
                };
              };
            }
          )
        ];
      };
    };
}
