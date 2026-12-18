# Usage & Setup Guide

## Overview

This setup provides two independent desktop environments on the same system:

| Desktop | Session | Purpose |
|---------|---------|---------|
| **XFCE** | `xfce` | Office, general work |
| **i3** | `i3` | Development, tiling WM productivity |

Both share fonts at the system level. Everything else (configs, themes, keybinds, panels) is per-user and per-desktop, stored in `~/.config/xfce/` or `~/.config/i3/`.

---

## 1. Install Fonts (System-wide)

Run this step with `sudo`. Fonts are large files (~200MB+ each), so they're installed once system-wide instead of per-user. The desktop installers must be run as your normal user (not root); they call `sudo` themselves only for package installation.

```bash
sudo ./fonts/install.sh
```

This installs:
- **JetBrainsMono Nerd Font** — system/desktop UI font
- **Iosevka Nerd Font** — terminal font
- **Fontconfig** — Bengali, Hindi, and color emoji fallback

Run this once before setting up either desktop.

---

## 2. Set Up XFCE Desktop

Run this from a TTY (no desktop session running). No display manager is used.

```bash
# Phase 1 (TTY): install packages + write ~/.xinitrc
bash ./xfce/install.sh

# Start XFCE from the TTY
startx

# Phase 2 (inside XFCE): auto-detects XFCE and applies xfconf settings
bash ./xfce/install.sh
```

### What it does

Creates `~/.config/xfce/` with:
- **Desktop settings** — 6 workspaces, dual-monitor panel, window manager tweaks
- **Keybinds** — Super+Return (terminal), Super+d (rofi), Super+Shift+s (screenshot), etc.
- **Themes** — cool (blue/teal) and warm (orange/red) GTK/xfwm4 themes
- **Rofi** — combi launcher, compact look, cursor-aware monitor placement
- **Dunst** — notifications at top-center, collapsible, 320px width
- **Alacritty** — Iosevka font, fish shell, dark theme
- **Diodon** — clipboard manager, 100-item history, cleaned on shutdown
- **Display** — xrandr script for HDMI-1-0 (left) + eDP-1 (right)
- **Screenshot** — interactive picker (area/window/fullscreen), saves + clipboard
- **Autostart** — Diodon, Blueman, PulseAudio, power manager

All scripts are symlinked to `~/.local/bin/` so you can run them from anywhere:
```bash
xfce-set-wallpaper    # Rofi wallpaper picker
xfce-toggle-theme     # Switch cool/warm
xfce-screenshot       # Take screenshot
xfce-xrandr-setup     # Apply monitor layout
xfce-keybind-help     # Show keybinds in rofi
```

### After install

1. Re-run `bash ./xfce/install.sh` inside the XFCE session so it applies xfconf desktop settings
2. Restart the panel if needed: `xfce4-panel -r`

---

## 3. Set Up i3 Desktop

Run this from a TTY (no desktop session running). No display manager is used.

```bash
# TTY install: packages + ~/.xinitrc + all i3 configs
bash ./i3/install.sh

# Start i3 from the TTY
startx
```

### What it does

Creates `~/.config/i3/` with:
- **i3 config** — keybinds, 4px inner / 6px outer gaps, window rules, 6 workspaces
- **Polybar** — panel matching the XFCE layout: `[workspaces] | [clock IST+LON] | [audio bluetooth battery tray]`
- **Rofi** — combi launcher, i3-themed colors
- **Dunst** — same notification config as XFCE
- **Alacritty** — same terminal config as XFCE
- **Autostart** — `i3-autostart.sh` starts Diodon, Dunst, Blueman, PulseAudio, NM-applet, power manager
- **Wallpaper** — `i3-set-wallpaper` with feh, rofi picker, persistent across sessions
- **Screenshot** — `i3-screenshot` with maim + xclip
- **Display** — `i3-xrandr-setup` for monitor layout

All scripts are symlinked to `~/.local/bin/`:
```bash
i3-set-wallpaper      # Set wallpaper (rofi picker)
i3-toggle-theme       # Toggle cool/warm
i3-screenshot         # Take screenshot
i3-xrandr-setup       # Apply monitor layout
i3-keybind-help       # Show keybinds
```

### After install

1. On first launch, i3 may ask if you want to generate a config — choose **No** (the installer already created one)
2. Re-running `bash ./i3/install.sh` from inside i3 is optional; it reloads i3

---

## 4. Post-Install Steps

### Ensure `~/.local/bin` is in your PATH

The installer adds this to `~/.profile`, but if it doesn't take effect immediately:
```bash
echo 'export PATH="${PATH}:${HOME}/.local/bin"' >> ~/.profile
source ~/.profile
```

### Install required packages

The TTY phase of each installer runs the package installation automatically (via `apt-get`). If you prefer to install manually:

