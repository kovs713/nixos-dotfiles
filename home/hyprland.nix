{
  config,
  pkgs,
  lib,
  osConfig,
  i3,
  inputs,
  ...
}:
let
  hyprbars = inputs.hyprland-plugins.packages.${pkgs.stdenv.hostPlatform.system}.hyprbars;
in
{
  home.packages = with pkgs; [
    hyprcursor

    hyprpicker
    hyprshot
    (tesseract.override {
      enableLanguages = [
        "eng"
        "rus"
      ];
    })
    satty
    gpu-screen-recorder

    blueman
    wireplumber
    playerctl
  ];

  xdg.configFile."hypr/theme.lua" = {
    text = ''
      hl.config({misc = {background_color = "rgb(${config.lib.stylix.colors.base00})", disable_hyprland_logo = true, disable_splash_rendering = true}})
    ''
    + lib.optionalString i3 ''
      hl.config({general = {layout = "dwindle", ["col.active_border"] = "rgb(4c7899)", ["col.inactive_border"] = "rgb(333333)"}})

      hl.plugin.load("${hyprbars}/lib/libhyprbars.so")
      if hl.plugin.hyprbars then
        hl.config({
          plugin = {
            hyprbars = {
              bar_height = 18,
              bar_color = "rgb(222222)",
              ["col.text"] = "rgb(ffffff)",
              bar_text_font = "DejaVu Sans Mono",
              bar_text_size = 11,
              bar_text_align = "left",
              bar_padding = 4,
            },
          },
        })
        hl.window_rule({
          name = "i3-focused-title",
          match = { focus = true },
          ["hyprbars:bar_color"] = "rgb(285577)",
        })
      end

      return true
    '';
    onChange = ''
      if [ -n "''${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
        ${lib.getExe' osConfig.programs.hyprland.package "hyprctl"} reload config-only
      fi
    '';
  };

  wayland.windowManager.hyprland = {
    enable = true;
    package = osConfig.programs.hyprland.package;
    xwayland.enable = true;

    portalPackage = null;

    systemd = {
      enable = false;
      variables = [ "--all" ];
    };
  };

  xdg.configFile."hypr/hyprland.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/home/hyprland.lua";
}
