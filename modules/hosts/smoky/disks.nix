{ config, ... }:
let
  inherit (config.flake.meta.owner) username;
in
{
  configurations.nixos.smoky.module = {
    # One filesystem, so scrub it once rather than once per subvolume mount.
    services.btrfs.autoScrub = {
      enable = true;
      fileSystems = [ "/persist" ];
    };

    disko.devices = {
      disk.main = {
        device = "/dev/sda";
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
              size = "4G";
              content = {
                type = "swap";
                discardPolicy = "both";
                # A new random key every boot, so nothing in swap can be read
                # after power-off. It also means no hibernation.
                randomEncryption = true;
              };
            };
            root = {
              size = "100%";
              content = {
                type = "luks";
                name = "cryptroot";
                # The installer asks for the passphrase, and so does every
                # boot. TRIM shows which blocks are free, not what's in them.
                settings.allowDiscards = true;
                content = {
                  type = "btrfs";
                  extraArgs = [
                    "-f"
                    "-L"
                    "smoky"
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
      };

      # Everything else on / is wiped at every boot (see modules/features/preservation.nix)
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
