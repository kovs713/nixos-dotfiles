{ pkgs, inputs, ... }:
{
  hardware.graphics.enable32Bit = true;
  programs.gamemode.enable = true;

  environment.systemPackages = with pkgs; [
    mangohud
    vulkan-tools

    lutris
    osu-lazer-bin
    (import inputs.curseforge { inherit pkgs; }).curseforge
    wineWow64Packages.staging
    winetricks
  ];
}
