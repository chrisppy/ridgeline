{ config, ... }:
let
  inherit (config.flake.meta.owner) username;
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

      # Home Assistant 2026.11 (zwave-js-server-python 0.75) needs server
      # schema 52; nixpkgs-unstable still ships 3.11.0 (schema 51). Drop this
      # once unstable has 3.12.0 or newer.
      zwave-js-server = unstable.zwave-js-server.overrideAttrs (_old: rec {
        version = "3.12.0";
        src = unstable.fetchFromGitHub {
          owner = "zwave-js";
          repo = "zwave-js-server";
          rev = version;
          hash = "sha256-jhHeQfWtDPEnSdA9/s6p04f++3JHMeC/AWsGNgWpv9o=";
        };
        npmDeps = unstable.fetchNpmDeps {
          name = "zwave-js-server-${version}-npm-deps";
          inherit src;
          hash = "sha256-BirJSLT6HbdD78RmS1Vyq+g4j0x4K8nKEdWeGDz+L3k=";
        };
      });
    in
    {
      users.groups.uucp.members = [
        "zwave-js"
        username
      ];
      sops = {
        secrets = {
          zwave-s0-legacy = { };
          zwave-s2-unauthenticated = { };
          zwave-s2-authenticated = { };
          zwave-s2-access-control = { };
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
