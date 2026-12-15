{ inputs, ... }:
{
  # `unstable`: nixpkgs-unstable for this host, with its nixpkgs.config (so
  # unfree packages work there too), passed to every NixOS module as an
  # argument. One import per host, for the packages and modules that need
  # newer versions than the release.
  flake.modules.nixos.base =
    { config, pkgs, ... }:
    {
      _module.args.unstable = import inputs.nixpkgs-unstable {
        inherit (pkgs.stdenv.hostPlatform) system;
        inherit (config.nixpkgs) config;
      };
    };
}
