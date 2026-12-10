# nixos dotfiles ❄️

my machines, one flake. nixos + hyprland + quickshell, laptop and desktop
running the same config, black and white themes.

| | |
|---|---|
| system | nixos, limine, zram + swapfile |
| shell | fish → hyprland, autologin |
| wm | hyprland (fork) |
| bar | quickshell — bar, popups, notifications, launcher, notes |
| editor | nvim via nixvim |
| theme | stylix, base16, monochrome black/white variants |
| rebuild | `x` — run `x` for help |

```
flake.nix      inputs, outputs, packages
modules/       shared nixos config
hosts/         one dir per machine
home/          home-manager, quickshell bar
packages/      nixvim, x
```

outputs are `{laptop,desktop}-{black,white}`, theme in the name. switch with
`x theme`. `x ch` runs the checks. keyboard is in [keyboard/](keyboard).

`{laptop,desktop}-i3` keeps Hyprland + Quickshell, with split tiling, a flat
workspace/status bar and a rofi-style launcher (`Super+Space`).
Try `nixos-rebuild build --flake .#desktop-i3` (or `.#laptop-i3`).

> steal whatever, no attribution needed
