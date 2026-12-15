{ inputs, ... }:
{
  # A wrapped bat with its config, base24 theme and cache in the store.
  # BAT_CONFIG_DIR and BAT_CACHE_PATH point every bat at them, so bat-extras
  # and the man pager (which run nixpkgs' bat) get the theme too.
  flake.modules.nixos.base =
    { config, pkgs, ... }:
    let
      bat = config.wrappers.bat.wrapper;
    in
    {
      imports = [ inputs.nix-wrapper-modules.nixosModules.bat ];

      wrappers.bat = {
        enable = true;
        imports = [ inputs.twinight.wrapperModules.bat ];
        base24 = { inherit (config.base24) theme; };
      };

      environment = {
        systemPackages = with pkgs.bat-extras; [
          batgrep
          batwatch
          prettybat
        ];
        variables = {
          inherit (bat) BAT_CONFIG_DIR;
          BAT_CACHE_PATH = "${bat}/bat-cache";
          MANPAGER = "sh -c 'col --no-backspaces --spaces | bat --language man'";
          MANROFFOPT = "-c";
          PAGER = "less";
        };
      };

      wrappers.fish.shellAliases = {
        cat = "bat --paging=never";
        less = "bat --paging=always";
        more = "bat --paging=always";
      };
    };
}
