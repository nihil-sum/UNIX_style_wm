# UNIX Style WM — Solaris / IBM AIX CDE FVWM3 Workstation

[English](README.md) | [简体中文](README.zh-CN.md)

A **FVWM3** desktop configuration styled after classic 1990s **Sun Solaris / IBM AIX Common Desktop Environment (CDE)** Motif workstations, built for X11 (currently used on NixOS with LightDM or `startx`).

## Features

- **Authentic Motif / CDE chrome**: Raised 3D beveled borders and titlebars (`BorderWidth 6`, `HandleWidth 6`, `TitleStyle Height 24`), classic Motif window buttons (menu dash, iconify dot, maximize box), and chiseled MWM-style menus.
- **Per-monitor CDE Front Panel**: Dynamic `FvwmButtons` dock (`frontpanel.fvwm`) automatically spawned and centered at the bottom of each active RandR monitor by `scripts/sync-panels.sh`, with per-monitor `EwmhBaseStruts` (`92px`).
  - Left/right textured handle grips
  - Analog X11 clock (`urclock`), `FvwmScript-CDECalendar` date tile, and `FvwmScript-CDEStatus` live telemetry strip (CPU / MEM / BAT / VOL)
  - Launcher buttons with upward subpanel drawers (`Term`, `Files`, `Web`, `Style`, `Tools`)
  - Central 2×2 workspace switcher bay (`One · Main`, `Two · Dev`, `Three · Web`, `Four · Sys`) with Lock, Exit, Pager toggle, and Window List buttons
- **Multi-display & NVIDIA Reverse PRIME**: `scripts/setup-displays.sh` associates `NVIDIA-G0` with `modesetting` when needed and extends `HDMI-1-0` (`1920x1080@60`) to the right of `eDP-1`.
- **Live palette switching**: Switch between four built-in CDE color palettes from the **Style Manager** menu. `scripts/set-palette.sh` persists the selection and syncs FVWM3, Fcitx5, Dunst (`dunstrc`), `stalonetray` (`stalonetrayrc`), GTK2/GTK3 (`CDE-Workstation`), and XFile (`xfile-colors.xrdb`).
  - `solaris-cde` (Crimson / Teal)
  - `aix-workstation` (Steel / Stone)
  - `solaris-terracotta` (Brick / Sand)
  - `motif-graphite` (Dark Slate / Graphite)
- **Backdrops & wallpapers**: Supports tiled XBM patterns (`weave`, `paver`, `lattice`, `circuit`, `stipple`, `solid`) and `feh` wallpapers (`ibm-aix-stripes.jpg`, `solaris-teal-geometric.jpg`, `unix-cad-topography.jpg`), with optional per-workspace backgrounds.
- **Companion workstation setup**:
  - `picom` (`xrender`, `vsync`, zero corner-radius, no shadows/fading)
  - `dunst` (palette-synced top-right notifications with zero corner-radius)
  - `stalonetray` (toggleable system tray anchored below `FvwmPager` on the primary monitor)
  - `XFile` Motif file manager wrapper (`scripts/launch-xfile.sh`, falling back to `~/repos/xfile/result/bin/xfile` then `pcmanfm`)
  - `urxvt` / `xterm` retro P31 phosphor green theme (`IBM Plex Mono` + `Noto Sans Mono CJK SC`, `Xft.dpi: 120`) in `dotfiles-backup/Xresources`
  - Session initialization for LightDM / `startx` (`dotfiles-backup/xprofile` and `dotfiles-backup/xinitrc`), including `fcitx5`, `xss-lock`, polkit agent, `blueman-applet`, `qtalarm`, and low-battery alerts (`scripts/battery-watch.sh`).

## Repository Layout

```text
~/.fvwm/
├── config                  # Main FVWM3 config (workspaces, styles, menus, bindings)
├── frontpanel.fvwm         # CDE Front Panel (FvwmButtons) template
├── picom.conf              # Motif-safe compositor config (zero radius / zero fade)
├── dunstrc                 # Notification daemon config (auto-synced by set-palette.sh)
├── stalonetrayrc           # System tray config (auto-synced by set-palette.sh)
├── xfile-colors.xrdb       # XFile Motif colors (auto-synced by set-palette.sh)
├── palettes/               # Switchable CDE color schemes (*.fvwm)
├── backdrops/              # Classic tiled XBM patterns (*.xbm)
├── wallpapers/             # Workstation wallpaper images (*.jpg)
├── icons/                  # Custom XPM icons for panel, handles, and desktop icons
├── dotfiles-backup/        # Snapshots of ~/.xinitrc, ~/.xprofile, and ~/.Xresources
└── scripts/
    ├── FvwmScript-CDECalendar
    ├── FvwmScript-CDESession
    ├── FvwmScript-CDEStatus
    ├── backup-dotfiles.sh  # Snapshot dotfiles and commit changes in ~/.fvwm
    ├── battery-watch.sh    # Low/critical battery notifications
    ├── cde-dmenu.sh        # Palette-styled dmenu_run launcher
    ├── launch-clock.sh     # Palette-aware urclock wrapper
    ├── launch-xfile.sh     # XFile launcher with fallbacks
    ├── lock-screen.sh      # i3lock / slock / xlock wrapper with palette color
    ├── media-ctl.sh        # pamixer / brightnessctl control with Dunst OSD
    ├── menu-wallpapers.sh  # Dynamic wallpaper menu generator
    ├── screenshot.sh       # maim + xclip screenshot helper
    ├── set-backdrop.sh     # XBM backdrop & feh wallpaper manager
    ├── set-palette.sh      # Live palette switcher & cross-toolkit sync
    ├── setup-displays.sh   # xrandr + NVIDIA Reverse PRIME setup
    ├── sync-panels.sh      # Per-monitor Front Panel & strut synchronizer
    ├── sysinfo.sh          # Telemetry probe for FvwmScript-CDEStatus
    └── toggle-tray.sh      # Toggle stalonetray visibility
```

