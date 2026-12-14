{
  config,
  lib,
  pkgs,
  variant,
  i3,
  ...
}:
{
  imports = [ ./theme.nix ];

  home.packages =
    with pkgs;
    [
      quickshell

      # What the bar shells out to.
      wayland-utils
      libnotify

      # Clipboard
      wl-clipboard
      cliphist

      brightnessctl
      hyprsunset
      ddcutil

      netcat-openbsd
    ]
    ++ lib.optional i3 i3status;

  xdg.configFile."quickshell".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/home/quickshell/config";

  xdg.configFile."cliphist/config".text = "max-items 10000\n";

  xdg.configFile."shell/i3status.conf" = lib.mkIf i3 {
    source = pkgs.runCommand "i3status-i3bar.conf" { } ''
      sed '/^general {/a\        output_format = "i3bar"' \
        ${pkgs.i3status}/etc/i3status.conf > "$out"
    '';
  };

  xdg.dataFile."dbus-1/services/org.freedesktop.Notifications.service".text = ''
    [D-BUS Service]
    Name=org.freedesktop.Notifications
    Exec=${pkgs.quickshell}/bin/qs
    SystemdService=quickshell.service
  '';

  # Declarative enable: `systemctl --user enable` in an activation step aborts
  # boot-time home-manager activation (no user bus) before linkGeneration runs.
  xdg.configFile."systemd/user/graphical-session.target.wants/hyprsunset.service".source =
    "${pkgs.hyprsunset}/share/systemd/user/hyprsunset.service";

  systemd.user.services.quickshell = {
    Unit = {
      Description = "Quickshell desktop shell and notification daemon";
      PartOf = [ "graphical-session.target" ];
      After = [
        "graphical-session.target"
        "dbus.socket"
      ];
      Requires = [ "dbus.socket" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
      X-Restart-Triggers = [
        config.xdg.configFile."shell/theme.json".source
      ]
      ++ lib.optional i3 config.xdg.configFile."shell/i3status.conf".source;
      StartLimitBurst = 8;
      StartLimitIntervalSec = 60;
    };

    Service = {
      Type = "exec";

      Environment = [
        "QS_ICON_THEME=Adwaita"
        "SHELL_THEME=${variant}"
        "XDG_SESSION_TYPE=wayland"
      ];

      ExecStart = "${lib.getExe pkgs.quickshell}";
      Restart = "on-failure";
      RestartSec = 2;
      Slice = "session.slice";

      KillMode = "process";
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };

  systemd.user.services.cliphist = {
    Unit = {
      Description = "Clipboard history watcher";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      ConditionEnvironment = "WAYLAND_DISPLAY";
    };

    Service = {
      Type = "exec";
      ExecStart = "${pkgs.wl-clipboard}/bin/wl-paste --watch ${lib.getExe pkgs.cliphist} store";
      Restart = "always";
      RestartSec = 2;
      Slice = "session.slice";

      KillMode = "process";
    };

    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
