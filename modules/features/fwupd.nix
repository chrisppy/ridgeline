_: {
  # Firmware updates from LVFS: NVMe drives, the Arc cards, the YubiKey,
  # smoky's BIOS. `fwupdmgr get-updates` lists them; `fwupdmgr update`
  # applies them (some need a reboot). Nothing installs automatically.
  flake.modules.nixos.base =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      fwupd = config.services.fwupd.package;
      lvfs = "${fwupd}/etc/fwupd/remotes.d/lvfs.conf";
    in
    {
      services.fwupd.enable = true;

      # Upload update reports to LVFS without asking. fwupdmgr offers to set
      # this after an update, but the remote's config is a read-only store
      # file here, so its polkit write times out; set it at build time
      # instead. The grep fails the build if upstream drops the key.
      environment.etc."fwupd/remotes.d/lvfs.conf".source = lib.mkForce (
        pkgs.runCommand "lvfs.conf" { } ''
          grep -q '^AutomaticReports=' ${lvfs}
          sed 's/^AutomaticReports=.*/AutomaticReports=true/' ${lvfs} > $out
        ''
      );
    };
}
