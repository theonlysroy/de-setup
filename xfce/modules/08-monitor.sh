#!/usr/bin/env bash
#===============================================================================
# 08-monitor.sh — Display/monitor configuration
#   xrandr script in ~/.config/xfce/scripts/
#   Symlinked to ~/.local/bin/
#===============================================================================

configure_08_monitor() {
    log_info "Configuring display setup..."

    local script_src="${SCRIPTS_DIR}/xrandr-setup.sh"
    local script_dst="${XFCE_SCRIPTS}/xrandr-setup.sh"

    ensure_dir "${XFCE_SCRIPTS}"

    if [[ -f "$script_src" ]]; then
        cp "$script_src" "$script_dst"
        chmod +x "$script_dst"
        log_ok "Copied: ${script_dst}"
    else
        # Create default script
        cat > "$script_dst" <<'XRANDR'
#!/usr/bin/env bash
# xrandr-setup.sh — Apply monitor layout
# HDMI-1-0 (left) | eDP-1 (right, primary)
set -euo pipefail

EXTERNAL="HDMI-1-0"
LAPTOP="eDP-1"

if xrandr | grep -q "^${EXTERNAL} connected"; then
    xrandr --output "$EXTERNAL" --mode 1920x1080 --rate 60 --left-of "$LAPTOP"
    xrandr --output "$LAPTOP" --mode 1920x1080 --rate 60 --right-of "$EXTERNAL"
    xrandr --output "$EXTERNAL" --primary
else
    xrandr --output "$LAPTOP" --mode 1920x1080 --rate 60 --primary
    xrandr --output "$EXTERNAL" --off
fi
XRANDR
        chmod +x "$script_dst"
    fi

    # ── Symlink to ~/.local/bin/ ──
    install_script "$script_dst" "xfce-xrandr-setup"

    # ── Autostart entry ──
    local autostart_dir="${HOME}/.config/autostart"
    ensure_dir "${autostart_dir}"
    cat > "${autostart_dir}/xfce-xrandr-setup.desktop" <<DESKEOF
[Desktop Entry]
Type=Application
Name=XFCE Display Setup
Comment=Apply monitor layout at login
Exec=${LOCAL_BIN}/xfce-xrandr-setup
Terminal=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
DESKEOF

    log_ok "Display setup ready."
    log_info "  → ${script_dst}"
    log_info "  → ${LOCAL_BIN}/xfce-xrandr-setup"
}