_: {
  flake.modules.nixos.uefi =
    { config, lib, ... }:
    {
      boot.loader = {
        efi.canTouchEfiVariables = true;
        systemd-boot = {
          enable = true;
          configurationLimit = 10;
          consoleMode = "max";
          memtest86.enable = true;
          # Automatic boot assessment: a new generation gets 3 tries to reach
          # boot-complete.target. After that systemd-boot marks it bad and boots
          # the one before it, so a broken autoupgrade rolls itself back on the
          # next reboots.
          bootCounting.enable = true;
        };
      };

      # A boot only counts as good once the host can be reached again. If
      # either of these fails, the entry isn't marked good, and it loses a try
      # on every reboot until one of them starts.
      systemd.services =
        lib.genAttrs
          (
            lib.optional config.services.openssh.enable "sshd"
            ++ lib.optional config.services.tailscale.enable "tailscaled"
          )
          (_: {
            before = [ "boot-complete.target" ];
            requiredBy = [ "boot-complete.target" ];
          });
    };
}
