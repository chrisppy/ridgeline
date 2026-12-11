{ inputs, ... }:

let
  base24 = inputs.twinight.lib.base24;
in
{
  # Helix's colors come from twinight, baked into the wrapped hx
  # (modules/features/helix).
  flake.modules.nixos.base =
    { config, ... }:
    {
      programs.rebar = {
        themes.base24 = base24.apps.helix {
          theme = base24.themes.${config.base24.theme};
          transparent = config.ridgeline.theme.opacity.terminal != 1.0;
        };
        settings.theme = "base24";
      };
    };
}
