{ inputs, ... }:
{
  # Chromium with its toolbar colored from twinight, through NixOS's
  # Chromium policies.
  flake.modules.nixos.pc =
    { config, pkgs, ... }:
    let
      base24 = inputs.twinight.lib.base24;
    in
    {
      environment.systemPackages = [ pkgs.chromium ];

      programs.chromium = {
        enable = true;
        extraOpts.BrowserThemeColor = "#${(base24.getColors base24.themes.${config.base24.theme}).base00}";
      };
    };
}
