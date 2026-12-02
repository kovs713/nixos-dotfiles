{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    acpi
    iw
    powertop

    umu-launcher
  ];

  services.syncthing = {
    user = "nixos-laptop";
  };

  services.tlp.pd.enable = true;
  services.tlp.enable = true;
  services.upower.enable = true;
  services.tlp.settings = {
    CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
    CPU_SCALING_GOVERNOR_ON_AC = "performance";
  };

  services.libinput.enable = true;

  security.pam.services.hyprlock = { };

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };
}
