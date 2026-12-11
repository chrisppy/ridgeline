_: {
  flake.modules.nixos.niri = {
    # Workspaces 1-9 exist from login, so Mod+1..9 always land on a real
    # one; niri still adds an empty one after them as they fill.
    wrappers.niri.settings.workspaces = builtins.listToAttrs (
      map (n: {
        name = toString n;
        value = _: { };
      }) (builtins.genList (i: i + 1) 9)
    );

    wrappers.niri.settings.layout = {
      gaps = 10;
      center-focused-column = "on-overflow";

      preset-column-widths = [
        { proportion = 1.0 / 3.0; }
        { proportion = 0.5; }
        { proportion = 2.0 / 3.0; }
        { proportion = 1.0; }
      ];
      default-column-width.proportion = 0.5;

      focus-ring.width = 2;
      border.width = 2;
    };
  };
}
