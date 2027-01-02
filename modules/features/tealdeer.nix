_: {
  # `tldr <command>`: short, practical examples instead of the man page.
  # Its config is in the store, and it refreshes its pages on its own
  # every week (into ~/.cache/tealdeer).
  flake.modules.nixos.base =
    { pkgs, ... }:
    let
      config = pkgs.writeTextDir "config.toml" ''
        [updates]
        auto_update = true
        auto_update_interval_hours = 168
      '';
    in
    {
      environment = {
        systemPackages = [ pkgs.tealdeer ];
        variables.TEALDEER_CONFIG_DIR = "${config}";
      };
    };
}
