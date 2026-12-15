{ pkgs, ... }:
{
  programs.steam = {
    enable = true;
    package = pkgs.steamWithMillennium;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
    remotePlay.openFirewall = false;
    dedicatedServer.openFirewall = false;
    localNetworkGameTransfers.openFirewall = false;
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="i2c-dev", KERNEL=="i2c-[0-9]*", MODE="0660", GROUP="users"
  '';

  environment.systemPackages = with pkgs; [
    cryptsetup
    e2fsprogs

    udisks
    gnome-disk-utility
    gvfs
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

  # 400G btrfs slice of the 2TB WD: Steam library + local nix binary cache
  fileSystems."/games" = {
    device = "/dev/disk/by-uuid/16b511fe-0a57-49f0-8853-4957c78ca2fe";
    fsType = "btrfs";
    options = [
      "subvol=@games"
      "nofail"
      "x-systemd.device-timeout=10"
      "compress=zstd"
    ];
  };

  # Steam library dir, user-writable; add it once in Steam → Settings → Storage
  systemd.tmpfiles.rules = [
    "d /games/SteamLibrary 0755 1000 100 -"
  ];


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
