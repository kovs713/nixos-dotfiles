# Declarative disk layout for the 400G Kingston (Linux target).
# Applied by /etc/install-desktop.sh on the installer ISO.
# WARNING: `disko --mode disko` WIPES the whole disk.
{
  disko.devices = {
    disk.main = {
      type = "disk";
      device = "/dev/disk/by-id/ata-KINGSTON_SA400S37480G_50026B7383076C70";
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
              mountOptions = [
                "fmask=0022"
                "dmask=0022"
              ];
            };
          };
          root = {
            size = "100%";
            content = {
              type = "btrfs";
              extraArgs = [
                "-L"
                "nixos"
              ];
              subvolumes = {
                "@" = {
                  mountpoint = "/";
                };
                "@home" = {
                  mountpoint = "/home";
                };
                "@log" = {
                  mountpoint = "/log";
                };
                "@cache" = {
                  mountpoint = "/cache";
                };
                "@swap" = {
                  mountpoint = "/swap";
                };
                "@tmp" = {
                  mountpoint = "/tmp";
                };
              };
            };
          };
        };
      };
    };
  };
}
