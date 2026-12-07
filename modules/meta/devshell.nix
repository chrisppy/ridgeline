{ inputs, lib, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    {
      # Flake tooling (nix fmt, the devshell) uses unstable like the red-oxide
      # repos: devfmt's formatters come from this pkgs. Hosts still build from
      # nixpkgs.
      _module.args.pkgs = lib.mkForce inputs.nixpkgs-unstable.legacyPackages.${system};

      devShells.default = pkgs.mkShell {
        packages = [ pkgs.just ];
      };
    };
}
