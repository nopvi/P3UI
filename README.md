# P3UI

Hyprland desktop theme that mixes Material You dynamic color with the Persona 3 Reload "Dark Hour" menu style: cobalt blue backdrops, icy paper cards, ink outlines, cyan/red cuts and heavy italic type.

This is my personal Arch + Hyprland setup, cleaned up so it can be dropped into another machine. It's a config set, not a full distro. Tested with Hyprland 0.57.2 using its Lua config on a 1920x1080 display at scale 1.0.

## Preview

![Desktop](docs/screenshots/desktop.webp)

| | |
|:---:|:---:|
| ![Wofi launcher](docs/screenshots/launcher.webp) | ![SwayNC control center](docs/screenshots/control-center.webp) |
| Wofi app launcher (`SUPER + R`) | SwayNC control center with a notification (`SUPER + N`) |
| ![Power menu](docs/screenshots/power-menu.webp) | ![Kitty and Starship](docs/screenshots/terminal.webp) |
| Wofi power menu (`SUPER + M`) | Kitty + fastfetch + Starship |

## What's in it

- **Hyprland** (`config/hypr/`) — Lua config split into modules: monitors, colors, general, animations, binds, rules, autostart. Material 3 bezier curves and springs, rounded windows, gradient borders, blur, shadows and dimming.
- **Dynamic colors** (`config/matugen/`, `local/bin/m3-theme`) — matugen builds the palette from the active wallpaper and writes themes for Hyprland, Kitty, Waybar, SwayNC, Wofi, SwayOSD, Starship, hyprlock and GTK 3/4. `m3-theme` runs matugen and reloads the running session.
- **Waybar** (`config/waybar/`) — top bar with launcher button, workspaces, clock/calendar, tray, network, Bluetooth, volume, brightness, battery and power button. Backlight and battery are auto-detected.
- **SwayNC** (`config/swaync/`) — control center and notification daemon. Wi-Fi/Bluetooth toggles, lock/power buttons, volume, brightness, calendar, MPRIS and notifications.
- **Wofi** (`config/wofi/`) — Dark Hour app launcher, power menu and clipboard history picker.
- **Rest** — Kitty, Starship, SwayOSD, hyprlock/hypridle, GTK 3/4.
- **Wallpaper** — `wallpapers/m3-persona3-dark-hour.png` (2560x1440).

Generated theme files are committed too, so the desktop still looks right even before matugen is run again.

## Install

Arch Linux or an Arch-based distro. Run as your normal user.

```bash
git clone https://github.com/nopvi/P3UI.git
cd P3UI
./install.sh --deps
```

`--deps` installs the packages in `packages.txt` with pacman. To install packages yourself:

```bash
xargs sudo pacman -S --needed -- < packages.txt
./install.sh
```

The installer:

1. Backs up existing target configs to `~/.local/state/p3ui-backup-<timestamp>/`.
2. Copies configs to `~/.config`, `m3-theme` to `~/.local/bin`, and the wallpaper to `~/Pictures/Wallpapers/`.
3. Replaces `@HOME@` placeholders with your actual home path.
4. Writes the default theme state, runs matugen, and restarts Waybar/SwayNC plus the autostart services if Hyprland is running.

Flags: `--no-backup`, `--no-apply`, `--help`.

After install:

- Log out and back in if Hyprland isn't already loading `~/.config/hypr/hyprland.lua`. This repo uses the Lua config API from Hyprland 0.57; an old `hyprland.conf` won't read these files.
- Check `config/hypr/monitors.lua` for the monitor rule. It currently targets `eDP-1` with a fallback for any output.
- Keep `~/.local/bin` in `PATH` if you want to run `m3-theme` directly.

## Keybinds

| Key | Action |
| --- | --- |
| `SUPER + R` | App launcher |
| `SUPER + Q` | Kitty |
| `SUPER + E` | Files (Nautilus) |
| `SUPER + M` | Power menu |
| `SUPER + N` | Toggle control center |
| `SUPER + ALT + V` | Clipboard history |
| `SUPER + L` | Lock screen |
| `SUPER + SHIFT + R` | Reload theme files |
| `SUPER + S` | Toggle scratchpad |
| `SUPER + SHIFT + S` | Move window to scratchpad |
| `Print` | Screenshot region |
| `SUPER + Print` | Screenshot full screen |
| `SUPER + SHIFT + Print` | Screenshot active window |

