{
  config,
  lib,
  i3,
  ...
}:
{
  programs.ghostty = {
    enable = true;
    settings.config-file = "${config.xdg.configHome}/ghostty/live.conf";

    # Exact iTerm2 Gruber Darker palette for the i3 profile; stylix keeps the
    # rest of the system black.
    settings.theme = lib.mkIf i3 (lib.mkForce "Gruber Darker");
  };

  xdg.configFile."ghostty/live.conf".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/home/terminal/ghostty/config";

  xdg.configFile."ghostty/shaders/cursor_sweep.glsl".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/home/terminal/ghostty/shaders/cursor_sweep.glsl";
}
