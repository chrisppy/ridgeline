{ inputs, ... }:
{
  # A wrapped ripgrep with base24 colors, standing in for grep in fish and brush.
  # RIPGREP_CONFIG_PATH points every rg at the same config, so ripgrep-all
  # (which runs nixpkgs' rg) gets the colors too.
  flake.modules.nixos.base =
    { config, pkgs, ... }:
    {
      imports = [ inputs.nix-wrapper-modules.nixosModules.ripgrep ];

      wrappers.ripgrep = {
        enable = true;
        imports = [ inputs.twinight.wrapperModules.ripgrep ];
        base24 = { inherit (config.base24) theme; };
      };

      environment = {
        systemPackages = [ pkgs.ripgrep-all ];
        variables.RIPGREP_CONFIG_PATH = config.wrappers.ripgrep.constructFiles.renderedSettings.outPath;
      };

      wrappers.fish.shellAliases.grep = "rg";
    };
}
