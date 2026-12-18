# de-setup

Modular desktop environment setup for XFCE and i3 on the same system.

## Structure

```
de-setup/
├── fonts/             # System-wide font installer (run with sudo)
├── xfce/              # XFCE user config → ~/.config/xfce/
├── i3/                # i3 user config → ~/.config/i3/
├── shared/            # Shared themes, wallpapers, assets
├── requirements.txt   # Feature requirements
└── readme.md          # This file
```

## Setup Order

### 1. Fonts (system-wide, requires sudo)

```bash
sudo ./fonts/install.sh
```

Installs JetBrainsMono + Iosevka Nerd Fonts and fontconfig for Bengali, Hindi, and Emoji fallback. Downloads show progress and fail with a clear error on timeout/network problems.

> The XFCE and i3 installers must be run as your normal user, **not** with `sudo`. They call `sudo` internally only to install packages and disable any display manager.

### 2. XFCE Desktop (two-phase, TTY-first)

```bash
# From the TTY (no desktop session running)
bash ./xfce/install.sh   # installs packages + ~/.xinitrc, writes file configs
startx                   # starts XFCE via ~/.xinitrc -> startxfce4
bash ./xfce/install.sh   # re-run inside XFCE to apply xfconf settings
```

Installs everything to `~/.config/xfce/`:
- Desktop settings (xfconf applied inside XFCE)
- GTK/xfwm4 themes
- Rofi, Dunst, Alacritty
- Clipboard (Diodon), screenshot, display
- All scripts symlinked to `~/.local/bin/`

### 3. i3 Desktop (TTY installation)

```bash
# From the TTY (no desktop session running)
bash ./i3/install.sh     # installs packages + ~/.xinitrc + all i3 configs
startx                   # starts i3 via ~/.xinitrc
```

Installs everything to `~/.config/i3/`:
- i3 config
- Polybar panel
- Rofi, Dunst, Alacritty
- Autostart script for shared services
- All scripts symlinked to `~/.local/bin/`

### Starting a Session Without a Display Manager

No display manager is used; the TTY bootstrap disables common display managers and `~/.xinitrc` launches the selected desktop from the TTY:

```bash
startx                 # default session (~/.config/de-setup/session)
DE_SESSION=xfce startx # force XFCE
DE_SESSION=i3 startx   # force i3
```

