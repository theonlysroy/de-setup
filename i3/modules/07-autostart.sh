#!/usr/bin/env bash
#===============================================================================
# 07-autostart.sh — i3 autostart script
#   Launches all shared services: diodon, dunst, blueman, etc.
#   Script at ~/.config/i3/scripts/i3-autostart.sh
#===============================================================================

configure_07_autostart() {
    log_info "Creating i3 autostart script..."

    ensure_dir "${I3_SCRIPTS}"

    local autostart_script="${I3_SCRIPTS}/i3-autostart.sh"

    cat > "$autostart_script" <<'AUTOSTART'
#!/usr/bin/env bash
# i3-autostart.sh — Start all shared services for i3 desktop
# Called from i3 config: exec_always ~/.config/i3/scripts/i3-autostart.sh

set -euo pipefail

# ── Wait for X to be ready ──
sleep 1

# ── Display setup ──
if command -v feh &>/dev/null; then
    ~/.local/bin/i3-set-wallpaper --init 2>/dev/null || true
fi

# ── Polkit agent (for authentication dialogs) ──
/usr/lib/policykit-1-gnome/polkit-gnome-authentication-agent-1 &
/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 & 2>/dev/null || true

# ── Clipboard (Diodon) ──
if command -v diodon &>/dev/null; then
    diodon --background &
fi

# ── Notifications (Dunst) ──
if command -v dunst &>/dev/null; then
    dunst -config ~/.config/i3/dunst/dunstrc &
fi

# ── Bluetooth applet ──
if command -v blueman-applet &>/dev/null; then
    blueman-applet &
fi

# ── Audio ──
if command -v pulseaudio &>/dev/null; then
    pulseaudio --start 2>/dev/null || true
fi

# ── Power management ──
if command -v xfce4-power-manager &>/dev/null; then
    xfce4-power-manager &
fi

# ── Network Manager applet ──
if command -v nm-applet &>/dev/null; then
    nm-applet &
fi

# ── Screenshots directory ──
mkdir -p "${HOME}/Pictures/Screenshots"

# ── Set cursor theme ──
xsetroot -cursor_name left_ptr 2>/dev/null || true
AUTOSTART
    chmod +x "$autostart_script"

    log_ok "Autostart script created: ${autostart_script}"
    log_info "  → Starts: diodon, dunst, blueman, pulseaudio, nm-applet, power manager"
}