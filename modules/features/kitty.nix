{ inputs, ... }:
{
  flake.modules = {
    # kitty's terminfo everywhere, so a kitty session over ssh works on any
    # host (sideling included). NixOS puts the system profile's terminfo on
    # TERMINFO_DIRS.
    nixos.base =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.kitty.terminfo ];
      };

    # A wrapped kitty with its kitty.conf in the store, colored from
    # twinight. The font and opacity come from ridgeline.theme.
    nixos.pc =
      { config, pkgs, ... }:
      let
        inherit (config.ridgeline.theme) fonts opacity;
      in
      {
        imports = [ inputs.nix-wrapper-modules.nixosModules.kitty ];

        # A fallback X terminal for XWayland apps that insist on one.
        environment.systemPackages = [ pkgs.xterm ];

        wrappers.kitty = {
          enable = true;
          imports = [ inputs.twinight.wrapperModules.kitty ];
          base24 = {
            inherit (config.base24) theme;
            opacity = opacity.terminal;
          };
          font = {
            inherit (fonts.monospace) name;
            size = fonts.sizes.terminal;
          };
        };
      };
  };
}
