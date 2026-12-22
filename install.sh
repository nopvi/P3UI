#!/usr/bin/env bash
# P3UI installer. Copies the theme into $HOME and applies it.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/m3-theme"
BACKUP_DIR=""

usage() {
    cat <<'EOF'
Usage: ./install.sh [options]

  --deps       install packages from packages.txt with pacman first
  --no-backup  don't back up existing configs
  --no-apply   only copy files; skip matugen and service restarts
  -h, --help   show this help
EOF
}

install_deps=0
do_backup=1
do_apply=1
for arg in "$@"; do
    case "$arg" in
        --deps)      install_deps=1 ;;
        --no-backup) do_backup=0 ;;
        --no-apply)  do_apply=0 ;;
        -h|--help)   usage; exit 0 ;;
        *)           echo "install.sh: unknown option: $arg" >&2; exit 1 ;;
    esac
done

if [ "$(id -u)" -eq 0 ]; then
    echo "Run as your normal user, not root." >&2
    exit 1
fi

if [ "$do_backup" -eq 1 ]; then
    BACKUP_DIR="$HOME/.local/state/p3ui-backup-$(date +%Y%m%d-%H%M%S)"
    mkdir -p "$BACKUP_DIR"
    for rel in \
        .config/hypr .config/waybar .config/swaync .config/wofi .config/matugen \
        .config/kitty .config/swayosd .config/gtk-3.0 .config/gtk-4.0 \
        .config/starship.toml .local/bin/m3-theme \
        Pictures/Wallpapers/m3-persona3-dark-hour.png
    do
        src="$HOME/$rel"
        if [ -e "$src" ]; then
            mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
            cp -a "$src" "$BACKUP_DIR/$rel"
        fi
    done
    if [ -z "$(find "$BACKUP_DIR" -type f -print -quit)" ]; then
        rmdir "$BACKUP_DIR" 2>/dev/null || true
        BACKUP_DIR=""
    fi
fi

if [ "$install_deps" -eq 1 ]; then
    if ! command -v pacman >/dev/null 2>&1; then
        echo "install.sh: --deps needs pacman (Arch Linux or a derivative)" >&2
        exit 1
    fi
    xargs sudo pacman -S --needed -- < "$ROOT/packages.txt"
fi

echo "Copying configs to $CONFIG_DIR"
mkdir -p "$CONFIG_DIR"
for d in hypr waybar swaync wofi matugen kitty swayosd; do
    mkdir -p "$CONFIG_DIR/$d"
    cp -a "$ROOT/config/$d/." "$CONFIG_DIR/$d/"
done
for f in gtk.css settings.ini; do
    install -Dm644 "$ROOT/config/gtk-3.0/$f" "$CONFIG_DIR/gtk-3.0/$f"
    install -Dm644 "$ROOT/config/gtk-4.0/$f" "$CONFIG_DIR/gtk-4.0/$f"
done
install -Dm644 "$ROOT/config/starship.toml" "$CONFIG_DIR/starship.toml"
install -Dm755 "$ROOT/local/bin/m3-theme" "$HOME/.local/bin/m3-theme"
install -Dm644 "$ROOT/wallpapers/m3-persona3-dark-hour.png" \
    "$HOME/Pictures/Wallpapers/m3-persona3-dark-hour.png"

# Files that reference assets by absolute path use @HOME@ in the repo.
HOME_ESC=${HOME//\\/\\\\}
HOME_ESC=${HOME_ESC//&/\\&}
HOME_ESC=${HOME_ESC//|/\\|}
for f in \
    "$CONFIG_DIR/matugen/config.toml" \
    "$CONFIG_DIR/matugen/templates/swaync.css" \
    "$CONFIG_DIR/matugen/templates/wofi.css" \
    "$CONFIG_DIR/swaync/style.css" \
    "$CONFIG_DIR/wofi/config" \
    "$CONFIG_DIR/wofi/style.css" \
    "$CONFIG_DIR/swayosd/config.toml"
do
    [ -f "$f" ] && sed -i "s|@HOME@|$HOME_ESC|g" "$f"
done

mkdir -p "$STATE_DIR"
printf '%s\n' "$HOME/Pictures/Wallpapers/m3-persona3-dark-hour.png" > "$STATE_DIR/wallpaper"
printf '%s\n' dark > "$STATE_DIR/mode"
printf '%s\n' scheme-vibrant > "$STATE_DIR/scheme"
printf '%s\n' 2 > "$STATE_DIR/index"

if [ "$do_apply" -eq 1 ]; then
    "$HOME/.local/bin/m3-theme" >/dev/null
    if command -v hyprctl >/dev/null 2>&1 && hyprctl monitors >/dev/null 2>&1; then
        pkill -x waybar 2>/dev/null || true
        pkill -x swaync 2>/dev/null || true
        sleep 0.4
        "$HOME/.config/hypr/scripts/autostart.sh" >/dev/null 2>&1 || true
    fi
fi

echo
echo "Done."
if [ -n "$BACKUP_DIR" ]; then
    echo "Backup: $BACKUP_DIR"
fi
echo "Log out and back in if Hyprland isn't loading ~/.config/hypr/hyprland.lua yet."
echo "Re-theme later with: m3-theme [wallpaper] [--mode dark|light]"
