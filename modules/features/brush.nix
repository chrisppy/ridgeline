{ inputs, ... }:
{
  # brush (github:reubeno/brush), a Bash-compatible shell in Rust, installed
  # next to fish for now: fish stays the login shell, and `brush` starts it.
  # The plan is to move from fish to brush eventually; until then the
  # aliases live in wrappers.fish.shellAliases and brush reads them from
  # there. It's from unstable because brush is young and moves quickly.
  #
  # The wrapper hands brush a config file and an rc file from the store.
  # NixOS keeps its interactive bash setup in /etc/bashrc, which brush
  # doesn't read (it looks for /etc/bash.bashrc), so the rc file sets up
  # what fish has: its aliases (wrappers.fish.shellAliases, so bat, eza and
  # grep's come along), `gpa`, yazi's `y` and starship. It then sources
  # ~/.brushrc, if there is one, for trying things out.
  flake.modules.nixos.base =
    {
      config,
      lib,
      pkgs,
      unstable,
      ...
    }:
    let
      inherit (config.wrappers) starship;
      toml = pkgs.formats.toml { };

      brushConfig = toml.generate "brush-config.toml" {
        ui.syntax-highlighting = true;
      };

      aliases = lib.concatLines (
        lib.mapAttrsToList (
          name: value: "alias ${name}=${lib.escapeShellArg value}"
        ) config.wrappers.fish.shellAliases
      );

      rcFile = pkgs.writeText "brushrc" ''
        ${aliases}
        # Pull all git repos in subdirectories.
        gpa() {
          local d
          for d in */; do
            git -C "$d" pull
          done
        }

        # yazi, changing to the directory it was left in.
        y() {
          local tmp cwd
          tmp=$(mktemp -t "yazi-cwd.XXXXX")
          command yazi "$@" --cwd-file="$tmp"
          cwd=$(cat -- "$tmp")
          if [[ -n $cwd && $cwd != "$PWD" && -d $cwd ]]; then
            builtin cd -- "$cwd"
          fi
          rm -f -- "$tmp"
        }

        # starship's init calls the unwrapped binary, so it needs the config
        # path itself.
        if [[ $TERM != dumb ]]; then
          export STARSHIP_CONFIG=${starship.constructFiles."starship.toml".outPath}
          eval "$(${lib.getExe' starship.wrapper "starship"} init bash)"
        fi

        if [[ -f ~/.brushrc ]]; then
          source ~/.brushrc
        fi
      '';

      brush = inputs.nix-wrapper-modules.lib.wrapPackage {
        inherit pkgs;
        package = unstable.brush;
        flags = {
          "--config" = "${brushConfig}";
          "--rcfile" = "${rcFile}";
        };
      };
    in
    {
      environment.systemPackages = [ brush ];
      # A valid login shell, for chsh or a terminal's shell setting. brush
      # has no passthru.shellPath, so name the path itself.
      environment.shells = [ "/run/current-system/sw/bin/brush" ];
    };
}
