#!/usr/bin/env bash
# setup.sh: install or remove the noctalia-macshell shell switcher (niri and Hyprland).
#
#   bash setup.sh install     snapshot your config, link the scripts, add the launcher entries and compositor snippet
#   bash setup.sh uninstall   undo everything install did (Noctalia autostart comes back)
#   bash setup.sh status      show what is installed
#
# Everything install changes is marked with "[noctalia-macshell]" so uninstall can find it again.
# Snapshots: ~/.local/share/noctalia-macshell/backups/<timestamp>/  (restore with: bash setup.sh restore [timestamp])
# This does NOT install packages and does NOT run upstream MacShell's install.sh.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
BIN="$HOME/.local/bin"
APPS="$DATA/applications"
BACKUPS="$DATA/noctalia-macshell/backups"
MARK="[noctalia-macshell]"
MARK_RE='\[noctalia-macshell\]'
QS_LINK="$CONF/quickshell/MacShell"

say() { printf '  %s\n' "$*"; }
die() { printf 'setup.sh: %s\n' "$*" >&2; exit 1; }

# ── snapshot / restore ──────────────────────────────────────────────────────────────────────────────
SNAP_PATHS=(.config/niri .config/hypr .config/noctalia .local/state/noctalia/settings.toml .config/alacritty
            .config/kitty .config/gtk-3.0 .config/gtk-4.0 .config/qt6ct .config/fish/config.fish)
snapshot() {
    local ts; ts="$(date +%Y%m%d-%H%M%S)"; local dst="$BACKUPS/$ts"
    mkdir -p "$dst"
    for p in "${SNAP_PATHS[@]}"; do
        [ -e "$HOME/$p" ] || continue
        mkdir -p "$dst/$(dirname "$p")"; cp -a "$HOME/$p" "$dst/$p"
    done
    echo "$ts" > "$BACKUPS/LATEST"
    say "snapshot: $dst"
}
restore() {
    local ts="${1:-$(cat "$BACKUPS/LATEST" 2>/dev/null || true)}"; local src="$BACKUPS/$ts"
    [ -n "$ts" ] && [ -d "$src" ] || die "no snapshot '$ts' in $BACKUPS"
    echo "Restoring $src (the current files are snapshotted first)."
    snapshot
    for p in "${SNAP_PATHS[@]}"; do
        [ -e "$src/$p" ] || continue
        rm -rf "${HOME:?}/$p"; mkdir -p "$HOME/$(dirname "$p")"; cp -a "$src/$p" "$HOME/$p"
        say "restored ~/$p"
    done
}

