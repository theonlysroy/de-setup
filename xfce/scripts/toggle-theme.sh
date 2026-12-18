#!/usr/bin/env bash
#===============================================================================
# toggle-theme.sh — Toggle between COOL and WARM theme + wallpaper
#   - Switches GTK theme, xfwm4 theme, and wallpaper
#   - Uses rofi for selection
#===============================================================================

COOL_WALL="${HOME}/.wallpaper-cool.jpg"
WARM_WALL="${HOME}/.wallpaper-warm.jpg"
COLOR_DIR="/usr/share/xfce-setup/colors"

# If we have only 2 themes, just toggle
current_theme=$(xfconf-query -c xfsettings -p /Net/ThemeName 2>/dev/null || echo "")

if [[ "$current_theme" == *"cool"* ]]; then
    new_theme="warm"
else
    new_theme="cool"
fi

# Offer choice via rofi if interactive
choice=$(printf "cool\nwarm" | rofi -dmenu -p "Select Theme" -theme-str 'window {width: 30%;}')

[[ -z "$choice" ]] && exit 0

case "$choice" in
    cool)
        xfconf-query -c xfsettings -p /Net/ThemeName -s "xfce-cool"
        xfconf-query -c xfwm4 -p /general/theme -s "xfce-cool"
        xfconf-query -c xfce4-desktop -lv | grep "last-image" | awk '{print $1}' | while read -r prop; do
            xfconf-query -c xfce4-desktop -p "$prop" -s "$COOL_WALL"
        done
        ;;
    warm)
        xfconf-query -c xfsettings -p /Net/ThemeName -s "xfce-warm"
        xfconf-query -c xfwm4 -p /general/theme -s "xfce-warm"
        xfconf-query -c xfce4-desktop -lv | grep "last-image" | awk '{print $1}' | while read -r prop; do
            xfconf-query -c xfce4-desktop -p "$prop" -s "$WARM_WALL"
        done
        ;;
esac

xfdesktop --reload 2>/dev/null || true
notify-send "Theme" "Switched to ${choice}"