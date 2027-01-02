{ inputs, ... }:
{
  # brush (github:reubeno/brush), a Bash-compatible shell in Rust, installed
  # everywhere to try out: `brush` starts it. bash is the login shell for
  # now (modules/features/bash.nix). It's from unstable because brush is
  # young and moves quickly.
  #
  # brush reads NixOS's setup the way bash does, so it gets the same
  # aliases, functions and prompt as bash (modules/features/bash.nix):
  # - A login shell reads /etc/profile, which sources /etc/bashrc (brush sets
  #   BASH_VERSION).
  # - Any other interactive shell reads /etc/bash.bashrc, which NixOS doesn't
  #   have (its bash reads /etc/bashrc), so that file just sources
  #   /etc/bashrc. Then ~/.bashrc and ~/.brushrc, if they exist.
  flake.modules.nixos = {
    base =
      { pkgs, unstable, ... }:
      let
        toml = pkgs.formats.toml { };

        brushConfig = toml.generate "brush-config.toml" {
          ui.syntax-highlighting = true;
        };

        brush = inputs.nix-wrapper-modules.lib.wrapPackage {
          inherit pkgs;
          package = unstable.brush;
          flags."--config" = "${brushConfig}";
        };
      in
      {
        environment.systemPackages = [ brush ];
        # A valid login shell. brush has no passthru.shellPath, so name the
        # path itself.
        environment.shells = [ "/run/current-system/sw/bin/brush" ];

        environment.etc."bash.bashrc".text = ''
          # For brush, which looks here; NixOS's bash reads /etc/bashrc.
          if [ -f /etc/bashrc ]; then
              . /etc/bashrc
          fi
        '';
      };
  };
}
