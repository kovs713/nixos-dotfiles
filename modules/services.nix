{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  tgws = pkgs.callPackage ../packages/tgws { };

  zapretUnit = "zapret-discord-youtube";
  zapretBase =
    lib.removeSuffix "/init.d/sysv/zapret2 start"
      config.systemd.services.${zapretUnit}.serviceConfig.ExecStart;
  activeProfile = "/var/lib/zapret/active-profile";
  zapretProfile = pkgs.writeShellApplication {
    name = "zapret-profile";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.systemd
      pkgs.util-linux
    ];
    text = ''
      profiles=${zapretBase}/configs
      state=${activeProfile}
      usage() {
        echo 'Usage: zapret-profile list | sudo zapret-profile set NAME | sudo zapret-profile reset'
      }

      case "$#:''${1-}" in
        1:list)
          for file in "$profiles"/*; do
            if [[ -f "$file" ]]; then printf '%s\n' "''${file##*/}"; fi
          done
          exit 0
          ;;
        2:set)
          if [[ -z "$2" || "$2" == */* || ! -f "$profiles/$2" ]]; then
            printf 'Unknown profile: %s\n' "$2" >&2
            exit 1
          fi
          ;;
        1:reset) ;;
        *) usage >&2; exit 2 ;;
      esac

      if (( EUID != 0 )); then usage >&2; exit 1; fi
      umask 077
      mkdir -p -- "''${state%/*}"
      exec 9>"$state.lock"
      flock 9

      if [[ "$1" == set ]]; then
        pending=$(mktemp "$state.XXXXXX")
        trap 'rm -f -- "$pending"' EXIT
        printf '%s\n' "$2" > "$pending"
      fi

      # Stop with the old profile so its firewall rules are removed.
      systemctl stop ${zapretUnit}.service
      if [[ "$1" == set ]]; then
        mv -T -- "$pending" "$state"
      else
        rm -f -- "$state"
      fi
      # Frequent switches trip systemd's start limit and leave the unit dead.
      systemctl reset-failed ${zapretUnit}.service
      systemctl start ${zapretUnit}.service
    '';
  };

  # local-only MTProto secret for Telegram Desktop; not a credential
  tgwsSecret = "032e68da28bab91b43eb54a18562828b";
in
{
  imports = [ inputs.zapret-discord-youtube.nixosModules.withTestTools ];

  environment.systemPackages = [
    tgws
    zapretProfile
  ];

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

  systemd.services.${zapretUnit} = {
    environment.ZAPRET_CONFIG = "/etc/zapret/select-profile";
    serviceConfig = {
      StateDirectory = "zapret";
      StateDirectoryMode = "0700";
    };
  };

  environment.etc."zapret/select-profile".text = ''
    profile=
    if [ -f ${activeProfile} ]; then
      profile=$(cat ${activeProfile})
    fi

    case "$profile" in
      ""|*/*) . "$ZAPRET_BASE/config" ;;
      *)
        if [ -f "$ZAPRET_BASE/configs/$profile" ]; then
          . "$ZAPRET_BASE/configs/$profile"
        else
          printf 'Zapret: profile "%s" not found; using NixOS default\n' "$profile" >&2
          . "$ZAPRET_BASE/config"
        fi
        ;;
    esac

    # Every profile carries an injected GooglevideoWS rule; nfqws2 applies only
    # the first matching profile, so it shadows the profile's Youtube strategy.
    NFQWS2_OPT=$(printf '%s\n' "$NFQWS2_OPT" | ${pkgs.gnugrep}/bin/grep -v -- '--name=GooglevideoWS' || true)
  '';
}
