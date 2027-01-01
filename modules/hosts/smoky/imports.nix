{ config, ... }:
{
  configurations.nixos.smoky.module = {
    imports = with config.flake.modules.nixos; [
      autoupgrade
      greetd
      laptop
      niri
      plymouth
      preservation
      uefi
      zswap
    ];
  };
}
