#!/usr/bin/env bash
#===============================================================================
# 09-screenshot.sh — Interactive screenshot utility
#   Script in ~/.config/xfce/scripts/
#   Symlinked to ~/.local/bin/
#===============================================================================

configure_09_screenshot() {
    log_info "Configuring screenshot utility..."

    local script_src="${SCRIPTS_DIR}/screenshot.sh"
    local script_dst="${XFCE_SCRIPTS}/screenshot.sh"

    ensure_dir "${XFCE_SCRIPTS}"
    ensure_dir "${HOME}/Pictures/Screenshots"

    if [[ -f "$script_src" ]]; then
        cp "$script_src" "$script_dst"
        chmod +x "$script_dst"
        log_ok "Copied: ${script_dst}"
    else
        # Create default screenshot script
        cat > "$script_dst" <<'SCREENSHOT'
#!/usr/bin/env bash
# xfce-screenshot — Interactive screenshot (area, window, fullscreen)
# Uses maim + xclip (install: sudo apt install maim xclip)

set -euo pipefail

SCREENSHOTS_DIR="${HOME}/Pictures/Screenshots"
mkdir -p "$SCREENSHOTS_DIR"
FILENAME="screenshot-$(date +%Y%m%d-%H%M%S).png"
FILEPATH="${SCREENSHOTS_DIR}/${FILENAME}"

CHOICE=$(echo -e "Select Area\nActive Window\nFull Screen" | rofi -dmenu -p "Screenshot" -theme ~/.config/xfce/rofi/config.rasi 2>/dev/null || echo "Full Screen")

case "$CHOICE" in
    "Select Area")
        maim -s "$FILEPATH" && xclip -selection clipboard -t image/png -i "$FILEPATH"
        ;;
    "Active Window")
        maim -i "$(xdotool getactivewindow)" "$FILEPATH" && xclip -selection clipboard -t image/png -i "$FILEPATH"
        ;;
    *)
        maim "$FILEPATH" && xclip -selection clipboard -t image/png -i "$FILEPATH"
        ;;
esac

notify-send "Screenshot saved" "$FILEPATH"
SCREENSHOT
        chmod +x "$script_dst"
    fi

    # ── Symlink to ~/.local/bin/ ──
    install_script "$script_dst" "xfce-screenshot"

    log_ok "Screenshot utility ready."
    log_info "  → ${script_dst}"
    log_info "  → ${LOCAL_BIN}/xfce-screenshot"
}