{ config, ... }:
let
  inherit (config.flake.meta.owner) username;
  inherit (config.flake.lib) sopsFile;
in
{
  flake.modules.nixos.zwave =
    {
      config,
      unstable,
      ...
    }:
    let
      cfgFile = "zwave-js-keys.json";

      # Built with Node 24: Node 26, unstable's default now, refuses yargs'
      # extensionless ESM entry that the build's esm2cjs step loads with
      # require(). Drop this once unstable's zwave-js-server builds as is.
      zwave-js-server = unstable.zwave-js-server.override {
        buildNpmPackage = unstable.buildNpmPackage.override { nodejs = unstable.nodejs_24; };
      };
    in
    {
      users.groups.uucp.members = [
        "zwave-js"
        username
      ];
      sops = {
        secrets = {
          zwave-s0-legacy.sopsFile = sopsFile "sideling/zwave.yaml";
          zwave-s2-unauthenticated.sopsFile = sopsFile "sideling/zwave.yaml";
          zwave-s2-authenticated.sopsFile = sopsFile "sideling/zwave.yaml";
          zwave-s2-access-control.sopsFile = sopsFile "sideling/zwave.yaml";
        };
        templates.${cfgFile} = {
          mode = "0400";
          content = ''
            {
              "securityKeys": {
                "S0_Legacy": "${config.sops.placeholder.zwave-s0-legacy}",
                "S2_Unauthenticated": "${config.sops.placeholder.zwave-s2-unauthenticated}",
                "S2_Authenticated": "${config.sops.placeholder.zwave-s2-authenticated}",
                "S2_AccessControl": "${config.sops.placeholder.zwave-s2-access-control}"
              }
            }
          '';
        };
      };

      services.zwave-js = {
        enable = true;
        package = zwave-js-server;
        port = 3000;
        secretsConfigFile = config.sops.templates.${cfgFile}.path;
        serialPort = "/dev/serial/by-id/usb-Nabu_Casa_ZWA-2_80B54EE5E558-if00";
      };
    };
}
