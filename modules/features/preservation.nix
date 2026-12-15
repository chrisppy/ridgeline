{ config, inputs, ... }:
let
  inherit (config.flake.meta.owner) username;
in
{
  # Ephemeral root: "/" is a tmpfs and only what is listed under
  # preservation.preserveAt."/persist" (plus /nix and /home, which are their
  # own subvolumes) survives a reboot. This lists what every host needs;
  # hosts add their own entries on top (hosts/<host>/preservation.nix).
  # Passwords are already declarative (meta/owner.nix), so a fresh
  # /etc/shadow every boot loses nothing.
  flake.modules.nixos.preservation =
    { config, ... }:
    let
      inherit (config.users.users.${username}) home group;
    in
    {
      imports = [ inputs.preservation.nixosModules.default ];

      fileSystems = {
        "/persist".neededForBoot = true;
        # sops' age key lives in $HOME and is needed during activation
        "/home".neededForBoot = true;
      };

      preservation = {
        enable = true;
        preserveAt."/persist" = {
          directories = [
            # uid/gid allocations, so files keep their owners
            {
              directory = "/var/lib/nixos";
              inInitrd = true;
            }
            # Saved networks and connection state (every host runs
            # NetworkManager).
            "/etc/NetworkManager/system-connections"
            "/var/lib/NetworkManager"
            # Firmware update history and LVFS metadata (features/fwupd.nix).
            "/var/lib/fwupd"
            "/var/lib/systemd/coredump"
            "/var/lib/systemd/timers"
            # The node's identity; without it every boot is a new tailnet
            # device.
            "/var/lib/tailscale"
            "/var/log"
          ];
          files = [
            {
              file = "/etc/machine-id";
              inInitrd = true;
            }
            {
              file = "/var/lib/systemd/random-seed";
              how = "symlink";
              inInitrd = true;
              configureParent = true;
            }
            # also the sops-nix host identity
            {
              file = "/etc/ssh/ssh_host_ed25519_key";
              how = "symlink";
              configureParent = true;
            }
            {
              file = "/etc/ssh/ssh_host_ed25519_key.pub";
              how = "symlink";
              configureParent = true;
            }
          ];
        };
      };

      # The bind-mounted machine-id is already persistent; the commit unit would fail.
      systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];

      # /home persists, but two folders only collect clutter.
      # systemd-tmpfiles (at boot and daily) deletes what's in them once it
      # is older than the age. The btrfs subvolumes are mounted noatime, so
      # age counts from the last change, not the last read.
      systemd.tmpfiles.rules = [
        # ~/.cache is its own subvolume (hosts/<host>/disks.nix), so it stays
        # out of /home's snapshots; apps rebuild whatever goes.
        "d ${home}/.cache 0700 ${username} ${group} 14d"
        # ~/downloads (the XDG download dir, features/xdg.nix) keeps a month.
        "d ${home}/downloads 0755 ${username} ${group} 30d"
      ];
    };
}
