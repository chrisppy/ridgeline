{ inputs, ... }:
{
  flake.modules = {
    # Ghostty's terminfo everywhere, so a Ghostty session over ssh works on
    # any host (sideling included), like kitty's (modules/features/kitty.nix).
    nixos.base =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.ghostty.terminfo ];
      };

    # A wrapped Ghostty next to kitty, to try it out: its config is in the
    # store, colored from twinight, with the font and opacity from
    # ridgeline.theme. The wrapper patches the desktop entry and the D-Bus
    # and systemd activation files, so a window opened any of those ways
    # still gets this config. kitty stays niri's terminal (Mod+T).
    nixos.pc =
      { config, ... }:
      let
        inherit (config.ridgeline.theme) fonts opacity;
      in
      {
        imports = [ inputs.nix-wrapper-modules.nixosModules.ghostty ];

        wrappers.ghostty = {
          enable = true;
          imports = [ inputs.twinight.wrapperModules.ghostty ];
          base24 = {
            inherit (config.base24) theme;
            opacity = opacity.terminal;
          };
          settings = {
            font-family = fonts.monospace.name;
            font-size = fonts.sizes.terminal;
          };
        };
      };
  };
}
