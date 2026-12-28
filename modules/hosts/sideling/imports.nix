{ config, ... }:
{
  configurations.nixos.sideling.module = {
    imports = with config.flake.modules.nixos; [
      autoupgrade
      base
      bcachefs
      caddy
      intel-arc
      uefi
      zfs
      zswap

      # Services
      audiobookshelf
      home-assistant
      jellyfin
      mealie
      mealie-mcp
      ntfy
      nixarr
      ntfy-alerts
      opengym
      plated
      pressbox
      zwave
    ];
  };
}
