{ inputs, ... }:
{
  # A wrapped eza with a base24 theme.yml in the store, and the aliases Home
  # Manager's eza integration used to add to fish.
  flake.modules.nixos.base =
    { config, ... }:
    {
      imports = [ inputs.nix-wrapper-modules.nixosModules.eza ];

      wrappers.eza = {
        enable = true;
        imports = [ inputs.twinight.wrapperModules.eza ];
        base24 = { inherit (config.base24) theme; };
      };

      wrappers.fish.shellAliases = {
        ls = "eza";
        ll = "eza -l";
        la = "eza -a";
        lt = "eza --tree";
        lla = "eza -la";
        tree = "eza --tree";
      };
    };
}
