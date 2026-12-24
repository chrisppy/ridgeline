_: {
  # Logitech's wireless devices (the MX Mechanical Mini): Solaar, the Linux
  # stand-in for Logi Options+, and its udev rules, so it can talk to the Bolt
  # receiver or the keyboard over Bluetooth without root. It sets the
  # backlight, swaps the Fn row between F-keys and media keys, shows the
  # battery, and pairs devices with the receiver. A user service starts it
  # hidden in the tray with the graphical session, since niri doesn't run XDG
  # autostart entries.
  flake.modules.nixos.logitech =
    { pkgs, ... }:
    {
      hardware.logitech.wireless = {
        enable = true;
        enableGraphical = true;
      };

      systemd.user.services.solaar = {
        description = "Solaar, for Logitech wireless devices";
        partOf = [ "graphical-session.target" ];
        after = [ "graphical-session.target" ];
        wantedBy = [ "graphical-session.target" ];
        serviceConfig = {
          ExecStart = "${pkgs.solaar}/bin/solaar --window=hide";
          Restart = "on-failure";
        };
      };
    };
}
