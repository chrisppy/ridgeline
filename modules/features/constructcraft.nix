{ inputs, ... }:
{
  # ConstructCraft, a BIM app, and ccad, its command line and MCP server,
  # with twinight's colors built in as its dark palette (light, for a light
  # theme): pick that one in its preferences. The palette is compiled in, so
  # this is a build of its own, not the flake's cached one.
  flake.modules.nixos.design =
    { config, pkgs, ... }:
    {
      environment.systemPackages = [
        (inputs.constructcraft-flake.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
          palette = inputs.twinight.lib.base24.apps.constructcraft config.lib.base24.selected;
        })
      ];
    };
}
