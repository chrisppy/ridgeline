{ config, ... }:
let
  inherit (config.flake.lib) sopsFile;
in
{
  flake.modules.nixos.caddy =
    {
      config,
      pkgs,
      ...
    }:
    {
      sops.secrets.cloudflare-api-token.sopsFile = sopsFile "sideling/caddy.yaml";

      services.caddy = {
        enable = true;
        package = pkgs.caddy.withPlugins {
          plugins = [ "github.com/caddy-dns/cloudflare@v0.2.4" ];
          hash = "sha256-i43rOra4tvTQJzl9Zw+yQTLYwt37XxJWzsU9YG9Jev8=";
        };
      };

      networking.firewall.allowedTCPPorts = [
        80
        443
      ];

      systemd.services.caddy.serviceConfig.EnvironmentFile = [
        config.sops.secrets.cloudflare-api-token.path
      ];
    };
}
