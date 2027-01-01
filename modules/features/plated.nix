{ config, inputs, ... }:
let
  inherit (config.flake.lib) mkVHost sopsFile;
  port = 8480;
in
{
  # The Plate by Plate server (github.com/red-oxide/plate-by-plate): the food
  # log the iPhone app will sync with, and MCP tools to fill it in at
  # https://plate.palmerlife.online/mcp, for assistants on the tailnet (Claude
  # Code). It checks the client token itself, so Caddy only proxies.
  flake.modules.nixos.plated =
    { config, ... }:
    {
      imports = [ inputs.plate-by-plate.nixosModules.default ];

      sops.secrets = {
        # What assistants and the app send: `openssl rand -hex 32`.
        plated_client_token = {
          sopsFile = sopsFile "sideling/plated.yaml";
          restartUnits = [ "plated.service" ];
        };
        # From Mealie: Profile -> Manage API Tokens. It only reads recipes.
        plated_mealie_token = {
          sopsFile = sopsFile "sideling/plated.yaml";
          restartUnits = [ "plated.service" ];
        };
      };

      services = {
        # Everything it keeps is in /var/lib/private/plated.
        plated = {
          enable = true;
          inherit port;
          tokenFile = config.sops.secrets.plated_client_token.path;
          mealie = {
            url = "http://127.0.0.1:${toString config.services.mealie.port}";
            tokenFile = config.sops.secrets.plated_mealie_token.path;
          };
        };
        caddy.virtualHosts = mkVHost "plate" port;
      };

      # To start with Mealie up, though it runs fine without.
      systemd.services.plated.after = [ "mealie.service" ];
    };
}
