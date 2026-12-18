{
  pkgs,
  lib,
  inputs,
  system,
  ...
}:
let
  photocraft = inputs.artcraft.packages.${system}.photocraft;
in
{
  imports = [
    ./dev.nix
  ];

  home.packages =
    with pkgs;
    [
      # applications
      (discord.override { withVencord = true; })
      ayugram-desktop
      qbittorrent
      obsidian
      throne

      # gui utils
      kdePackages.filelight
      photocraft
      pinta
      anki
      kid3
      vial

      # cli utils
      bitwarden-cli
      ripgrep
      dstask
      ffmpeg
      yt-dlp
      nitch
      unzip
      cloc
      curl
      tree
      wget
      bat
      fd

      # files manager, videos, images
      nautilus
      chafa
      imagemagick # snacks.image needs magick/identify
      pavucontrol
      mpv
      imv

      # libreoffice
      hunspellDicts.ru_RU
      hunspellDicts.en_US
      hunspell
      libreoffice
      xournalpp
    ]
    # shell scripts from ./scripts, installed by name
    ++ (map (script: pkgs.writeShellScriptBin script (builtins.readFile "${../scripts}/${script}")) (
      lib.attrNames (builtins.readDir ../scripts)
    ));
}
