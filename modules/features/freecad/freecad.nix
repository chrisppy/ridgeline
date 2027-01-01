_: {
  flake.modules.nixos.design.programs.freecad = {
    enable = true;
    plugins = {
      fasteners = false;
      history = true;
      sheet-metal = false;
    };
    pythons = [
      (
        ps: with ps; [
          lxml
          requests
          pyjwt
          tzlocal
        ]
      )
    ];
    makeWrapperFlags = [
      "--set-default"
      "QT_FONT_DPI"
      "80"
    ];
    # userCfg (twinight colors) is in ./colors.nix.
  };
}
