{ inputs, ... }:
{
  # A wrapped yazi with its config, plugins and base24 theme in the store.
  # The `y` function in fish and brush (modules/features/fish.nix, brush.nix)
  # runs it.
  flake.modules.nixos.base =
    { config, pkgs, ... }:
    {
      imports = [ inputs.nix-wrapper-modules.nixosModules.yazi ];

      wrappers.yazi = {
        enable = true;
        imports = [ inputs.twinight.wrapperModules.yazi ];
        base24 = { inherit (config.base24) theme; };
        plugins = {
          inherit (pkgs.yaziPlugins) git;
        };
        settings.yazi.mgr = {
          show_hidden = false;
          show_symlink = true;
          sort_by = "natural";
          sort_dir_first = true;
          sort_sensitive = false;
          sort_reverse = false;
        };
      };
    };
}
