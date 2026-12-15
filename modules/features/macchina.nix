{ inputs, ... }:
{
  # A wrapped macchina, colored from twinight. macchina finds themes only
  # in $XDG_CONFIG_HOME/macchina/themes, so the wrapper points XDG_CONFIG_HOME
  # at a store dir holding its config and theme; it starts nothing else, so
  # nothing else sees that.
  flake.modules.nixos.base =
    { config, pkgs, ... }:
    let
      toml = pkgs.formats.toml { };
      base24 = inputs.twinight.lib.base24;
      configHome = pkgs.linkFarm "macchina-config" {
        "macchina/macchina.toml" = toml.generate "macchina.toml" {
          theme = "base24";
          show = [
            "Host"
            "Machine"
            "Kernel"
            "Distribution"
            "WindowManager"
            "Packages"
            "Terminal"
            "Uptime"
            "Processor"
            "ProcessorLoad"
            "Memory"
            "GPU"
            "DiskSpace"
          ];
        };
        "macchina/themes/base24.toml" = toml.generate "base24.toml" (
          base24.apps.macchina base24.themes.${config.base24.theme}
        );
      };
    in
    {
      environment.systemPackages = [
        (inputs.nix-wrapper-modules.lib.wrapPackage {
          inherit pkgs;
          package = pkgs.macchina;
          env.XDG_CONFIG_HOME = "${configHome}";
        })
      ];
    };
}
