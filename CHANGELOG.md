# Changelog

## 2026-11-27

- Forked from upstream MacShell 0.5.3 (`a4144b3`), branch `noctalia-macshell`.
- Added the shell switcher: `bin/shell-switch`, `bin/macshell-start`, launcher entries, niri and Hyprland snippets, `setup.sh`.
- Installed on the laptop (niri 26.04). Snapshot of the original setup: `~/.local/share/noctalia-macshell/backups/20261127-094945`.
- First test of unmodified MacShell on niri: it starts. `hyprctl` calls and Quickshell's Hyprland IPC (`j/clients`, `j/monitors`, `activewindow`) fail, as expected.
- Published as https://github.com/ram-abhay/noctalia-macshell (fork of 0-ss/MacShell); work is on branch `noctalia-macshell`, `main` mirrors upstream.
- niri support: `compat/niri-hypr-compat` makes niri look like Hyprland to MacShell (sockets, `hyprctl`, Lua dispatches). A test run shows no Hyprland errors.
- `bin/shell-ipc` + generated `cfg/shell-binds.kdl`: all 36 Noctalia keybinds work under both shells.
- MacLock installed; uses `/etc/pam.d/login` when hyprlock is not installed. Super+L falls back to Noctalia's lock if MacLock fails.
- Wallpaper under MacShell via awww, seeded with Noctalia's current wallpaper. niri layer rules for awww and MacShell's blur.
- `setup.sh status` no longer stops on machines without `~/.config/hypr`.
- Fix (first live test): MacShell's Settings window commands (float, resize, center) were applied to the focused window, because the translator did not understand title selectors and fell back to the focused window. It now resolves `address:`, `title:`, `class:`, `pid:` selectors and does nothing when no window matches. "Unmaximize" is no longer sent as niri's maximize toggle.
- `shell-switch` waits up to 20 s for MacShell (a cold start took ~11 s).
- Fix: the bottom half of the screen showed the wallpaper over all windows under MacShell. Cause: the niri layer rule forcing blur on `macdock`/`macbarbg`/`macspot`; niri blurs the whole surface rectangle (no `ignore_alpha` like Hyprland), and the Dock's surface covers the bottom half of the screen. Rule removed.
- Fix: Quickshell crashed (SIGSEGV in `QIcon::pixmap`) about 6 s after start with Papirus icons, because quickshell 0.3.2 is built for Qt 6.12.0 and Qt 6.12.1 is installed. `macshell-start` now detects the mismatch and uses Adwaita icons until quickshell is rebuilt.
- Fix: crashes a few seconds after start looped forever (the guard only counted crashes under 5 s). Now 4 crashes within 2 minutes hand over to Noctalia.
- Known: the menu bar shows the app id (`com.anthropic.Claude`) instead of the app name on niri.
- Two login sessions on the laptop: niri + Noctalia (switcher removed from niri with `setup.sh uninstall --only niri`; niri config identical to the original) and a new Hyprland 0.57 session with MacShell (`~/.config/hypr/hyprland.lua`, not in this repo; `hypr/shell-switch.lua` linked and required).
- `shell-switch` remembers the shell per compositor (`current-shell-niri`, `current-shell-hyprland`); default MacShell on Hyprland, Noctalia elsewhere.
- `setup.sh install|uninstall --only niri|hyprland`; Hyprland install no longer adds a second `require("shell-switch")`.
- `hypr/shell-switch.lua`: MacShell's layer rules (blur with `ignore_alpha`) and Noctalia's.
- MacBar: app name now updates once Quickshell has read the .desktop files (showed the app id right after start).
- Hyprland: `hypr/shell-switch.lua` sets `xray = false` on MacShell's glass layers. With `decoration.blur.xray` on (end-4 sets it), the bar / Dock blurred only the wallpaper, not the windows behind them.
- Docs: list of optional packages (screenshots need `grim` + `slurp`, brightness keys `brightnessctl`, ...).
- Docs: MacShell's Settings window needs window blur; configs that disable blur for all windows (end-4) need an `org.quickshell` exception.
