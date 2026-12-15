_: {
  # sideling is a server: upgrade in the small hours and reboot when the
  # kernel, initrd or kernel modules changed, so kernel fixes take effect
  # without anyone remembering to reboot. Nightly pins land around 23:00
  # (04:00 UTC) and CI promotes tested-sideling well before 03:30.
  # The desktops keep upgrading at 07:00 without rebooting.
  configurations.nixos.sideling.module = {
    system.autoUpgrade = {
      dates = "03:30";
      allowReboot = true;
      rebootWindow = {
        lower = "03:00";
        upper = "05:00";
      };
    };
  };
}
