{
  disko.devices.disk = {
    ssd = {
      type = "disk";
      device = "/dev/disk/by-id/nvme-APPLE_SSD_SM0128L_S3CWNY0J321917";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "1G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };

          system = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [ "-f" "-L" "NixOS" ];
              subvolumes = {
                "/@root" = {
                  mountpoint = "/";
                  mountOptions = [ "noatime" "compress=zstd" ];
                };
                "/@nix" = {
                  mountpoint = "/nix";
                  mountOptions = [ "noatime" "compress=zstd" ];
                };
                "/@persist" = {
                  mountpoint = "/persist";
                  mountOptions = [ "noatime" "compress=zstd" ];
                };
              };
            };
          };
        };
      };
    };

    hdd = {
      type = "disk";
      device = "/dev/disk/by-id/ata-APPLE_HDD_ST2000DM001_Z8E0MHCT";
      content = {
        type = "gpt";
        partitions.data = {
          size = "100%";
          content = {
            type = "filesystem";
            format = "ext4";
            extraArgs = [ "-L" "Data" ];
            mountpoint = "/data";
            mountOptions = [ "noatime" ];
          };
        };
      };
    };
  };
}