The full list is in `config/hypr/binds.lua`.

## Theme switching

```bash
m3-theme                                   # re-apply saved state
m3-theme ~/Pictures/Wallpapers/other.png   # theme from another wallpaper
m3-theme --light                           # switch to light mode
m3-theme --mode dark                       # dark / light / smart
m3-theme --scheme scheme-vibrant           # matugen scheme type
m3-theme --index 2                         # source color index
```

Defaults are dark mode, `scheme-vibrant`, source index 2, and the included wallpaper. State is kept in `~/.local/state/m3-theme/`.

The cobalt/paper/red P3 colors are fixed in the CSS templates. matugen's Material roles (primary, secondary, surfaces, etc.) follow the wallpaper, so changing wallpaper shifts the accents while the P3 cards stay the same.

## Repo layout

```
P3UI/
├── config/
│   ├── hypr/          # Lua modules + scripts (autostart, power menu, clipboard, screenshot, reload)
│   ├── waybar/        # config.jsonc + generated style.css
│   ├── swaync/        # config.json, style.css, control-center-bg.png
│   ├── wofi/          # launcher config, style.css, launcher-bg.png
│   ├── matugen/       # config.toml + templates
│   ├── kitty/
│   ├── swayosd/
│   ├── gtk-3.0/
│   ├── gtk-4.0/
│   └── starship.toml
├── local/bin/m3-theme
├── wallpapers/m3-persona3-dark-hour.png
├── docs/screenshots/
├── install.sh
├── packages.txt
└── LICENSE
```

## Notes

- Layout is tuned for 1920x1080 at scale 1.0. On other resolutions or scaling you may want to tweak Wofi sizes (`config/wofi/config`), SwayNC width (`config/swaync/config.json`) and Waybar height/margins (`config/waybar/config.jsonc`, `config/waybar/style.css`).
- Keyboard layout is `us` in `config/hypr/general.lua`.
- hypridle locks after 10 minutes and turns the panel off after 12. There is no automatic suspend.
- Files generated by matugen: `hypr/colors.lua`, `hypr/hyprlock.conf`, `waybar/style.css`, `swaync/style.css`, `wofi/style.css`, `swayosd/style.css`, `kitty/m3-theme.conf`, `starship.toml`, `gtk-3.0/gtk.css`, `gtk-4.0/gtk.css`. Edit the templates in `config/matugen/templates/` instead of the outputs.
- `@HOME@` placeholders appear in the repo copies of files that reference images by absolute path (`matugen/config.toml`, Wofi/SwayNC CSS, Wofi config, SwayOSD config). `install.sh` fills them in.

## Credits

- **Persona 3 / Persona 3 Reload** — ATLUS and SEGA. This is an unofficial fan theme, not affiliated with or endorsed by them. No game files or official artwork are included.
- **Wallpaper and card backgrounds** (`m3-persona3-dark-hour.png`, `control-center-bg.png`, `launcher-bg.png`) were produced for this project.
- **Software and assets** — [Hyprland](https://github.com/hyprwm/Hyprland), [Waybar](https://github.com/Alexays/Waybar), [SwayNotificationCenter](https://github.com/EveeDeve/sway-notification-center), [Wofi](https://hg.sr.ht/~scoopta/wofi), [Matugen](https://github.com/InioX/matugen), [awww](https://codeberg.org/LGFae/awww), [Kitty](https://github.com/kovidgoyal/kitty), [Starship](https://starship.rs), [SwayOSD](https://github.com/ErikReider/SwayOSD), [hyprlock](https://github.com/hyprwm/hyprlock), [adw-gtk3](https://github.com/lassekongo83/adw-gtk3), [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme), [Inter](https://rsms.me/inter/), [JetBrains Mono Nerd Font](https://github.com/ryanoasis/nerd-fonts).
- **Material 3 / Material You** — Google ([m3.material.io](https://m3.material.io)).

## License

MIT, see [LICENSE](LICENSE). Third-party projects, fonts, icons and trademarks remain under their own licenses.
