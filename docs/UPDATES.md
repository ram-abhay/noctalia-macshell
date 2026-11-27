# Updates

## CachyOS system updates (`sudo pacman -Syu`)

Nothing in this fork lives in package-owned folders, so pacman never overwrites it. What can affect it:

| Package | Risk | What happens / what to do |
|---|---|---|
| `noctalia` | none | updates normally; it is your fallback shell |
| `quickshell` | medium | Quickshell's QML API changes between versions; MacShell may log errors or not start. The switcher then falls back to Noctalia by itself. |
| `qt6-*` | medium | if Qt is updated but `quickshell` is not rebuilt, Quickshell warns "built against Qt X but the system has Qt Y" and may crash. **This is the case right now** (built against 6.12.0, system 6.12.1). Usually fixed by the next `quickshell` rebuild in the repos. |
| icon theme | medium | with a Qt mismatch, Quickshell crashes on big SVG icon themes (Papirus). `macshell-start` then uses Adwaita by itself (log line "using Adwaita icons until quickshell is rebuilt"); Papirus comes back once the versions match. |
| `qt6-shadertools` | low | needed to recompile the glass shader; without it the shell uses the prebuilt `.qsb` files or plain blur |
| `niri` / `hyprland` | low–medium | niri/Hyprland IPC output can change; the compositor layer (planned) keeps this in one place |

If an update breaks MacShell:

1. You are already back on Noctalia (auto-fallback), or press `Super+Ctrl+Alt+N`.
2. Look at `~/.local/state/macshell/MacShell.log`.
3. Wait for the fixed package, or roll back that one package from the pacman cache:
   `sudo pacman -U /var/cache/pacman/pkg/quickshell-<old version>-x86_64.pkg.tar.zst`
   Do not pin Qt or Quickshell in `IgnorePkg`: partial upgrades on Arch break other things.

Tested versions:

| Date | Machine | quickshell | Qt | niri / Hyprland | Result |
|---|---|---|---|---|---|
| 2026-11-27 | laptop | 0.3.2 | 6.12.1 | niri 26.04 | starts; Hyprland-only parts fail (expected, port not done) |
| 2026-11-27 | laptop | 0.3.2-1.1 | 6.12.1-1.1 | niri 26.04 | runs through `niri-hypr-compat`, no Hyprland errors |

`niri` updates are the main risk for the translator: if niri changes its `event-stream` JSON, MacShell loses its window
and workspace info (the shell keeps running). Check `~/.local/state/macshell/niri-hypr-compat.log`.

## Updating the fork itself

```bash
cd ~/Dokumente/noctalia-macshell
git pull
```

The scripts and `MacShell/` are symlinks into this folder, so a pull takes effect at the next shell switch or login. Upstream's self-updater (`macshell-update`, `install.sh`) is **not** used. It would overwrite the fork.

## Pulling fixes from upstream MacShell

The upstream repo is the git remote `upstream`. Upstream has one main author, is pre-1.0 and changes quickly, so take fixes when they are worth it, not by default.

```bash
git fetch upstream
git log --oneline noctalia-macshell..upstream/main      # what is new
git merge upstream/main                                 # or: git cherry-pick <commit>
```

After a merge, check [CHANGES-FROM-UPSTREAM.md](CHANGES-FROM-UPSTREAM.md) is still true and add a line to [../CHANGELOG.md](../CHANGELOG.md).
