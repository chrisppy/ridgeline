{ config, inputs, ... }:
let
  inherit (config.flake.lib) mkDomain sopsFile;
  domain = mkDomain "meals";
  port = 3120;
in
{
  # better-mealie-mcp (github.com/djwmarcx/better-mealie-mcp): Mealie's API as
  # MCP tools at https://meals.palmerlife.online/mcp, for assistants on the
  # tailnet (Claude Code).
  flake.modules.nixos.mealie-mcp =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      src = inputs.better-mealie-mcp;

      # fastmcp 3 needs mcp 1.x, and nixpkgs marks it broken with its default
      # mcp 2, so this package set has 1.x. Until fastmcp supports 2.
      python = pkgs.python3.override {
        self = python;
        packageOverrides = _: prev: {
          mcp = prev.mcp_1;
          # Not in the binary cache with that change, and its tests are slow
          # and flaky.
          fastmcp = prev.fastmcp.overridePythonAttrs { doCheck = false; };
        };
      };

      better-mealie-mcp = python.pkgs.buildPythonApplication {
        pname = "better-mealie-mcp";
        version = lib.removePrefix "v" (lib.fileContents "${src}/MEALIE_VERSION");
        pyproject = true;
        inherit src;
        build-system = [ python.pkgs.hatchling ];
        dependencies = with python.pkgs; [
          fastmcp
          httpx
          python-dotenv
        ];
        meta.mainProgram = "better-mealie-mcp";
      };
    in
    {
      sops = {
        secrets = {
          # From Mealie: Profile -> Manage API Tokens. It can do whatever that
          # user can.
          mealie_mcp_api_token.sopsFile = sopsFile "sideling/mealie.yaml";
          # What MCP clients send, checked by Caddy: `openssl rand -hex 32`.
          mealie_mcp_client_token.sopsFile = sopsFile "sideling/mealie.yaml";
        };
        templates = {
          "mealie-mcp-env" = {
            content = ''
              MEALIE_API_TOKEN=${config.sops.placeholder.mealie_mcp_api_token}
            '';
            restartUnits = [ "mealie-mcp.service" ];
          };
          "mealie-mcp-caddy-env" = {
            content = ''
              MEALIE_MCP_CLIENT_TOKEN=${config.sops.placeholder.mealie_mcp_client_token}
            '';
            restartUnits = [ "caddy.service" ];
          };
        };
      };

      systemd.services = {
        mealie-mcp = {
          description = "Mealie MCP over HTTP";
          after = [
            "network.target"
            "mealie.service"
          ];
          wantedBy = [ "multi-user.target" ];
          environment = {
            MEALIE_BASE_URL = "http://127.0.0.1:${toString config.services.mealie.port}";
            # Every tool's schema takes up context in the client, so only the
            # recipe ones. `households` adds meal plans and shopping lists.
            MEALIE_INCLUDE_TAGS = "recipes,organizers,foods,units,parser";
            MCP_HOST = "127.0.0.1";
            FASTMCP_CHECK_FOR_UPDATES = "off";
            HOME = "/tmp";
          };
          serviceConfig = {
            ExecStart = "${lib.getExe better-mealie-mcp} --http ${toString port}";
            EnvironmentFile = config.sops.templates."mealie-mcp-env".path;
            WorkingDirectory = "/tmp";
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

        caddy.serviceConfig.EnvironmentFile = [
          config.sops.templates."mealie-mcp-caddy-env".path
        ];
      };

      # Next to Mealie on its own domain. The server has no login of its own,
      # and acts as the Mealie user above for anyone who reaches it, so Caddy
      # asks for the client token.
      services.caddy.virtualHosts.${domain}.extraConfig = ''
        @mcp path /mcp /mcp/*
        handle @mcp {
          @denied not header Authorization "Bearer {env.MEALIE_MCP_CLIENT_TOKEN}"
          respond @denied 401
          reverse_proxy 127.0.0.1:${toString port}
        }
      '';
    };
}
