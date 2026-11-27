# Changes from upstream MacShell

Base: upstream `0.5.3`, commit `a4144b3` (2026-11-17). Upstream remote: `upstream` → https://github.com/0-ss/MacShell

Keep this list current. It is what makes merging upstream fixes possible.

## Added (new files, no upstream conflicts)

| File | Purpose |
|---|---|
| `README.md` | this fork's README (upstream's moved to `README.upstream.md`) |
| `setup.sh` | install / uninstall / status / snapshot / restore for the switcher. Replaces upstream `install.sh` for this fork. |
| `bin/shell-switch` | switch between Noctalia and MacShell, remember the choice, autostart, fall back to Noctalia |
| `bin/macshell-start` | upstream's start script (from `install.sh` → `write_start_script`) without the Hyprland env, greeter sync and awww restore; hands over to Noctalia after repeated crashes |
| `niri/shell-switch.kdl` | niri autostart + emergency keybinds |
| `hypr/shell-switch.lua`, `hypr/shell-switch.conf` | the same for Hyprland (Lua or classic config) |
| `applications/*.desktop` | launcher entries |
| `docs/`, `CHANGELOG.md` | documentation |

## Moved

| Upstream | Here |
|---|---|
| `README.md` | `README.upstream.md` |

## Changed upstream files

None yet.

## Not used

- `install.sh`: installs packages and edits Hyprland config on its own; use `setup.sh` instead
- `MacShell/macshell-update`: self-updater, would overwrite the fork
- `MacShell/macshell.lua`: Hyprland autostart and keybinds; `hypr/shell-switch.lua` replaces the autostart part. MacShell's own keybinds will come with the compositor layer.
- `MacGreeter/`, `MacInstaller/`, `MacLock/`: kept in the tree, not installed
