#!/usr/bin/env bash
# Material 3 Hyprland autostart — idempotent, safe to run repeatedly.
set -u

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/m3-theme"
WALLPAPER="$(cat "$STATE_DIR/wallpaper" 2>/dev/null || echo "$HOME/Pictures/Wallpapers/m3-persona3-dark-hour.png")"

# Notifications: keep SwayNC as the only daemon on the session bus
systemctl --user mask --now dunst.service >/dev/null 2>&1 || true
pkill -x dunst >/dev/null 2>&1 || true

# Wallpaper daemon
if ! pgrep -x awww-daemon >/dev/null 2>&1; then
    setsid awww-daemon >/dev/null 2>&1 &
    sleep 0.5
fi
if [ -f "$WALLPAPER" ]; then
    awww img "$WALLPAPER" \
        --transition-type grow \
        --transition-pos 0.5,0.52 \
        --transition-duration 1.2 \
        --transition-fps 60 >/dev/null 2>&1 &
fi

# Volume / brightness OSD
if ! pgrep -x swayosd-server >/dev/null 2>&1; then
    setsid swayosd-server \
        --config "$HOME/.config/swayosd/config.toml" \
        --style "$HOME/.config/swayosd/style.css" >/dev/null 2>&1 &
fi

# Status bar
pgrep -x waybar >/dev/null 2>&1 || setsid waybar >/dev/null 2>&1 &

# Control center + notification daemon
pgrep -x swaync >/dev/null 2>&1 || setsid swaync >/dev/null 2>&1 &

# Idle daemon (lock + DPMS)
pgrep -x hypridle >/dev/null 2>&1 || setsid hypridle >/dev/null 2>&1 &

# Tray applets
pgrep -x nm-applet >/dev/null 2>&1 || setsid nm-applet --indicator >/dev/null 2>&1 &
pgrep -x blueman-applet >/dev/null 2>&1 || setsid blueman-applet >/dev/null 2>&1 &

# Clipboard history watchers
if ! pgrep -f "wl-paste --type text --watch cliphist store" >/dev/null 2>&1; then
    setsid wl-paste --type text --watch cliphist store >/dev/null 2>&1 &
fi
if ! pgrep -f "wl-paste --type image --watch cliphist store" >/dev/null 2>&1; then
    setsid wl-paste --type image --watch cliphist store >/dev/null 2>&1 &
fi

exit 0
