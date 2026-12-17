#!/usr/bin/env bash
#===============================================================================
# 08-screenshot.sh — Screenshot utility for i3
#   Script in ~/.config/i3/scripts/
#   Symlinked to ~/.local/bin/
#===============================================================================

configure_08_screenshot() {
    log_info "Creating screenshot script for i3..."

    ensure_dir "${I3_SCRIPTS}"

    local script="${I3_SCRIPTS}/i3-screenshot.sh"

    cat > "$script" <<'SCREENSHOT'
#!/usr/bin/env bash
# i3-screenshot — Interactive screenshot (area, window, fullscreen)
# Requires: maim, xclip (install: sudo apt install maim xclip)

set -euo pipefail

SCREENSHOTS_DIR="${HOME}/Pictures/Screenshots"
mkdir -p "$SCREENSHOTS_DIR"
FILENAME="screenshot-$(date +%Y%m%d-%H%M%S).png"
FILEPATH="${SCREENSHOTS_DIR}/${FILENAME}"

CHOICE=$(echo -e "Select Area\nActive Window\nFull Screen" \
    | rofi -dmenu -p "Screenshot" -config ~/.config/i3/rofi/config.rasi 2>/dev/null \
    || echo "Full Screen")

case "$CHOICE" in
    "Select Area")
        maim -s "$FILEPATH" && xclip -selection clipboard -t image/png -i "$FILEPATH"
        notify-send "Screenshot saved" "$FILEPATH"
        ;;
    "Active Window")
        maim -i "$(xdotool getactivewindow)" "$FILEPATH" \
            && xclip -selection clipboard -t image/png -i "$FILEPATH"
        notify-send "Screenshot saved" "$FILEPATH"
        ;;
    *)
        maim "$FILEPATH" && xclip -selection clipboard -t image/png -i "$FILEPATH"
        notify-send "Screenshot saved" "$FILEPATH"
        ;;
esac
SCREENSHOT
    chmod +x "$script"

    log_ok "Screenshot script created: ${script}"
}