Runtime state files (`.BGdefault`, `background.mode`, `background.ws.*.mode`, `per-workspace-bg.enabled`, `palettes/current.fvwm`, `backdrops/current.xbm`) are excluded via `.gitignore`.

## Key Dependencies

- **Core**: `fvwm3`, `xrandr`, `xrdb`, `picom`, `dunst`, `libnotify` (`notify-send`), `stalonetray`, `dmenu`, `feh`, `urclock`
- **Apps**: `urxvt` (and/or `xterm`, `alacritty`), `firefox`, `xfile` (or `pcmanfm`), `fcitx5`, `qtalarm`, `blueman`, `pavucontrol`, `arandr`, `htop`
- **Utilities**: `i3lock` (or `slock` / `xlock`), `xss-lock`, `pamixer`, `brightnessctl`, `maim`, `xclip`
- **Fonts**: `TeX Gyre Heros`, `IBM Plex Mono`, `Noto Sans Mono CJK SC`, `Terminus`

## Setup & Usage

1. Clone this repository to `~/.fvwm`:
   ```sh
   git clone git@github.com:nihil-sum/UNIX_style_wm.git ~/.fvwm
   ```
2. Copy the session dotfiles from `dotfiles-backup/` to your home directory (reviewing paths/display names in `~/.xprofile` and `scripts/setup-displays.sh` first):
   ```sh
   cp ~/.fvwm/dotfiles-backup/xinitrc ~/.xinitrc
   cp ~/.fvwm/dotfiles-backup/xprofile ~/.xprofile
   cp ~/.fvwm/dotfiles-backup/Xresources ~/.Xresources
   chmod +x ~/.xinitrc ~/.xprofile
   ```
3. Initialize a palette (creates `palettes/current.fvwm` and syncs companion configs):
   ```sh
   ~/.fvwm/scripts/set-palette.sh solaris-terracotta
   ```
4. Log in to **FVWM3** via your display manager (e.g. LightDM) or run `startx`.

### Backing Up Changes

Use `backup-dotfiles.sh` to copy `~/.xinitrc`, `~/.xprofile`, and `~/.Xresources` into `dotfiles-backup/` and commit all changes in `~/.fvwm`:

```sh
~/.fvwm/scripts/backup-dotfiles.sh "Describe your change"
git -C ~/.fvwm push
```

## Keybindings (`Alt` = `M`)

### Keyboard

| Shortcut | Action |
| :--- | :--- |
| `Alt + Return` | Open terminal (`urxvt`) |
| `Alt + d` | Run command (`dmenu`) |
| `Alt + b` | Open browser (`firefox`) |
| `Alt + q` | Close focused window |
| `Alt + Shift + q` | Open Session & Power dialog |
| `Alt + f` | Toggle maximize |
| `Alt + Shift + f` | Toggle fullscreen |
| `Alt + i` | Iconify (minimize) window |
| `Alt + s` | Toggle window shade |
| `Alt + Tab` | Window list |
| `Alt + Left / Right / Up / Down` | Snap window to left / right / top / bottom half |
| `Alt + 1..4` | Switch to workspace `One`..`Four` |
| `Alt + Shift + 1..4` | Move focused window to workspace `One`..`Four` |
| `Alt + p` | Toggle `FvwmPager` |
| `Alt + t` | Toggle `stalonetray` |
| `Alt + a` | Toggle `QTalarm` |
| `Alt + Shift + l` | Lock screen |
| `XF86AudioRaiseVolume / LowerVolume / Mute` | Adjust / mute audio with Dunst OSD |
| `XF86MonBrightnessUp / Down` | Adjust backlight with Dunst OSD |
| `Print` / `Shift + Print` | Full-screen / region screenshot (saved to `~/Pictures/Screenshots/` + copied to clipboard) |

### Mouse

- **Desktop background**: Left / Right-click opens Workspace Menu; Middle-click opens Window List.
- **Titlebar buttons**: Left dash (`1`) opens window menu (double-click or middle-click closes); inner square (`4`) iconifies; outer square (`2`) maximizes.
- **Titlebar**: Drag moves/raises, double-click maximizes, middle-click shades, right-click opens window menu.
- **Window**: `Alt + Left-drag` moves; `Alt + Right-drag` resizes.
