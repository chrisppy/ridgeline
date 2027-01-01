{ inputs, ... }: {
  flake.modules.nixos.design =
    { pkgs, ... }:
    {
      imports = [ inputs.freecad-flake.flakeModules.default ];

      # The flake's own build, which the red-oxide Cachix has. The module would
      # otherwise build it with this host's nixpkgs: a quarter of an hour, for
      # every change to that.
      programs.freecad.basePackage =
        inputs.freecad-flake.packages.${pkgs.stdenv.hostPlatform.system}.default;
    };
}
