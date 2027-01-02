_: {
  # fd, a faster `find` that skips .git and gitignored files. fzf's Ctrl+T
  # (files) and Alt+C (directories) use it too.
  flake.modules.nixos.base =
    { lib, pkgs, ... }:
    let
      fd = lib.getExe pkgs.fd;
    in
    {
      environment = {
        systemPackages = [ pkgs.fd ];
        variables = {
          FZF_DEFAULT_COMMAND = "${fd} --type f --hidden --exclude .git";
          FZF_CTRL_T_COMMAND = "${fd} --type f --hidden --exclude .git";
          FZF_ALT_C_COMMAND = "${fd} --type d --hidden --exclude .git";
        };
      };
    };
}
