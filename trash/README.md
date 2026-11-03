# windows

glazewm + zebar + flow launcher, with the existing nixvim running in wsl.

edit files here. `install.ps1` links them into the locations used by the apps.
flow keeps its own settings file; the script merges only preferences.json.

```powershell
# run from Windows PowerShell; symlinks need admin or Developer Mode
& "$env:USERPROFILE\dotfiles\trash\install.ps1" -RestartApps

# on a fresh machine, install the Windows apps too
& "$env:USERPROFILE\dotfiles\trash\install.ps1" -InstallApps -RestartApps

# undo the links and restore configs saved before the first install
& "$env:USERPROFILE\dotfiles\trash\install.ps1" -Restore
```

backups and installation state stay in `%LOCALAPPDATA%\Dotfiles`, outside Git.
the script does not install or configure WSL, Nix, nixvim, fonts or Firefox.
Neovide uses `/home/kovs/.nix-profile/bin/nvim`; Terminal opens the `archlinux`
profile. adjust those if the Linux user or distro changes.

| source | live location |
|---|---|
| glazewm/config.yaml | %USERPROFILE%\.glzr\glazewm\config.yaml |
| zebar/minimal/ | %USERPROFILE%\.glzr\zebar\minimal/ |
| zebar/settings.json | %USERPROFILE%\.glzr\zebar\settings.json |
| neovide/config.toml | %APPDATA%\neovide\config.toml |
| autohotkey/keyboard.ahk | %LOCALAPPDATA%\AutoHotkey\keyboard.ahk |
| terminal/settings.json | Windows Terminal stable, Microsoft Store LocalState |
| flow-launcher/preferences.json | selected keys merged into Flow Settings.json |

changes to linked configs take effect on reload/restart. after changing Flow
preferences, run install.ps1 again. app settings that replace a symlink with a
regular file need attention: the installer stops instead of discarding them.

## keys

- Win+Space: Flow Launcher. Ctrl+N/P: next/previous result.
- Alt+Space: input language. CapsLock: Escape.
- Win+Q: WSL terminal. Win+C: close. Win+F: floating. Win+P: fullscreen.
- Win+H/L: previous/next window on this workspace, wrapping at the ends. Win+arrows: directional focus. Win+J/K: down/up. Win+Shift+H/J/K/L or arrows: move.
- Win+1..5: workspace. Win+Shift+1..5: send window without following it.
- Win+R: resize mode; arrows/HJKL, then Escape.
- Win+Shift+R: reload GlazeWM. Win+Shift+P: pause. Win+Shift+E: exit.
- Win+Ctrl+B: show/hide the native taskbar. exiting Zebar or AHK restores it.

`policies.psd1` includes NoWinKeys=1 and DisableLockWorkstation=1, matching
this machine. **DisableLockWorkstation disables manual Windows locking,
not just Win+L.** change/remove that entry if you want normal locking.
Explorer hotkey policy changes can require signing out and back in.

## git

this is the Windows checkout of the same nixos-dotfiles repo. the checkout at
`~/projects/nixos-dotfiles` in WSL stays separate; changes are shared through
normal Git commits/push/pull, not through automatic copying.

from WSL:

```sh
cd /mnt/c/Users/user/dotfiles
git status
git add trash README.md .gitattributes
git diff --cached
git commit -m 'add Windows desktop dotfiles'
```

no commits or pushes are made by the installer. avoid running Nix build commands
against this Windows-filesystem checkout; use the original Linux checkout.

## zebar runtime

minimal/zebar.bundle.mjs is the pinned zebar 3.0.3 client runtime downloaded
from https://esm.sh/zebar@3.0.3/es2022/zebar.bundle.mjs. it is kept locally so
the bar does not need a CDN at startup. only GlazeWM, network, audio and keyboard
providers are used; the clock is local JavaScript. Windows tray icons are not
included; Win+Ctrl+B restores access to the native tray.

## restore

restore covers the linked configs, startup shortcuts, selected Windows policies
and the original Flow settings. it does not uninstall apps or remove the compiled
Nixvim launcher. after restoring, restart the apps or sign out/in. installation
backups may contain private app settings; they stay outside the repository.

The bar uses normal z-order so fullscreen windows cover it.
