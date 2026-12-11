{
  config,
  lib,
  i3,
  ...
}:
let
  # Exact Gruber Darker palette, only used to override the tmux target's colors.
  gruber = {
    base00 = "181818";
    base01 = "453d41";
    base02 = "484848";
    base03 = "52494e";
    base04 = "e4e4ef";
    base05 = "f4f4ff";
    base06 = "f5f5f5";
    base07 = "e4e4ef";
    base08 = "f43841";
    base09 = "c73c3f";
    base0A = "ffdd33";
    base0B = "73c936";
    base0C = "95a99f";
    base0D = "96a6c8";
    base0E = "9e95c7";
    base0F = "cc8c3c";
  };

  colors = if i3 then config.stylix.targets.tmux.colors.override else config.lib.stylix.colors;
in
{
  # Same tinted-tmux template as the black theme; only the palette differs.
  stylix.targets.tmux.colors.override = lib.mkIf i3 (config.lib.stylix.colors.override gruber);

  programs.tmux = {
    enable = true;

    extraConfig = lib.mkAfter ''
      set -g @tmux_accent      "#${colors.base0D}"
      set -g @tmux_accent_text "#${colors.base00}"
      set -g @tmux_muted       "#${colors.base03}"

      source-file "${config.xdg.configHome}/tmux/live.conf"
    '';
  };

  xdg.configFile."tmux/live.conf".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/home/themed/tmux.conf";
}