# ── links ───────────────────────────────────────────────────────────────────────────────────────────
link() { # link <target> <link path>: back up a real file that is in the way
    local target="$1" path="$2"
    mkdir -p "$(dirname "$path")"
    if [ -e "$path" ] && [ ! -L "$path" ]; then mv "$path" "$path.pre-noctalia-macshell"; say "moved old $path aside (.pre-noctalia-macshell)"; fi
    ln -sfn "$target" "$path"; say "linked $path"
}
unlink_ours() { # remove a link only if it points into this repo; put a moved-aside original back
    local path="$1"
    if [ -L "$path" ] && [[ "$(readlink "$path")" == "$REPO"/* ]]; then rm "$path"; say "removed $path"; fi
    if [ -e "$path.pre-noctalia-macshell" ] && [ ! -e "$path" ]; then mv "$path.pre-noctalia-macshell" "$path"; say "put back original $path"; fi
}

# ── niri ────────────────────────────────────────────────────────────────────────────────────────────
niri_install() {
    local main="$CONF/niri/config.kdl"
    [ -f "$main" ] || return 0
    echo "niri:"
    link "$REPO/niri/shell-switch.kdl" "$CONF/niri/cfg/shell-switch.kdl"
    grep -qF "$MARK" "$main" || printf '\ninclude "./cfg/shell-switch.kdl" // %s shell switcher, delete this line to undo\n' "$MARK" >> "$main"
    # the switcher starts Noctalia now: comment out the old autostart line(s)
    local f
    for f in "$main" "$CONF"/niri/cfg/*.kdl; do
        [ -L "$f" ] && continue
        sed -i -E "/$MARK_RE/! s#^([[:space:]]*)(spawn(-sh)?-at-startup[[:space:]]+\"noctalia\"[[:space:]]*)\$#\1// $MARK \2#" "$f"
    done
    if command -v niri >/dev/null && ! niri validate -c "$main" >/dev/null 2>&1; then
        niri_uninstall; die "niri validate failed, changes rolled back"
    fi
    say "niri config valid"
}
niri_uninstall() {
    local main="$CONF/niri/config.kdl" f
    [ -f "$main" ] || return 0
    echo "niri:"
    sed -i "/include \"\.\/cfg\/shell-switch\.kdl\" \/\/ \[noctalia-macshell\]/d" "$main"
    sed -i '${/^$/d}' "$main"
    for f in "$main" "$CONF"/niri/cfg/*.kdl; do
        [ -L "$f" ] && continue
        sed -i -E "s#^([[:space:]]*)// \[noctalia-macshell\] #\1#" "$f"
    done
    unlink_ours "$CONF/niri/cfg/shell-switch.kdl"
    command -v niri >/dev/null && niri validate -c "$main" >/dev/null 2>&1 && say "niri config valid"
}

# ── Hyprland ────────────────────────────────────────────────────────────────────────────────────────
hypr_install() {
    local lua="$CONF/hypr/hyprland.lua" conf="$CONF/hypr/hyprland.conf"
    if [ -f "$lua" ]; then
        echo "Hyprland (Lua):"
        link "$REPO/hypr/shell-switch.lua" "$CONF/hypr/shell-switch.lua"
        grep -qF "$MARK" "$lua" || printf '\nrequire("shell-switch") -- %s shell switcher, delete this line to undo\n' "$MARK" >> "$lua"
        sed -i -E "/$MARK_RE/! s#^([[:space:]]*)(.*exec(_cmd)?[[:space:]]*\(?[[:space:]]*[\"']noctalia[\"'].*)\$#\1-- $MARK \2#" "$lua"
        say "check that no other line in hyprland.lua starts noctalia or macshell-start"
    elif [ -f "$conf" ]; then
        echo "Hyprland (hyprland.conf):"
        link "$REPO/hypr/shell-switch.conf" "$CONF/hypr/shell-switch.conf"
        grep -qF "$MARK" "$conf" || printf '\nsource = ~/.config/hypr/shell-switch.conf # %s shell switcher, delete this line to undo\n' "$MARK" >> "$conf"
        sed -i -E "/$MARK_RE/! s#^([[:space:]]*)(exec(-once)?[[:space:]]*=[[:space:]]*noctalia[[:space:]]*)\$#\1\# $MARK \2#" "$conf"
        say "check that no other exec-once line starts noctalia or macshell-start"
    fi
}
hypr_uninstall() {
    local lua="$CONF/hypr/hyprland.lua" conf="$CONF/hypr/hyprland.conf"
    if [ -f "$lua" ]; then
        echo "Hyprland (Lua):"
        sed -i '/require("shell-switch") -- \[noctalia-macshell\]/d' "$lua"
        sed -i -E 's#^([[:space:]]*)-- \[noctalia-macshell\] #\1#' "$lua"
        unlink_ours "$CONF/hypr/shell-switch.lua"
    fi
    if [ -f "$conf" ]; then
        echo "Hyprland (hyprland.conf):"
        sed -i '/source = ~\/.config\/hypr\/shell-switch.conf # \[noctalia-macshell\]/d' "$conf"
        sed -i -E 's@^([[:space:]]*)# \[noctalia-macshell\] @\1@' "$conf"
        sed -i '${/^$/d}' "$conf"
        unlink_ours "$CONF/hypr/shell-switch.conf"
    fi
}

# ── commands ────────────────────────────────────────────────────────────────────────────────────────
install() {
    echo "Installing the noctalia-macshell shell switcher from $REPO"
    snapshot
    echo "scripts:"
    link "$REPO/bin/shell-switch" "$BIN/shell-switch"
    link "$REPO/bin/macshell-start" "$BIN/macshell-start"
    echo "MacShell (Quickshell config):"
    link "$REPO/MacShell" "$QS_LINK"
    echo "launcher entries:"
    mkdir -p "$APPS"
    for d in "$REPO"/applications/*.desktop; do
        sed "s#@HOME@#$HOME#g" "$d" > "$APPS/$(basename "$d")"; say "wrote $APPS/$(basename "$d")"
    done
    command -v update-desktop-database >/dev/null && update-desktop-database "$APPS" >/dev/null 2>&1 || true
    niri_install
    hypr_install
    echo
    echo "Done. Nothing was restarted: the shell you are running now keeps running."
    echo "Switch from the app launcher ('Switch Shell: ...'), with Super+Ctrl+Alt+M / +N, or run: shell-switch macshell"
}
uninstall() {
    echo "Removing the noctalia-macshell shell switcher"
    snapshot
    [ -x "$BIN/shell-switch" ] && "$BIN/shell-switch" noctalia || true
    niri_uninstall
    hypr_uninstall
    echo "launcher entries:"
    for d in "$REPO"/applications/*.desktop; do rm -f "$APPS/$(basename "$d")" && say "removed $APPS/$(basename "$d")"; done
    echo "scripts and MacShell link:"
    unlink_ours "$BIN/shell-switch"; unlink_ours "$BIN/macshell-start"; unlink_ours "$QS_LINK"
    echo
    echo "Done. Noctalia starts at login again, as before. Snapshots are kept in $BACKUPS"
}
status() {
    for p in "$BIN/shell-switch" "$BIN/macshell-start" "$QS_LINK" "$CONF/niri/cfg/shell-switch.kdl" "$CONF/hypr/shell-switch.lua" "$CONF/hypr/shell-switch.conf"; do
        if [ -L "$p" ]; then echo "linked     $p -> $(readlink "$p")"; elif [ -e "$p" ]; then echo "file       $p"; fi
    done
    ls "$APPS"/shell-switch-*.desktop 2>/dev/null | sed 's/^/launcher   /'
    grep -rlF "$MARK" "$CONF/niri" "$CONF/hypr" 2>/dev/null | sed 's/^/edited     /'
    [ -x "$BIN/shell-switch" ] && "$BIN/shell-switch" status
    echo "snapshots: $(ls "$BACKUPS" 2>/dev/null | grep -v LATEST | wc -l) in $BACKUPS"
}

case "${1:-}" in
    install) install ;;
    uninstall) uninstall ;;
    status) status ;;
    restore) restore "${2:-}" ;;
    snapshot) snapshot ;;
    *) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
