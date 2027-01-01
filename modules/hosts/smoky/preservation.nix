_: {
  # smoky's own state on top of modules/features/preservation.nix.
  configurations.nixos.smoky.module = {
    preservation.preserveAt."/persist".directories = [
      "/var/lib/birdland-gate" # the greeter's remembered user and session
      "/var/lib/bluetooth"
      "/var/lib/cups"
      "/var/lib/systemd/backlight"
      "/var/lib/systemd/rfkill"
      "/var/lib/upower"
    ];
  };
}
