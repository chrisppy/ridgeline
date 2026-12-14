_: {
  # Firmware updates from LVFS: NVMe drives, the Arc cards, the YubiKey,
  # smoky's BIOS. `fwupdmgr get-updates` lists them; `fwupdmgr update`
  # applies them (some need a reboot). Nothing installs automatically.
  flake.modules.nixos.base = {
    services.fwupd.enable = true;
  };
}
