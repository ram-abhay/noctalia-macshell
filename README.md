# noctalia-macshell

A fork of [MacShell](https://github.com/0-ss/MacShell) (macOS Tahoe-style Quickshell shell with a Liquid Glass shader), adapted to:

- run on **niri** (laptop) and **Hyprland** (desktop)
- live next to **Noctalia v5**, with a switcher in the app launcher to go back and forth
- use the wallpaper colours for the shell and terminals (planned)

Upstream's own README is kept as [README.upstream.md](README.upstream.md). Based on upstream **0.5.3** (`a4144b3`).

## Status

| Part | State |
|---|---|
| Shell switcher (launcher entries, keybinds, autostart, auto-fallback) | done, niri tested; Hyprland snippet written, not tested yet |
| MacShell on niri | starts, but window list / workspaces / active window still call Hyprland and fail |
| Compositor layer (niri + Hyprland backends) | not started |
| Wallpaper colours for shell + terminals | not started |
| Battery mode | not started |

## Install (per machine)

Needs `quickshell` (and `qt6-shadertools` for the glass shader), both from the CachyOS repos.

```bash
git clone -b noctalia-macshell https://github.com/ram-abhay/noctalia-macshell ~/Dokumente/noctalia-macshell
bash ~/Dokumente/noctalia-macshell/setup.sh install
```

`setup.sh install`:

1. takes a snapshot of your niri / Hyprland / Noctalia / terminal / GTK config (`~/.local/share/noctalia-macshell/backups/`)
2. links `shell-switch` and `macshell-start` into `~/.local/bin`, and `MacShell/` to `~/.config/quickshell/MacShell`
3. adds two launcher entries: **Switch Shell: Noctalia** and **Switch Shell: MacShell**
4. niri: adds `include "./cfg/shell-switch.kdl"` and comments out `spawn-at-startup "noctalia"`
   Hyprland: adds `require("shell-switch")` (Lua) or `source = …/shell-switch.conf` and comments out the noctalia autostart line

Nothing is restarted, and the saved shell starts as Noctalia, so the next login looks the same as before.

`bash setup.sh status` shows what is installed. `bash setup.sh uninstall` undoes all of it.

## Switching shells

| How | Noctalia | MacShell |
|---|---|---|
| App launcher | Switch Shell: Noctalia | Switch Shell: MacShell |
| Keys (niri and Hyprland) | `Super+Ctrl+Alt+N` | `Super+Ctrl+Alt+M` |
| Terminal | `shell-switch noctalia` | `shell-switch macshell` |

The choice is remembered (`~/.local/state/noctalia-macshell/current-shell`) and used at the next login.

**Safety:** if MacShell does not answer within 10 seconds after a switch, or crashes 6 times in a row right after starting, Noctalia is started again on its own. The keybinds are in the compositor, so `Super+Ctrl+Alt+N` works even when the shell is dead.

Logs: `~/.local/state/noctalia-macshell/shell-switch.log`, `~/.local/state/macshell/MacShell.log`.

## Docs

| | |
|---|---|
| [docs/REVERT.md](docs/REVERT.md) | going back to stock Noctalia, step by step and in an emergency |
| [docs/UPDATES.md](docs/UPDATES.md) | CachyOS updates, Quickshell/Qt breakage, pulling upstream MacShell |
| [docs/CHANGES-FROM-UPSTREAM.md](docs/CHANGES-FROM-UPSTREAM.md) | every difference from upstream MacShell |
| [CHANGELOG.md](CHANGELOG.md) | what changed when |

## Licence

MIT, same as upstream (see [LICENSE](LICENSE)).
