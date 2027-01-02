{ config, inputs, ... }:
let
  inherit (config.flake.lib) mkDomain mkVHost mkSecret;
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
        secrets.mealie_secret_key = mkSecret "mealie" "secret_key";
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

      # It fetches recipe pages from the internet. DynamicUser already gives it
      # a read-only system and a private /tmp; its data stays in
      # /var/lib/private/mealie.
      systemd.services.mealie.serviceConfig = {
        CapabilityBoundingSet = "";
        LockPersonality = true;
        PrivateDevices = true;
        ProtectClock = true;
        ProtectControlGroups = true;
        ProtectHome = true;
        ProtectHostname = true;
        ProtectKernelLogs = true;
        ProtectKernelModules = true;
        ProtectKernelTunables = true;
        ProtectProc = "invisible";
        RestrictAddressFamilies = [
          "AF_INET"
          "AF_INET6"
          "AF_NETLINK"
          "AF_UNIX"
        ];
        RestrictNamespaces = true;
        RestrictRealtime = true;
        SystemCallArchitectures = "native";
        SystemCallErrorNumber = "EPERM";
        SystemCallFilter = [ "@system-service" ];
      };
    };
}
