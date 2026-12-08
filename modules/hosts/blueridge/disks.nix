_: {
  # The Sabrent NVMe only, the same layout as sideling. Named by id so the
  # installer can't land on one of the SATA drives (sda-sdg), which this
  # config doesn't touch.
  configurations.nixos.blueridge.module = {
    bcachefs.fileSystems = [ "/" ];
    disko.devices.disk.nixos = {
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
              type = "filesystem";
              format = "bcachefs";
              mountpoint = "/";
              mountOptions = [
                "compression=zstd"
              ];
            };
          };
        };
      };
    };
  };
}
