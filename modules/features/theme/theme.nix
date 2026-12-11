{ inputs, ... }:

let
  base24 = inputs.twinight.lib.base24;
in
{
  # The theme: twinight's colors, plus the fonts, cursor, icons and
  # opacity the other features read from ridgeline.theme (set in the files
  # next to this one).
  flake.modules.nixos.base =
    { config, lib, ... }:
    let
      cfg = config.ridgeline.theme;
      inherit (lib) mkOption types;

      named =
        extra:
        types.submodule {
          options = {
            name = mkOption { type = types.str; };
            package = mkOption { type = types.package; };
          }
          // extra;
        };
      font = mkOption { type = named { }; };
      perPlace = type: mkOption { type = types.attrsOf type; };

      c = base24.getColors base24.themes.${config.base24.theme};
    in
    {
      imports = with inputs.twinight.nixosModules; [
        default
        gtksourceview
        nixos-icons
        plymouth
      ];

      options.ridgeline.theme = {
        fonts = {
          monospace = font;
          sansSerif = font;
          serif = font;
          emoji = font;
          sizes = perPlace types.ints.positive;
        };
        cursor = mkOption {
          type = named { size = mkOption { type = types.ints.positive; }; };
        };
        icons = mkOption { type = named { }; };
        opacity = perPlace (types.numbers.between 0 1);
      };

      config = {
        # The one place the theme is named: every feature colored by
        # twinight reads it.
        base24 = {
          theme = "birdland";
          # The `base24` style scheme for GtkSourceView editors, and the NixOS
          # logo in the theme's blues and cyans (the boot splash shows it).
          gtksourceview.enable = true;
          nixosIcons.enable = true;
        };

        fonts = {
          packages = lib.unique (
            map (f: f.package) (
              with cfg.fonts;
              [
                monospace
                sansSerif
                serif
                emoji
              ]
            )
          );
          fontconfig = {
            enable = true;
            defaultFonts = lib.mapAttrs (_: f: [ f.name ]) (removeAttrs cfg.fonts [ "sizes" ]);
          };
        };

        environment = {
          systemPackages = [
            cfg.cursor.package
            cfg.icons.package
          ];
          sessionVariables = {
            XCURSOR_THEME = cfg.cursor.name;
            XCURSOR_SIZE = toString cfg.cursor.size;
          };
        };

        # The virtual consoles' 16 colors, bright ones from base24's
        # bright accents.
        console.colors = with c; [
          base00
          base08
          base0B
          base0A
          base0D
          base0E
          base0C
          base05
          base03
          base12
          base14
          base13
          base16
          base17
          base15
          base07
        ];
      };
    };
}
