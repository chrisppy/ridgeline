{ config, ... }:
let
  inherit (config.flake.lib) mkSecret;
in
{
  flake.modules.nixos.caddy =
    {
      config,
      ...
    }:
    {
      sops.secrets.cloudflare-api-token = mkSecret "caddy" "cloudflare-api-token";

      services.caddy = {
        enable = true;
        # Caddy's admin API has no login, and by default any program on the
        # host can reach it on localhost:2019 and rewrite the sites. Reloads
        # need it, so keep it on a socket only Caddy's own user can open.
        globalConfig = ''
          admin unix//run/caddy/admin.sock
        '';
      };
      systemd.services.caddy.serviceConfig = {
        RuntimeDirectory = "caddy";
        RuntimeDirectoryMode = "0700";
      };

      networking.firewall.allowedTCPPorts = [
        80
        443
      ];

      # The certificate itself is in acme.nix.
      security.acme.defaults.environmentFile = config.sops.secrets.cloudflare-api-token.path;
    };
}
