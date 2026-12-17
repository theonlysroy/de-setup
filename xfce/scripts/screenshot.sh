#!/usr/bin/env bash
#===============================================================================
# screenshot.sh — Interactive screenshot tool
#   - Invoke: xfce-screenshot [area|window|screen]
#   - Opens rofi selection if no argument given
#   - Saves to ~/Pictures/Screenshots/
#   - Copies to clipboard immediately
#===============================================================================

SCREENSHOT_DIR="${HOME}/Pictures/Screenshots"
mkdir -p "${SCREENSHOT_DIR}"

FILENAME="screenshot_$(date +%Y%m%d_%H%M%S).png"
FILEPATH="${SCREENSHOT_DIR}/${FILENAME}"

# Determine mode
MODE="${1:-}"

if [[ -z "$MODE" ]]; then
    MODE=$(printf "area\nwindow\nscreen" | rofi -dmenu -p "Screenshot" -theme-str 'window {width: 20%;}')
fi

case "$MODE" in
    area)
        maim -s --format png /tmp/screenshot_tmp.png
        ;;
    window)
        maim -i "$(xdotool getactivewindow)" --format png /tmp/screenshot_tmp.png
        ;;
    screen)
        maim --format png /tmp/screenshot_tmp.png
        ;;
    *)
        exit 0
        ;;
esac

# Copy to clipboard
xclip -selection clipboard -t image/png /tmp/screenshot_tmp.png

# Save to file
cp /tmp/screenshot_tmp.png "$FILEPATH"
rm /tmp/screenshot_tmp.png

notify-send "Screenshot" "Saved to: ${FILEPATH}"