{ config, inputs, ... }:
let
  inherit (config.flake.meta.owner) username;
in
{
  # A wrapped fish, colored from twinight: the login shell on sideling and
  # the ISO, and installed everywhere. It still
  # reads /etc/fish (NixOS's environment and completions), and starts
  # starship and defines yazi's `y`. Other features add their aliases with
  # wrappers.fish.shellAliases (bat, eza, grep).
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

        plugins = with pkgs.fishPlugins; [
          autopair
          done
        ];

        configFile.content = ''
          function gpa --description "Pull all git repos in subdirectories"
            for d in */
              git -C $d pull
            end
          end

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
      # The login shell unless a host picks another (brush on the pc hosts,
      # modules/features/brush.nix).
      users.users.${username}.shell = lib.mkDefault config.programs.fish.package;
    };
}
