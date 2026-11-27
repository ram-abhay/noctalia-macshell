# Going back to stock Noctalia

Noctalia stays installed and updated the whole time. MacShell never touches its files.

## Just switch back (keeps everything installed)

Any of these:

- app launcher → **Switch Shell: Noctalia**
- `Super+Ctrl+Alt+N`
- `shell-switch noctalia`

Noctalia is also what starts at the next login from then on.

## Remove the switcher completely

```bash
bash ~/Dokumente/noctalia-macshell/setup.sh uninstall
```

This switches to Noctalia, removes the include/require line and puts back the original `spawn-at-startup "noctalia"` (niri) or exec line (Hyprland). It also removes the launcher entries and the links in `~/.local/bin` and `~/.config/quickshell`. Your config is snapshotted first. The repo folder stays; delete it by hand if you want.

## Emergency: no bar, no launcher

1. Press `Super+Ctrl+Alt+N`. This works without any shell running.
2. If that does nothing, open a terminal (niri: `Super+T` or `Super+Return`) and run `shell-switch noctalia`.
3. Still broken after a login: go to a text console (`Ctrl+Alt+F3`), log in, and run:

   ```bash
   echo noctalia > ~/.local/state/noctalia-macshell/current-shell
   bash ~/Dokumente/noctalia-macshell/setup.sh uninstall
   ```

   Then go back with `Ctrl+Alt+F1` (or reboot).

## Stuck on the lock screen

MacLock uses your normal login password. If it does not take it, or the lock screen is blank:

1. `Ctrl+Alt+F3`, log in on the text console.
2. Find out why: `tail -50 ~/.local/state/macshell/MacShell.log` and `ls /run/user/$(id -u)/quickshell/by-id/`.
3. Unlocking needs a lock client that accepts the password. Start Noctalia's:
   `WAYLAND_DISPLAY=wayland-1 noctalia & sleep 2; WAYLAND_DISPLAY=wayland-1 noctalia msg session lock`
   then go back with `Ctrl+Alt+F1` (or F2) and unlock with Noctalia. Killing the locker does **not** unlock niri:
   that is on purpose, so a crash can never leave the screen open.
4. Switch back to Noctalia for good with `shell-switch noctalia`.

## Restore a whole snapshot

Every `setup.sh install`, `uninstall` and `restore` first copies niri, Hyprland, Noctalia, Alacritty, kitty, GTK, qt6ct and fish config to `~/.local/share/noctalia-macshell/backups/<timestamp>/`.

```bash
ls ~/.local/share/noctalia-macshell/backups/
bash ~/Dokumente/noctalia-macshell/setup.sh restore 20261127-094945   # the one taken before anything was changed
```

`restore` snapshots the current state first, so it can be undone too.

Snapshots on the laptop:

| Snapshot | Taken |
|---|---|
| `20261127-094945` | before the fork existed (original setup) |
| `20261127-095232` | right before `setup.sh install` |
