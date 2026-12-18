# XFCE User-Specific Setup

A modular XFCE desktop configuration installer that installs everything to the user's home directory (`~/.config/xfce/`).

Fonts are handled separately by `../fonts/install.sh`. The first run from a TTY installs required packages and writes `~/.xinitrc` so you can start XFCE with `startx` (no display manager).

## Directory Structure

```
xfce/
├── install.sh              # Run as normal user (no sudo)
├── modules/
│   ├── 00-utils.sh         # Shared utilities
│   ├── 00-bootstrap.sh     # TTY phase: packages + ~/.xinitrc (startxfce4)
│   ├── 01-desktop.sh       # XFCE desktop settings (xfconf: panel, workspaces, keybinds, WM)
│   ├── 02-themes.sh        # GTK/xfwm4 themes → ~/.local/share/themes/
│   ├── 03-wallpaper.sh     # Wallpaper images → ~/.config/xfce/wallpapers/
│   ├── 04-rofi.sh          # Rofi config → ~/.config/xfce/rofi/
│   ├── 05-dunst.sh         # Dunst config → ~/.config/xfce/dunst/
│   ├── 06-alacritty.sh     # Alacritty config → ~/.config/xfce/alacritty/
│   ├── 07-clipboard.sh     # Diodon clipboard → ~/.config/xfce/diodon/
│   ├── 08-monitor.sh       # Display script → ~/.config/xfce/scripts/
│   ├── 09-screenshot.sh    # Screenshot script → ~/.config/xfce/scripts/
│   ├── 10-apps.sh          # Default apps, audio, bluetooth, battery
│   └── 11-scripts.sh       # Symlink all scripts to ~/.local/bin/
├── configs/                # Static configuration files
│   ├── rofi/
│   └── dunst/
├── scripts/                # Executable scripts
│   ├── set-wallpaper.sh
│   ├── toggle-theme.sh
│   ├── xrandr-setup.sh
│   ├── screenshot.sh
│   └── keybind-help.sh
└── themes/                 # Color theme definitions
    ├── cool/colors.conf
    └── warm/colors.conf
```

## Quick Start

The setup runs in two phases because `xfconf-query` only works inside a live XFCE session. Run it as your normal user (**not** with `sudo`), and do not use a display manager — the TTY bootstrap disables common display managers automatically.

```bash
# 1. Install fonts first (sudo required)
sudo ./fonts/install.sh

# 2. From the TTY, run the installer as your normal user
bash ./xfce/install.sh
#    - Phase 1 installs packages and writes ~/.xinitrc (launches XFCE via startxfce4)

# 3. Start the desktop from the TTY
startx

# 4. Inside XFCE, open a terminal and re-run the installer
bash ./xfce/install.sh
#    - The script auto-detects the XFCE session and applies xfconf settings
```

If both XFCE and i3 are installed, choose the session when starting X:

```bash
startx                 # default session from ~/.config/de-setup/session
DE_SESSION=xfce startx # force XFCE
DE_SESSION=i3 startx   # force i3
```

## Design

- **Two-phase TTY-first**: packages + `~/.xinitrc` first, then xfconf settings on re-run inside XFCE
- **No display manager**: `~/.xinitrc` starts XFCE with `startxfce4` from `startx`
- **User-specific**: Everything goes to `~/.config/xfce/` and `~/.local/`
- **Modular**: Each concern in its own file
- **Symlinked configs**: Rofi, Dunst, Alacritty configs are symlinked from `~/.config/xfce/` to their standard locations
- **Scripts in PATH**: All scripts symlinked to `~/.local/bin/`