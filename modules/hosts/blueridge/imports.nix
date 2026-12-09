{ config, ... }:
{
  configurations.nixos.blueridge.module = {
    imports = with config.flake.modules.nixos; [
      arm
      arm-av1
      autoupgrade
      caddy
      design
      greetd
      intel-arc
      libation
      media
      niri
      ntfy-alerts
      plymouth
      protonmail
      uefi
      zswap
    ];
  };
}
