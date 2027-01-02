{ inputs, ... }:
{
  # FreeCAD colored from twinight: its Dark or Light theme by the theme's
  # variant, recolored, plus the 3D view, sketcher, editor and workbenches.
  # merge sets these values at every launch and leaves the rest of
  # user.cfg to FreeCAD.
  flake.modules.nixos.design =
    { config, ... }:
    {
      programs.freecad = {
        userCfg = inputs.twinight.lib.base24.apps.freecad config.lib.base24.selected;
        cfgMode = "merge";
      };
    };
}
