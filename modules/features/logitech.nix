_: {
  # Logitech's wireless devices (the MX Mechanical Mini): Solaar, the Linux
  # stand-in for Logi Options+, and its udev rules (programs.solaar turns on
  # hardware.logitech.wireless), so it can talk to the Bolt receiver or the
  # keyboard over Bluetooth without root. It sets the backlight, swaps the Fn
  # row between F-keys and media keys, shows the battery, and pairs devices
  # with the receiver. Its user service starts it hidden in the tray with the
  # graphical session, since niri doesn't run XDG autostart entries.
  flake.modules.nixos.logitech = {
    programs.solaar = {
      enable = true;
      userService.enable = true;
    };
  };
}
