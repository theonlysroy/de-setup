# XFCE User-Specific Setup

A modular XFCE desktop configuration installer that installs everything to the user's home directory (`~/.config/xfce/`).

No system-wide changes — fonts are handled separately by `../fonts/install.sh`.

## Directory Structure

```
xfce/
├── install.sh              # Run as normal user (no sudo)
├── modules/
│   ├── 00-utils.sh         # Shared utilities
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

```bash
# 1. Install fonts first (sudo required)
sudo ./fonts/install.sh

# 2. Install XFCE configs (as your normal user)
bash ./xfce/install.sh

# 3. Log out and log back in
```

## Design

- **User-specific**: Everything goes to `~/.config/xfce/` and `~/.local/`
- **Modular**: Each concern in its own file
- **Symlinked configs**: Rofi, Dunst, Alacritty configs are symlinked from `~/.config/xfce/` to their standard locations
- **Scripts in PATH**: All scripts symlinked to `~/.local/bin/`