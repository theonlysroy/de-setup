#!/usr/bin/env bash
#===============================================================================
# 06-wallpaper.sh — Wallpaper management for i3
#   Images in ~/.config/i3/wallpapers/
#   Scripts in ~/.config/i3/scripts/
#   Symlinked to ~/.local/bin/
#===============================================================================

configure_06_wallpaper() {
    log_info "Setting up wallpapers for i3..."

    ensure_dir "${I3_WALLPAPERS}"
    ensure_dir "${I3_SCRIPTS}"

    # ── Wallpaper setter script ──
    local set_script="${I3_SCRIPTS}/i3-set-wallpaper.sh"
    cat > "$set_script" <<'WALLSET'
#!/usr/bin/env bash
# i3-set-wallpaper — Set wallpaper with feh
# Usage: i3-set-wallpaper [--init | path/to/image.jpg]

set -euo pipefail

WALLPAPER_DIR="${HOME}/.config/i3/wallpapers"
CACHE_FILE="${HOME}/.cache/i3-wallpaper"

if [[ "${1:-}" == "--init" ]]; then
    # Restore last wallpaper
    if [[ -f "$CACHE_FILE" ]]; then
        WALL=$(cat "$CACHE_FILE")
        if [[ -f "$WALL" ]]; then
            feh --bg-scale "$WALL"
        fi
    else
        # Pick first image found
        for img in "$WALLPAPER_DIR"/*.{jpg,png}; do
            [[ -f "$img" ]] || continue
            feh --bg-scale "$img"
            echo "$img" > "$CACHE_FILE"
            break
        done
    fi
    exit 0
fi

if [[ -n "${1:-}" && -f "$1" ]]; then
    feh --bg-scale "$1"
    echo "$1" > "$CACHE_FILE"
    exit 0
fi

# Rofi picker
SELECTED=$(find "$WALLPAPER_DIR" -type f \( -name "*.jpg" -o -name "*.png" \) \
    | rofi -dmenu -p "Wallpaper" -config ~/.config/i3/rofi/config.rasi)

if [[ -n "$SELECTED" && -f "$SELECTED" ]]; then
    feh --bg-scale "$SELECTED"
    echo "$SELECTED" > "$CACHE_FILE"
fi
WALLSET
    chmod +x "$set_script"

    # ── Theme toggle script ──
    local toggle_script="${I3_SCRIPTS}/i3-toggle-theme.sh"
    cat > "$toggle_script" <<'TOGGLE'
#!/usr/bin/env bash
# i3-toggle-theme — Switch between cool/warm themes
# Uses tam/ventus theme files from ~/.config/i3/themes/

THEMES_DIR="${HOME}/.config/i3/themes"
CACHE="${HOME}/.cache/i3-theme"

CURRENT=$(cat "$CACHE" 2>/dev/null || echo "cool")

if [[ "$CURRENT" == "cool" ]]; then
    NEXT="warm"
else
    NEXT="cool"
fi

echo "$NEXT" > "$CACHE"
notify-send "Theme: $NEXT" "Switched to $NEXT color scheme"
# Theme switching is handled by polybar/i3 reload or manual config change
TOGGLE
    chmod +x "$toggle_script"

    log_ok "Wallpaper scripts created."
    log_info "  → ${set_script}"
    log_info "  → ${toggle_script}"
}