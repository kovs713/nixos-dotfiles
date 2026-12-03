{ pkgs, inputs, ... }:
let
  tgws = pkgs.callPackage ../packages/tgws { };

  # local-only MTProto secret for Telegram Desktop; not a credential
  tgwsSecret = "032e68da28bab91b43eb54a18562828b";
in
{
  imports = [ inputs.zapret-discord-youtube.nixosModules.withTestTools ];

  environment.systemPackages = [ tgws ];

  systemd.services.tgws = {
    description = "Telegram MTProto WebSocket proxy";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];

    serviceConfig = {
      ExecStart = "${tgws}/bin/tg-ws-proxy --host 127.0.0.1 --port 1443 --secret ${tgwsSecret}";
      Restart = "on-failure";
      RestartSec = 5;
      DynamicUser = true;
    };
  };

  services.getty.autologinUser = "kovs";

  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    wireplumber.enable = true;
    jack.enable = true;
    audio.enable = true;
  };

  services.smartd = {
    enable = true;
    autodetect = true;
  };

  # zapret module drives iptables and adds firewall.extraCommands
  networking.nftables.enable = false;

  services.zapret-discord-youtube = {
    enable = true;
    configName = "general (ALT12)";
    gameFilter = "all";
  };
}
