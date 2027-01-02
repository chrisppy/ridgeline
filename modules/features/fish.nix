{ inputs, ... }:
{
  # A wrapped fish, colored from twinight. Installed everywhere, but bash is
  # the login shell for now (modules/features/bash.nix); `fish` starts it.
  # It still reads /etc/fish: NixOS's environment, completions and the
  # aliases every shell shares (environment.shellAliases,
  # modules/features/aliases.nix). This file starts starship and defines
  # yazi's `y`.
  flake.modules.nixos.base =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.wrappers) starship;
    in
    {
      imports = [ inputs.nix-wrapper-modules.nixosModules.fish ];

      wrappers.fish = {
        imports = [ inputs.twinight.wrapperModules.fish ];
        base24 = { inherit (config.base24) theme; };

        # Keep reading /etc/fish: NixOS's PATH, environment and completions.
        flags."--no-config" = false;

        plugins = with pkgs.fishPlugins; [
          autopair
          done
        ];

        configFile.content = ''
          # yazi, changing to the directory it was left in.
          function y
            set -l tmp (mktemp -t "yazi-cwd.XXXXX")
            command yazi $argv --cwd-file="$tmp"
            if read -z cwd < "$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
              builtin cd -- "$cwd"
            end
            rm -f -- "$tmp"
          end

          if status is-interactive
            # starship's init calls the unwrapped binary, so it needs the
            # config path itself.
            if test "$TERM" != dumb
              set -gx STARSHIP_CONFIG ${starship.constructFiles."starship.toml".outPath}
              ${lib.getExe' starship.wrapper "starship"} init fish | source
            end
          end
        '';
      };

      programs.fish = {
        enable = true;
        package = config.wrappers.fish.wrapper;
      };
    };
}
