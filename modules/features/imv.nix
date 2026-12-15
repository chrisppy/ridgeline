{ inputs, ... }:
{
  # A wrapped imv, colored from twinight.
  flake.modules.nixos.pc =
    { config, ... }:
    {
      imports = [ inputs.nix-wrapper-modules.nixosModules.imv ];

      wrappers.imv = {
        enable = true;
        imports = [ inputs.twinight.wrapperModules.imv ];
        base24 = { inherit (config.base24) theme; };
      };
    };
}
