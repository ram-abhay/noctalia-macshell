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
| MacShell on niri | runs through `compat/niri-hypr-compat` (niri → Hyprland translator); no Hyprland errors left in a test run |
| Your shell keybinds under MacShell | done (`shell-ipc`, generated `cfg/shell-binds.kdl`) |
| Lock screen under MacShell | MacLock, falls back to Noctalia's lock; not tested with a real lock yet |
| Wallpaper under MacShell | awww, starts with Noctalia's current wallpaper |
| Live window previews / glass over windows on niri | not possible yet: niri does not report where tiled windows are |
| Icons | Papirus, or Adwaita while quickshell is built for an older Qt (it crashes on Papirus then) |
| App name in the menu bar | shows the app id (`com.anthropic.Claude`) on niri, to fix |
| Wallpaper colours for shell + terminals | not started |
| Battery mode | not started |

## Two ways to use it

| | How |
|---|---|
| **Separate login sessions** (laptop, recommended) | niri + Noctalia and Hyprland + MacShell side by side, picked at the login screen. `bash setup.sh install --only hyprland` on the Hyprland side; niri stays stock. The shell choice is remembered per compositor (Hyprland defaults to MacShell, niri to Noctalia). |
| **Switch inside one session** | `bash setup.sh install` adds the switcher to niri and/or Hyprland; switch with the launcher entries or `Super+Ctrl+Alt+M` / `+N`. On niri this needs the translator below. |

## Install (per machine)

Needs `quickshell` (and `qt6-shadertools` for the glass shader), both from the CachyOS repos. MacShell's optional tools
switch features off silently when missing (see the table in [README.upstream.md](README.upstream.md#optional-missing-tools-just-disable-that-feature)); this
fork's install on the laptop uses:

```bash
sudo pacman -S --needed awww papirus-icon-theme grim slurp wl-clipboard cliphist brightnessctl hyprpicker hyprsunset wf-recorder inotify-tools
```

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

`bash setup.sh status` shows what is installed. `bash setup.sh uninstall` undoes all of it; `uninstall --only niri` (or `hyprland`) removes just that compositor's part.

## Switching shells

| How | Noctalia | MacShell |
|---|---|---|
| App launcher | Switch Shell: Noctalia | Switch Shell: MacShell |
| Keys (niri and Hyprland) | `Super+Ctrl+Alt+N` | `Super+Ctrl+Alt+M` |
| Terminal | `shell-switch noctalia` | `shell-switch macshell` |

The choice is remembered (`~/.local/state/noctalia-macshell/current-shell`) and used at the next login.

**Safety:** if MacShell does not answer within 20 seconds after a switch, or crashes 6 times in a row right after starting, Noctalia is started again on its own. The keybinds are in the compositor, so `Super+Ctrl+Alt+N` works even when the shell is dead.

Logs: `~/.local/state/noctalia-macshell/shell-switch.log`, `~/.local/state/macshell/MacShell.log`.

## Hyprland config notes

`hypr/shell-switch.lua` adds MacShell's layer rules (blur with `ignore_alpha`, `xray = false`). Two things in your own
`hyprland.lua` can still break the glass:

- `decoration.blur.enabled` must be true (upstream's note).
- A rule that turns blur off for all windows (end-4: `hl.window_rule({ match = { class = ".*" }, no_blur = true })`)
  also hits MacShell's Settings / About / Clock windows, whose sidebars are see-through. Add after it:
  `hl.window_rule({ match = { class = "^(org.quickshell)$" }, no_blur = false, xray = false })`

## How it works on niri

MacShell is written for Hyprland: about 250 places in the bar, Dock and window code ask Hyprland things. Instead of
rewriting them (which would make every upstream merge painful), [compat/niri-hypr-compat](compat/niri-hypr-compat)
makes niri look like Hyprland, only for MacShell:

- it follows `niri msg --json event-stream` and serves Hyprland's two IPC sockets
  (`$XDG_RUNTIME_DIR/hypr/noctalia-macshell-niri/`), answering `j/clients`, `j/monitors`, `j/workspaces`, `j/devices`, ...
  in Hyprland's JSON format, and sending Hyprland's events (`openwindow`, `workspacev2`, `activewindowv2`, ...)
- it translates MacShell's actions (Hyprland 0.55 Lua `hl.dsp.*` and classic dispatches) to `niri msg action ...`
  (focus, close, fullscreen, floating, move to workspace, quit). Everything else is ignored and logged.
- `compat/hyprctl` is the same program; `macshell-start` puts it first in MacShell's `PATH`
- it runs only while MacShell runs (started by `macshell-start` when `$NIRI_SOCKET` is set). On Hyprland it never starts.

Log: `~/.local/state/macshell/niri-hypr-compat.log` (`MACSHELL_COMPAT_DEBUG=1` in `~/.config/macshell/env` logs every event).

Side effect: apps started from MacShell inherit `HYPRLAND_INSTANCE_SIGNATURE=noctalia-macshell-niri`. Tools that check
for Hyprland may think they run on it.

### Dock

The Dock keeps upstream's default, **smart hide**: it hides while a tiled window needs the space and slides in when the
pointer touches the bottom edge. On niri almost every window is tiled, so it is hidden most of the time; that is
expected. Change it in MacShell Settings → Dock ("never" keeps it visible and makes niri leave room for it).

### Keybinds

`setup.sh install` copies every niri bind that runs `noctalia msg ...` into `~/.config/niri/cfg/shell-binds.kdl`, with
`noctalia msg` replaced by [bin/shell-ipc](bin/shell-ipc). That file is included last, so it overrides the originals;
`keybinds.kdl` itself is not changed. `shell-ipc` passes the command to Noctalia when Noctalia runs, or translates it for
MacShell (launcher → Spotlight, control center, wallpapers, volume, media, lock, ...).
**After editing keybinds.kdl, run `bash setup.sh install` again** to regenerate it.

### Lock screen

Under MacShell, `session lock` (Super+L) starts MacLock. It checks the password with `/etc/pam.d/hyprlock` or, when
hyprlock is not installed, `/etc/pam.d/login` (hyprlock's file is just `auth include login`). If MacLock fails to start,
`shell-ipc` starts Noctalia and locks with Noctalia's lock screen instead: the key never silently does nothing.

## Docs

| | |
|---|---|
| [docs/REVERT.md](docs/REVERT.md) | going back to stock Noctalia, step by step and in an emergency |
| [docs/UPDATES.md](docs/UPDATES.md) | CachyOS updates, Quickshell/Qt breakage, pulling upstream MacShell |
| [docs/CHANGES-FROM-UPSTREAM.md](docs/CHANGES-FROM-UPSTREAM.md) | every difference from upstream MacShell |
| [CHANGELOG.md](CHANGELOG.md) | what changed when |

## Licence

MIT, same as upstream (see [LICENSE](LICENSE)).
