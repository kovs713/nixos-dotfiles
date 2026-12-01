{ pkgs, inputs, ... }:
{
  programs.steam = {
    enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
    remotePlay.openFirewall = false;
    dedicatedServer.openFirewall = false;
    localNetworkGameTransfers.openFirewall = false;
  };

  programs.gamemode.enable = true;
  hardware.graphics.enable32Bit = true;

  services.udev.extraRules = ''
    SUBSYSTEM=="i2c-dev", KERNEL=="i2c-[0-9]*", MODE="0660", GROUP="users"
  '';

  environment.systemPackages = with pkgs; [
    cryptsetup
    e2fsprogs

    udisks
    gnome-disk-utility
    gvfs
    mangohud
    vulkan-tools

    lutris
    (import inputs.curseforge { inherit pkgs; }).curseforge
    wineWow64Packages.staging
    winetricks
  ];

  services.udisks2.enable = true;

  # 2TB NTFS data disk
  boot.kernelModules = [
    "ntfs3"
    "i2c-dev" # /dev/i2c-*, for the ddcutil monitor brightness
  ];

  fileSystems."/mnt/storage" = {
    device = "/dev/disk/by-uuid/0C6711E40C6711E4";
    fsType = "ntfs3";
    options = [
      "uid=1000"
      "gid=100"
      "umask=0022"
      "nofail"
      "x-systemd.automount"
      "x-systemd.device-timeout=10"
    ];
  };

  # Kingston 480GB SSD, shared by game launchers and standalone games
  # fileSystems."/mnt/games" = {
  #   device = "/dev/disk/by-id/ata-KINGSTON_SA400S37480G_50026B7383076C70-part1";
  #   fsType = "btrfs";
  #   options = [
  #     "nofail"
  #     "compress=zstd"
  #     "x-systemd.automount"
  #     "x-systemd.device-timeout=10"
  #   ];
  # };
}
