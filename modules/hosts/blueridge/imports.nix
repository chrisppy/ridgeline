{ config, ... }:
{
  configurations.nixos.blueridge.module = {
    imports = with config.flake.modules.nixos; [
      arm
      autoupgrade
      caddy
      design
      greetd
      intel-arc
      ios-simulator
      libation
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
