{ config, ... }:
{
  configurations.nixos.blueridge.module = {
    imports = with config.flake.modules.nixos; [
      autoupgrade
      bitwarden
      caddy
      design
      greetd
      intel-arc
      ios-simulator
      libation
      linedrive
      logitech
      media
      niri
      ntfy-alerts
      obs-studio
      obsbot
      plymouth
      protonmail
      scarlett
      uefi
      zswap
    ];
  };
}