```bash
# XFCE essentials
sudo apt install xorg xinit dbus-x11 xfce4 xfce4-goodies xfce4-terminal

# i3 essentials
sudo apt install xorg xinit dbus-x11 i3-wm i3lock polybar picom

# Shared apps
sudo apt install alacritty fish rofi dunst diodon blueman \
                 pavucontrol pulseaudio pulseaudio-utils \
                 network-manager-gnome thunar xfce4-power-manager \
                 maim xclip xdotool brightnessctl feh x11-xserver-utils libnotify-bin

# Fonts (if not using the installer)
sudo apt install fonts-noto-color-emoji fonts-noto-cjk
```

### Starting a Desktop Without a Display Manager

The installer writes `~/.xinitrc`, which launches the desktop from the TTY using `startx`:

```bash
startx                 # default session (~/.config/de-setup/session)
DE_SESSION=xfce startx # force XFCE (uses startxfce4)
DE_SESSION=i3 startx   # force i3
```

Do not use a display manager. If one is enabled on boot, log in on a TTY and start the session manually with `startx`.

---

## 5. Day-to-Day Usage

### Switching between desktops

Exit the current session, return to the TTY, and start the other one with `DE_SESSION=<xfce|i3> startx`. Your user configs persist — both DEs read from the same home directory but keep their configs in separate folders (`~/.config/xfce/` vs `~/.config/i3/`).

### Shared keybinds (both DEs)

| Action | XFCE | i3 |
|--------|------|----|
| Terminal | Super+Return | Super+Return |
| Browser | Super+Shift+b | Super+Shift+b |
| Rofi launcher | Super+d / Super+Space | Super+d / Super+Space |
| Screenshot | Super+Shift+s | Super+Shift+s |
| Clipboard | Super+v | Super+v |
| Wallpaper picker | Super+F6 | Super+F6 |
| Theme toggle | Super+F5 | Super+F5 |
| Lock screen | Super+l | Super+l |
| Volume up/down/mute | XF86Audio* keys | XF86Audio* keys |

### i3-specific keybinds

| Action | Keybind |
|--------|---------|
| Focus window | Super+arrows |
| Move window | Super+Shift+arrows |
| Switch workspace | Super+1..6 |
| Move to workspace | Super+Shift+1..6 |
| Move to next monitor | Super+Shift+. |
| Toggle fullscreen | Super+f |
| Toggle floating | Super+Shift+Space |
| Kill window | Super+Shift+q |
| Reload i3 config | Super+Shift+c |
| Restart i3 | Super+Shift+r |

### XFCE-specific keybinds

| Action | Keybind |
|--------|---------|
| Tile window half-screen | Super+arrows |
| Toggle fullscreen | Super+f |
| Move window to workspace | Super+Shift+arrows |

---

## 6. Themes & Wallpapers

### 6.1 Theme Families

Two theme families are available:

- **Cool** (blue/teal) — default
- **Warm** (orange/red)

Toggle between them with **Super+F5** in either desktop.

### 6.2 Theme Zip Files — Location & Extraction

Theme archives are stored in the `scratch/` directory:

