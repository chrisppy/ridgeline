{ inputs, ... }:
{
  # A wrapped zathura with its zathurarc in the store, colored from
  # twinight.
  flake.modules.nixos.pc =
    { config, ... }:
    {
      imports = [ inputs.nix-wrapper-modules.nixosModules.zathura ];

      wrappers.zathura = {
        enable = true;
        imports = [ inputs.twinight.wrapperModules.zathura ];
        base24 = {
          inherit (config.base24) theme;
          opacity = config.ridgeline.theme.opacity.applications;
        };
      };
    };
}
