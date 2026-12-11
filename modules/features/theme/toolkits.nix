# GTK and Qt apps are colored by twinight (nixosModules.toolkits), with
# the icon theme, fonts and cursor from ridgeline.theme.
{ inputs, ... }:
{
  flake.modules.nixos = {
    # twinight writes the GTK settings to dconf, which GTK reads on
    # Wayland.
    base.programs.dconf.enable = true;

    pc =
      { config, ... }:
      let
        inherit (config.ridgeline.theme) cursor fonts icons;
        font = f: {
          inherit (f) name package;
          size = fonts.sizes.applications;
        };
      in
      {
        imports = [ inputs.twinight.nixosModules.toolkits ];

        base24 = {
          gtk.enable = true;
          qt.enable = true;
          toolkits = {
            iconTheme = { inherit (icons) name package; };
            font = font fonts.sansSerif;
            monospaceFont = font fonts.monospace;
            cursorTheme = { inherit (cursor) name package size; };
          };
        };
      };
  };
}
