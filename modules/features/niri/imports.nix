{ inputs, ... }:
{
  flake.modules.nixos.niri =
    { config, ... }:
    {
      imports = [
        inputs.niri-nix.nixosModules.default
        inputs.nix-wrapper-modules.nixosModules.niri
      ];
      nixpkgs.overlays = [
        inputs.niri-nix.overlays.niri-nix
      ];

      # The wrapper's package is the overlay's niri. Colors (focus ring,
      # borders, tabs) come from twinight.
      wrappers.niri = {
        imports = [ inputs.twinight.wrapperModules.niri ];
        base24 = { inherit (config.base24) theme; };
      };
    };
}
