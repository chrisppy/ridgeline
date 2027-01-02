_: {
  # Aliases for every shell. NixOS hands environment.shellAliases to bash
  # and brush (/etc/bashrc) and to fish (/etc/fish), so each one is defined
  # once. Other features add their own here too: bat's, eza's and grep's.
  # `gpa` is a small script rather than an alias or function, so it's the
  # same everywhere as well.
  flake.modules.nixos.base =
    { lib, pkgs, ... }:
    {
      environment = {
        shellAliases = {
          open = lib.getExe' pkgs.xdg-utils "xdg-open";
          ns = lib.getExe pkgs.nix-search-cli;
          "nf." = "nix fmt .";

          h = "history";
          c = "clear";

          # Git
          gs = "git status";
          ga = "git add";
          "ga." = "git add .";
          gch = "git checkout";
          gchb = "git checkout -b";
          gc = "git commit -s";
          gcm = "git commit -sm";
          gca = "git commit -sam";
          gb = "git branch";
          gp = "git push";
          gpl = "git pull";
        };

        systemPackages = [
          (pkgs.writeShellApplication {
            name = "gpa";
            runtimeInputs = [ pkgs.git ];
            text = ''
              # Pull every git repo in the current directory's subdirectories.
              for d in */; do
                git -C "$d" pull
              done
            '';
          })
        ];
      };
    };
}
