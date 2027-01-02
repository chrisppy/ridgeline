_: {
  # bash is the login shell for now (NixOS's default, users.defaultUserShell),
  # set up to work like fish did. fish and brush stay installed; `fish` or
  # `brush` starts them.
  #
  # Everything goes through NixOS's /etc/bashrc, which every interactive
  # bash reads, login or not: PATH and the environment, completion and
  # direnv's hook. brush reads it too (modules/features/brush.nix), so the
  # block below sets both up. `nix develop` starts bash with its own rc
  # file and skips all this.
  #
  # Like fish:
  # - ble.sh gives bash fish's autosuggestions (→ or Ctrl+F to accept),
  #   syntax highlighting and completion menus. It's bash-only, so brush,
  #   which highlights on its own, skips it.
  # - The aliases still live in wrappers.fish.shellAliases (so bat, eza and
  #   grep's come along), plus `gpa`, yazi's `y` and starship.
  # - History is shared and kept long, with no duplicates. Typing a
  #   directory's name changes to it.
  flake.modules.nixos.base =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.wrappers) starship;

      aliases = lib.concatLines (
        lib.mapAttrsToList (
          name: value: "alias ${name}=${lib.escapeShellArg value}"
        ) config.wrappers.fish.shellAliases
      );
    in
    {
      programs.bash.interactiveShellInit = lib.mkMerge [
        # ble.sh has to load first and attach last.
        (lib.mkBefore ''
          if [[ -z ''${BRUSH_VERSION:-} && $TERM != dumb ]]; then
            source ${pkgs.blesh}/share/blesh/ble.sh --attach=none
          fi
        '')

        ''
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

          if [[ -z ''${BRUSH_VERSION:-} ]]; then
            shopt -s autocd cdspell checkwinsize globstar histappend
          fi
          HISTSIZE=100000
          HISTFILESIZE=100000
          HISTCONTROL=ignoreboth:erasedups

          # starship's init calls the unwrapped binary, so it needs the config
          # path itself.
          if [[ $TERM != dumb ]]; then
            export STARSHIP_CONFIG=${starship.constructFiles."starship.toml".outPath}
            eval "$(${lib.getExe' starship.wrapper "starship"} init bash)"
          fi
        ''

        (lib.mkAfter ''
          if [[ ''${BLE_VERSION-} ]]; then
            ble-attach
          fi
        '')
      ];
    };
}
