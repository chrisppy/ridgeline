{ config, inputs, ... }:
let
  inherit (config.flake.meta.owner) username;
in
{
  # brush (github:reubeno/brush), a Bash-compatible shell in Rust. It's the
  # login shell on the pc hosts (blueridge, smoky); sideling and the ISO keep
  # fish, which stays installed everywhere. It's from unstable because brush
  # is young and moves quickly. The aliases still live in
  # wrappers.fish.shellAliases, so bat, eza and grep's come along.
  #
  # brush reads NixOS's setup the way bash does:
  # - A login shell reads /etc/profile, which sources /etc/bashrc (brush sets
  #   BASH_VERSION).
  # - Any other interactive shell reads /etc/bash.bashrc, which NixOS doesn't
  #   have (its bash reads /etc/bashrc), so that file just sources
  #   /etc/bashrc. Then ~/.bashrc and ~/.brushrc, if they exist.
  # /etc/bashrc brings NixOS's environment, completion and direnv's hook,
  # then runs the block below, which only brush runs (bash has no
  # BRUSH_VERSION).
  flake.modules.nixos = {
    base =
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

        programs.bash.interactiveShellInit = lib.mkAfter ''
          if [[ -n ''${BRUSH_VERSION:-} ]]; then
            ${aliases}
            # Typing `bash` starts brush too. Only at the prompt: scripts,
            # `#!/usr/bin/env bash` and anything else that runs bash still
            # get the real one. `command bash` skips the alias.
            alias bash=brush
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

            # starship's init calls the unwrapped binary, so it needs the
            # config path itself.
            if [[ $TERM != dumb ]]; then
              export STARSHIP_CONFIG=${starship.constructFiles."starship.toml".outPath}
              eval "$(${lib.getExe' starship.wrapper "starship"} init bash)"
            fi
          fi
        '';
      };

    # Over fish's (modules/features/fish.nix), which every host sets.
    pc =
      { lib, ... }:
      {
        users.users.${username}.shell = lib.mkForce "/run/current-system/sw/bin/brush";
      };
  };
}
