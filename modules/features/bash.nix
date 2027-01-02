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
  # - fzf: Ctrl+R searches history, Ctrl+T picks files, Alt+C changes to a
  #   directory, and `**<Tab>` completes paths fuzzily. NixOS sets these up
  #   for fish too.
  # - Type the start of a command, then ↑/↓ to go through the history lines
  #   that start with it.
  # - One Tab lists every match, then Tab cycles through them, ignoring case.
  # - The aliases come from environment.shellAliases, shared with fish
  #   (modules/features/aliases.nix). This file adds yazi's `y` and starship.
  # - History is shared and kept long, with no duplicates. Typing a
  #   directory's name changes to it.
  # The readline and shopt settings are bash's own, so brush, which has its
  # own line editor, skips them.
  flake.modules.nixos.base =
    { config, lib, ... }:
    let
      inherit (config.wrappers) starship;
    in
    {
      programs.fzf = {
        keybindings = true;
        fuzzyCompletion = true;
      };

      programs.bash.interactiveShellInit = ''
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

          bind '"\e[A": history-search-backward'
          bind '"\e[B": history-search-forward'
          bind 'set show-all-if-ambiguous on'
          bind 'set completion-ignore-case on'
          bind 'set menu-complete-display-prefix on'
          bind 'set colored-completion-prefix on'
          bind 'TAB: menu-complete'
          bind '"\e[Z": menu-complete-backward'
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
      '';
    };
}
