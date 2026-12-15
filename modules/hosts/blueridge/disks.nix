{ config, ... }:
let
  inherit (config.flake.meta.owner) username;
in
{
  # The Sabrent NVMe only. Named by id so the installer can't land on one of
  # the SATA drives (sda-sdg), which this config doesn't touch.
  #
  # "/" is a tmpfs: only /nix, /home and /persist (subvolumes of one btrfs
  # filesystem) and what preservation brings back from /persist survive a
  # reboot (see modules/features/preservation.nix and ./preservation.nix).
  configurations.nixos.blueridge.module = {
    # One filesystem, so scrub it once rather than once per subvolume mount.
    services.btrfs.autoScrub = {
      enable = true;
      fileSystems = [ "/persist" ];
    };

    disko.devices = {
      disk.nixos = {
        device = "/dev/disk/by-id/nvme-Sabrent_Rocket_4.0_1TB_CD8E07081D9E92219939";
        type = "disk";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "2G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [
                  "umask=0077"
                ];
              };
            };
            swap = {
              size = "16G";
              content = {
                type = "swap";
                discardPolicy = "both";
              };
            };
            root = {
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = [
                  "-f"
                  "-L"
                  "blueridge"
                ];
                subvolumes =
                  let
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  in
                  {
                    "@nix" = {
                      mountpoint = "/nix";
                      inherit mountOptions;
                    };
                    "@persist" = {
                      mountpoint = "/persist";
                      inherit mountOptions;
                    };
                    "@home" = {
                      mountpoint = "/home";
                      inherit mountOptions;
                    };
                    # Kept out of @home, so it's not in /home's snapshots;
                    # features/preservation.nix empties old entries.
                    "@cache" = {
                      mountpoint = "/home/${username}/.cache";
                      inherit mountOptions;
                    };
                  };
              };
            };
          };
        };
      };

      nodev."/" = {
        fsType = "tmpfs";
        mountOptions = [
          "mode=755"
          "size=2G"
        ];
      };
    };
  };
}