| Archive | Theme | Source |
|---------|-------|-------|
| `scratch/tam.zip` | `tam/ricetheme` | [ricetheme.com](https://ricetheme.com) |
| `scratch/ventus.zip` | `ventus/ventus` | [ricetheme.com](https://ricetheme.com) |
| `scratch/ricetheme.zip` | `ricetheme/ricetheme` | [ricetheme.com](https://ricetheme.com) |

#### Extracting themes

Unzip each archive into `shared/themes/` so the color-include files are available for all desktops:

```bash
# From the repo root
unzip scratch/tam.zip -d shared/themes/
unzip scratch/ventus.zip -d shared/themes/
unzip scratch/ricetheme.zip -d shared/themes/
```

After extraction, the structure looks like:

```
shared/themes/
├── tam/
│   └── ricetheme/
│       ├── .config/
│       │   ├── alacritty/ricetheme.toml
│       │   ├── kitty/ricetheme.conf
│       │   ├── rofi/themes/ricetheme.rasi
│       │   ├── polybar/ricetheme.ini
│       │   ├── tmux/ricetheme.conf
│       │   ├── nvim/colors/ricetheme.lua
│       │   ├── sway/ricetheme
│       │   ├── waybar/ricetheme.css
│       │   ├── hypr/ricetheme.lua
│       │   ├── fuzzel/ricetheme.ini
│       │   └── ghostty/themes/ricetheme
│       ├── palette.json
│       ├── vscode-settings.jsonc
│       └── README.txt
├── ventus/
│   └── ventus/
│       ├── .config/
│       │   ├── alacritty/ventus.toml
│       │   ├── kitty/ventus.conf
│       │   ├── rofi/themes/ventus.rasi
│       │   ├── polybar/ventus.ini
│       │   ├── tmux/ventus.conf
│       │   ├── nvim/colors/ventus.lua
│       │   ├── sway/ventus
│       │   ├── waybar/ventus.css
│       │   ├── hypr/ventus.lua
│       │   ├── fuzzel/ventus.ini
│       │   └── ghostty/themes/ventus
│       ├── palette.json
│       ├── vscode-settings.jsonc
│       └── README.txt
```

### 6.3 Organizing & Using Theme Includes

Each extracted theme provides color-include files for various applications. Each theme's `README.txt` explains how to load it. In general:

| App | Include file | How to load |
|-----|-------------|-------------|
| **Alacritty** | `alacritty/<theme>.toml` | `[general] import = ["~/.config/alacritty/<theme>.toml"]` |
| **Kitty** | `kitty/<theme>.conf` | `include <theme>.conf` in `kitty.conf` |
| **Rofi** | `rofi/themes/<theme>.rasi` | `@theme "<theme>"` in `config.rasi` |
| **Polybar** | `polybar/<theme>.ini` | `include-file = ~/.config/polybar/<theme>.ini` in `config.ini` |
| **Tmux** | `tmux/<theme>.conf` | `source-file ~/.config/tmux/<theme>.conf` in `tmux.conf` |
| **Neovim** | `nvim/colors/<theme>.lua` | `vim.cmd.colorscheme('<theme>')` in `init.lua` |
| **Sway/i3** | `sway/<theme>` | `include ~/.config/sway/<theme>` in `config` |
| **Waybar** | `waybar/<theme>.css` | `@import "<theme>.css";` in `style.css` |
| **Fuzzel** | `fuzzel/<theme>.ini` | `include=~/.config/fuzzel/<theme>.ini` in `fuzzel.ini` |
| **Ghostty** | `ghostty/themes/<theme>` | `theme = <theme>` in `config.ghostty` |
| **Hyprland** | `hypr/<theme>.lua` | `dofile(os.getenv("HOME") .. "/.config/hypr/<theme>.lua")` |
| **VS Code** | `vscode-settings.jsonc` | Merge the `workbench.colorCustomizations` and `editor.tokenColorCustomizations` keys into `~/.config/Code/User/settings.json` |

**To use a theme**, copy the relevant file(s) from `shared/themes/<theme>/<variant>/.config/<app>/` into your DE's corresponding `~/.config/<app>/` folder, then add the load line shown above.

> **Note:** These are third-party color schemes generated at [ricetheme.com](https://ricetheme.com). They are **not** required by the XFCE/i3 setup — the installer creates its own cool/warm themes. Use these if you want additional color options for specific apps.

### 6.4 Wallpapers

Wallpaper images are stored per desktop environment:

| Desktop | Wallpaper directory |
|---------|-------------------|
| **XFCE** | `~/.config/xfce/wallpapers/` |
| **i3** | `~/.config/i3/wallpapers/` |

#### Adding wallpapers

Simply drop `.jpg` or `.png` files into the appropriate directory:

```bash
# For XFCE
cp my-wallpaper.jpg ~/.config/xfce/wallpapers/

# For i3
cp my-wallpaper.jpg ~/.config/i3/wallpapers/
```

Then use the wallpaper picker (**Super+F6**) to select one.

#### Bulk-adding wallpapers from the repo

If you have a collection of wallpapers, place them in:

```
xfce/wallpapers/    # Copied to ~/.config/xfce/wallpapers/ during install
i3/wallpapers/      # Copied to ~/.config/i3/wallpapers/ during install
```

Re-run the corresponding installer to copy them over:
```bash
bash xfce/install.sh   # re-runs the wallpaper module
bash i3/install.sh     # re-runs the wallpaper module
```

Or copy manually:
```bash
cp xfce/wallpapers/* ~/.config/xfce/wallpapers/
cp i3/wallpapers/* ~/.config/i3/wallpapers/
```

#### Theme-linked wallpapers

The **cool** and **warm** theme toggle (Super+F5) uses specific wallpaper files at:

```bash
~/.wallpaper-cool.jpg
~/.wallpaper-warm.jpg
```

To set theme-linked wallpapers, save your images to these paths:
```bash
cp your-cool-wallpaper.jpg ~/.wallpaper-cool.jpg
cp your-warm-wallpaper.jpg ~/.wallpaper-warm.jpg
```

Now **Super+F5** will switch both the GTK theme *and* the wallpaper together.

---

## 7. Troubleshooting

**"Command not found" after install**
```bash
source ~/.profile
# exit the current session and start it again from the TTY: startx
```

**Display manager still starts at boot**
```bash
# The TTY bootstrap disables common display managers automatically.
# If one is still enabled, switch to a TTY and disable it manually:
sudo systemctl disable --now lightdm   # or gdm3, sddm, lxdm, xdm
```

**Polybar not showing in i3**
```bash
# Check for errors
killall polybar
polybar -c ~/.config/i3/polybar/config.ini main

# Install if missing
sudo apt install polybar
```

**Dunst not showing notifications**
```bash
dunst -config ~/.config/i3/dunst/dunstrc -print
# Check for errors in output
```

**Wallpaper not working**
```bash
# For XFCE
xfce-set-wallpaper

# For i3
i3-set-wallpaper --init
```

**Dual monitor not detected**
```bash
xfce-xrandr-setup   # or i3-xrandr-setup
# Edit the script if your monitor names differ:
# xrandr | grep " connected"
```

**Clipboard not working**
```bash
diodon --background
# Should show an icon in the tray
```
