#!/usr/bin/env bash
#===============================================================================
# set-wallpaper.sh — rofi-based wallpaper selector
#   - Lists images from /usr/share/images/desktop_base/
#   - Applies to each connected monitor (XFCE quirk workaround)
#===============================================================================

WALLPAPER_DIR="/usr/share/images/desktop_base"
CACHE_DIR="${HOME}/.cache/xfce-wallpaper"

mkdir -p "${CACHE_DIR}"

# Get list of image files
mapfile -t images < <(find "${WALLPAPER_DIR}" -type f \( -iname '*.jpg' -o -iname '*.png' -o -iname '*.jpeg' \) | sort)

if [[ ${#images[@]} -eq 0 ]]; then
    notify-send "Wallpaper" "No images found in ${WALLPAPER_DIR}"
    exit 1
fi

# rofi menu to pick one
selected=$(printf '%s\n' "${images[@]}" | xargs -I{} basename "{}" \
    | rofi -dmenu -p "Select Wallpaper" -theme-str 'window {width: 40%;} listview {lines: 10;}')

[[ -z "$selected" ]] && exit 0

selected_path="${WALLPAPER_DIR}/${selected}"
[[ ! -f "$selected_path" ]] && { notify-send "Wallpaper" "File not found: $selected"; exit 1; }

# Apply to each connected monitor (XFCE quirk: each monitor needs separate config)
for output in $(xfconf-query -c xfce4-desktop -lv | grep "last-image" | awk '{print $1}' | sed 's|/last-image||'); do
    xfconf-query -c xfce4-desktop -p "${output}/last-image" -s "$selected_path"
done

# Also set via xfdesktop for good measure
xfdesktop --reload 2>/dev/null || true

notify-send "Wallpaper" "Set to: ${selected}"