_: {
  # blueridge's own state on top of modules/features/preservation.nix.
  configurations.nixos.blueridge.module = {
    preservation.preserveAt."/persist".directories = [
      "/var/lib/birdland-gate" # the greeter's remembered user and session
      "/var/lib/bluetooth"
      "/var/lib/caddy" # ACME certificates and account; reissuing every boot hits rate limits
      "/var/lib/cups"
      "/var/lib/ntfy-alerts"
      "/var/lib/tailscale"
    ];
  };
}
