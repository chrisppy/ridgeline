{ config, inputs, ... }:
let
  inherit (config.flake.lib) caddyTls mkDomain;
  domain = mkDomain "gym";
in
{
  # openGym (github.com/DuarteSantos8/openGym), a self-hosted workout and
  # body-weight tracker, natively with its own NixOS module (contrib/nix). It
  # is imported straight from the pinned source rather than through its flake,
  # so it builds with our nixpkgs instead of its 26.05 and flake-utils.
  flake.modules.nixos.opengym =
    { config, pkgs, ... }:
    let
      cfg = config.services.opengym;
      mcpPort = 3110;
    in
    {
      imports = [ "${inputs.opengym}/contrib/nix/opengym.nix" ];

      services.opengym = {
        enable = true;
        apiPort = 3010; # zwave-js-ui has 3000
        # Passkeys are bound to this hostname: changing it later invalidates
        # every passkey made on the old one.
        rpId = domain;
        origin = "https://${domain}";
        # A profile is the only way in; guest mode keeps everything in the
        # browser, out of the server and its backups.
        allowGuest = false;
        environment = {
          # The first profile made on this empty instance becomes its admin.
          # It's tailnet-only, so signup stays open; inviteOnly = true would
          # require invite codes from the admin dashboard.
          FIRST_USER_ADMIN = "1";
          # Only Caddy, on this host, talks to the API; trust the
          # X-Forwarded-For it adds for the sign-in rate limits.
          TRUST_PROXY = "1";
          # Shows the MCP address in Settings, and turns on the OAuth sign-in
          # MCP connectors use.
          MCP = "on";
        };
        # Users, passkeys, workouts and the session secret are all files in
        # cfg.dataDir (/var/lib/opengym): that directory is everything to back
        # up.
      };

      # MCP over HTTP at /mcp, for assistants on the tailnet (Claude Code,
      # Claude Desktop): upstream's src/http.js, which the module doesn't run
      # (its mcp.enable is the stdio server, for a client to spawn). It holds
      # no data: every request carries a scoped ogt_ token from Settings ->
      # API tokens, checked with the API, which does all reads and writes.
      systemd.services.opengym-mcp-http = {
        description = "openGym MCP over HTTP";
        after = [
          "network.target"
          "opengym-api.service"
        ];
        wantedBy = [ "multi-user.target" ];
        environment = {
          NODE_ENV = "production";
          MCP_PORT = toString mcpPort;
          OPENGYM_API_URL = "http://127.0.0.1:${toString cfg.apiPort}";
          # Browser pages from other origins are turned away.
          ORIGIN = cfg.origin;
        };
        serviceConfig = {
          ExecStart = "${pkgs.nodejs_26}/bin/node ${cfg.package.opengym-mcp}/lib/opengym-mcp/src/http.js";
          DynamicUser = true;
          Restart = "on-failure";
          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ProtectHome = true;
          PrivateTmp = true;
          PrivateDevices = true;
          ProtectKernelTunables = true;
          ProtectKernelModules = true;
          ProtectControlGroups = true;
          RestrictNamespaces = true;
          LockPersonality = true;
          SystemCallFilter = [
            "@system-service"
            "~@privileged"
          ];
        };
      };

      # The module serves no HTTP itself: the built app and its exercise media
      # are a store path, and /api goes to the API. One origin, for passkeys.
      services.caddy.virtualHosts.${domain}.extraConfig = ''
        ${caddyTls}
        encode zstd gzip
        handle /api/* {
          reverse_proxy 127.0.0.1:${toString cfg.apiPort}
        }
        # /mcp and /mcp/health.
        handle /mcp* {
          reverse_proxy 127.0.0.1:${toString mcpPort}
        }
        # The connector sign-in's OAuth discovery documents, answered by the API.
        @oauth path_regexp ^/\.well-known/(oauth-authorization-server|oauth-protected-resource|openid-configuration)(/mcp)?$
        handle @oauth {
          reverse_proxy 127.0.0.1:${toString cfg.apiPort}
        }
        handle {
          root * ${cfg.web.root}
          try_files {path} /index.html
          file_server
        }
      '';
    };
}
