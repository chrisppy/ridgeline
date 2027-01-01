{ config, inputs, ... }:
let
  inherit (config.flake.lib) mkDomain mkVHost sopsFile;
  name = "meals";
in
{
  flake.modules.nixos.mealie =
    { config, unstable, ... }:
    {
      # Run unstable's module with unstable's package: they change together
      # (3.31 moved libexec/init_db), so both come from the same nixpkgs.
      disabledModules = [ "services/web-apps/mealie.nix" ];
      imports = [ "${inputs.nixpkgs-unstable}/nixos/modules/services/web-apps/mealie.nix" ];

      sops = {
        secrets.mealie_secret_key.sopsFile = sopsFile "sideling/mealie.yaml";
        templates."mealie-env" = {
          content = ''
            SECRET_KEY=${config.sops.placeholder.mealie_secret_key}
          '';
        };
      };
      services = {
        mealie = {
          enable = true;
          package = unstable.mealie;
          credentialsFile = config.sops.templates."mealie-env".path;
          listenAddress = "127.0.0.1";
          port = 9000;
          settings = {
            BASE_URL = "https://${mkDomain name}";
            ALLOW_SIGNUP = "0";
            TOKEN_TIME = "48";
            TZ = config.time.timeZone;
            WORKERS_PER_CORE = "1";
            MAX_WORKERS = "4";
          };
        };
        caddy.virtualHosts = mkVHost name config.services.mealie.port;
      };
    };
}
