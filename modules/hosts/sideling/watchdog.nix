_: {
  configurations.nixos.sideling.module = {
    # The AMD chipset's hardware watchdog. systemd pets it every 15s; if the
    # kernel or systemd hangs for 30s, the board reboots sideling instead of
    # leaving it frozen. With boot counting (features/uefi.nix), a
    # generation that hangs at boot loses its tries and falls back. A
    # reboot gets 10 minutes before the watchdog forces it.
    boot.kernelModules = [ "sp5100_tco" ];
    systemd.settings.Manager = {
      RuntimeWatchdogSec = "30s";
      RebootWatchdogSec = "10min";
    };
  };
}
