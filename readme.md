# de-setup

Modular desktop environment setup for XFCE and i3 on the same system.

## Structure

```
de-setup/
├── fonts/             # System-wide font installer (only sudo-required part)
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

Installs JetBrainsMono + Iosevka Nerd Fonts and fontconfig for Bengali, Hindi, and Emoji fallback.

### 2. XFCE Desktop (user-specific)

```bash
bash ./xfce/install.sh
```

Installs everything to `~/.config/xfce/`:
- Desktop settings
- GTK/xfwm4 themes
- Rofi, Dunst, Alacritty
- Clipboard (Diodon), screenshot, display
- All scripts symlinked to `~/.local/bin/`

### 3. i3 Desktop (user-specific)

```bash
bash ./i3/install.sh
```

Installs everything to `~/.config/i3/`:
- i3 config
- Polybar panel
- Rofi, Dunst, Alacritty
- Autostart script for shared services
- All scripts symlinked to `~/.local/bin/`

### LightDM Session Selection

At the login screen:
- **XFCE Session**
- **i3**

