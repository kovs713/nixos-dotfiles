{ pkgs, ... }:
{
  # Minimal NixOS live ISO with dotfiles embedded.
  # Build: nix build .#nixosConfigurations.installer.config.system.build.isoImage
  imports = [ ];

  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    curl
    rsync
    parted
    gptfdisk
    btrfs-progs
    dosfstools
    ntfs3g
    efibootmgr
    pciutils
    usbutils
    htop
    tmux
    zstd
    disko
  ];

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    substituters = [
      "https://cache.nixos.org/"
      "file:///games/nix-cache"
    ];
    require-sigs = false;
  };

  # Whole dotfiles tree available in the live system at /etc/nixos-dotfiles.
  environment.etc."nixos-dotfiles".source = ../../.;

  # One-shot install: wipes the 400G disk per disko.nix, regenerates
  # hardware config, installs the desktop-black system.
  environment.etc."install-desktop.sh" = {
    mode = "0755";
    text = ''
      #!/usr/bin/env bash
      set -euo pipefail
      [ "$(id -u)" = 0 ] || { echo "run as root"; exit 1; }

      BK=/backup/backup-linux-2026-12-05
      DOT=/tmp/dotfiles
      H=/mnt/home/kovs

      rm -rf "$DOT"
      mkdir -p "$DOT"
      cp -aL /etc/nixos-dotfiles/. "$DOT/"
      chmod -R u+w "$DOT"

      echo "!!! This WIPES /dev/disk/by-id/ata-KINGSTON_SA400S37480G_50026B7383076C70 (400G)"
      echo "!!! and restores /home/kovs from $BK"
      read -r -p "type YES to continue: " ans
      [ "$ans" = YES ] || exit 1

      mkdir -p /backup /games
      mountpoint -q /backup || mount -t ntfs3 -o uid=1000,gid=100 \
        UUID=0C6711E40C6711E4 /backup
      # by UUID, not label: the wiped Kingston still holds a 16M btrfs stub labelled "games"
      mountpoint -q /games || mount -o subvol=@games \
        UUID=16b511fe-0a57-49f0-8853-4957c78ca2fe /games
      [ -f "$BK/home.tar.zst" ] || { echo "no backup at $BK"; exit 1; }

      umount -R /mnt 2>/dev/null || true
      disko --mode disko "$DOT/hosts/desktop/disko.nix"

      # Keys before install: home-manager activation during nixos-install
      # decrypts secrets/*.age with ~/.config/agenix/id_ed25519.
      mkdir -p "$H"
      tar -xzf "$BK/critical-keys.tar.gz" -C "$H"
      chown -R 1000:1000 "$H"
      chmod 600 "$H/.config/agenix/id_ed25519" "$H/.ssh/id_ed25519"

      nixos-generate-config --root /mnt
      cp /mnt/etc/nixos/hardware-configuration.nix \
         "$DOT/hosts/desktop/hardware-configuration.nix"

      nixos-install --flake "$DOT#desktop-black"

      # Home after install: activation already laid down its symlinks.
      tar --zstd -xf "$BK/home.tar.zst" -C "$H"
      chown -R 1000:1000 "$H"

      # The restored home carried the old disk's generated hardware config;
      # put this disk's (freshly generated, not hand-written) one in place so
      # the first `nixos-rebuild switch` does not revert fstab to the old disk.
      cp /mnt/etc/nixos/hardware-configuration.nix \
         "$H/dotfiles/hosts/desktop/hardware-configuration.nix"
      chown 1000:1000 "$H/dotfiles/hosts/desktop/hardware-configuration.nix"

      rsync -a --info=progress2 "$BK/projects/" "$H/Projects/"
      chown -R 1000:1000 "$H/Projects"

      echo "Done. Reboot, then run: sudo nixos-rebuild switch --flake ~/dotfiles#desktop-black"
    '';
  };

  environment.etc."INSTALL.md".text = ''
    # Install kovs NixOS (declarative)

    Keep the 1.8T WD storage disk plugged in (backup lives there).
    Boot this ISO, then:

        /etc/install-desktop.sh

    It runs `disko --mode disko` with hosts/desktop/disko.nix (wipes the
    Kingston: 1G ESP + btrfs @,@home,@log,@cache,@swap,@tmp), restores
    /home/kovs from /backup/backup-linux-2026-12-05 (critical-keys + home.tar.zst),
    regenerates hardware-configuration.nix, runs
    `nixos-install --flake /tmp/dotfiles#desktop-black` and rsyncs
    ~/Projects from the backup.

    Network is required (flake inputs + binary cache).
    WoW addons/settings: `tar -I zstd -xf /backup/backup-linux-2026-12-05/wow-settings.tar.zst
    -C ~/Games/<wow dir>/World\ of\ Warcraft` after reinstalling the game.
  '';
}

