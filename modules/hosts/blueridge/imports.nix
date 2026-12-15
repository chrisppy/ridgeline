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
      libation
      media
      niri
      ntfy-alerts
      obs-studio
      obsbot
      plymouth
      preservation
      protonmail
      uefi
      zswap
    ];
  };
}
