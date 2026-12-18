#!/usr/bin/env bash
#===============================================================================
# xfce-keybind-help — rofi-based keybind reference
#   Triggered by Super+Shift+/ (configured in 11-keybinds.sh)
#===============================================================================

cat <<'EOF' | rofi -dmenu -p "Keybinds" -theme-str 'window {width: 50%;} listview {lines: 25;}'
Super+Return        → Launch terminal (Alacritty)
Super+Shift+b       → Launch browser (Brave)
Super+b             → Launch browser (LibreWolf)
Super+e             → Launch file manager (Thunar)
Super+d / Super+Space → Rofi launcher (combi)
Super+Tab           → Window switcher (rofi)
Super+Shift+/       → This keybind reference
Super+v             → Clipboard history (Diodon)
Super+Shift+s       → Screenshot (area/window/screen)
Print               → Full screenshot
Super+F5            → Toggle theme (cool/warm)
Super+F6            → Wallpaper picker
Super+1..6          → Switch to workspace 1..6
Super+Tab           → Next workspace
Super+Shift+Tab     → Previous workspace
Super+Left/Right    → Tile window left/right
Super+Up/Down       → Tile window top/bottom
Super+f             → Toggle fullscreen
Super+Shift+arrows  → Move window to workspace
Super+Shift+,/.     → Move window between monitors
XF86AudioRaise      → Volume up
XF86AudioLower      → Volume down
XF86AudioMute       → Mute audio
XF86MicMute         → Mute microphone
XF86BrightnessUp    → Brightness up
XF86BrightnessDown  → Brightness down
Super+l             → Lock screen
EOF