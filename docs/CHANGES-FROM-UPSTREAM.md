# Changes from upstream MacShell

Base: upstream `0.5.3`, commit `a4144b3` (2026-11-17). Upstream remote: `upstream` → https://github.com/0-ss/MacShell

Keep this list current. It is what makes merging upstream fixes possible.

## Added (new files, no upstream conflicts)

| File | Purpose |
|---|---|
| `README.md` | this fork's README (upstream's moved to `README.upstream.md`) |
| `setup.sh` | install / uninstall / status / snapshot / restore for the switcher. Replaces upstream `install.sh` for this fork. |
| `bin/shell-switch` | switch between Noctalia and MacShell, remember the choice, autostart, fall back to Noctalia |
| `bin/macshell-start` | upstream's start script (from `install.sh` → `write_start_script`) without the Hyprland env and greeter sync; starts the niri translator and awww (with Noctalia's last wallpaper); hands over to Noctalia after repeated crashes |
| `niri/shell-switch.kdl` | niri autostart + emergency keybinds |
| `hypr/shell-switch.lua`, `hypr/shell-switch.conf` | the same for Hyprland (Lua or classic config) |
| `applications/*.desktop` | launcher entries |
| `bin/shell-ipc` | routes Noctalia-style keybind commands to whichever shell runs |
| `compat/niri-hypr-compat`, `compat/hyprctl` | niri → Hyprland IPC translator (sockets, `hyprctl`, Lua dispatches) |
| `docs/`, `CHANGELOG.md` | documentation |

## Moved

| Upstream | Here |
|---|---|
| `README.md` | `README.upstream.md` |

## Changed upstream files

| File | Change |
|---|---|
| `MacLock/shell.qml` | PAM service from `$MACLOCK_PAM`, default `hyprlock` as upstream (one line, marked `noctalia-macshell`) |
| `MacLock/lock-via-ipc.sh` | sets `MACLOCK_PAM=login` when `/etc/pam.d/hyprlock` does not exist (two lines at the top) |

`MacShell/` itself is unchanged: niri support comes from `compat/`, not from edits to the QML.

## Not used

- `install.sh`: installs packages and edits Hyprland config on its own; use `setup.sh` instead
- `MacShell/macshell-update`: self-updater, would overwrite the fork
- `MacShell/macshell.lua`: Hyprland autostart and keybinds; `hypr/shell-switch.lua` replaces the autostart part. Keybinds come from `shell-ipc` / `cfg/shell-binds.kdl` instead.
- `MacGreeter/`, `MacInstaller/`: kept in the tree, not installed
- `MacLock/enable-sleep-lock.sh`: hypridle hook, not used (no hypridle here)
