#!/usr/bin/env bash
#===============================================================================
# 07-clipboard.sh — Clipboard manager (Diodon) configuration
#   Config in ~/.config/xfce/diodon/
#   Autostart .desktop in ~/.config/autostart/
#===============================================================================

configure_07_clipboard() {
    log_info "Configuring Diodon clipboard..."

    local diodon_dir="${XFCE_CONFIG}/diodon"
    ensure_dir "${diodon_dir}"

    cat > "${diodon_dir}/diodon.conf" <<DIODCONF
[Diodon]
store-selection=false
store-clipboard=true
max-history-items=100
clear-on-shutdown=true
keep-running-in-background=true
show-editor-on-middle-click=false
DIODCONF

    # ── Autostart entry ──
    local autostart_dir="${HOME}/.config/autostart"
    ensure_dir "${autostart_dir}"
    cat > "${autostart_dir}/diodon.desktop" <<DESKEOF
[Desktop Entry]
Type=Application
Name=Diodon Clipboard Manager
Comment=System-wide clipboard manager
Exec=diodon --background
Terminal=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
DESKEOF

    log_ok "Diodon configured."
    log_info "  → ${diodon_dir}/diodon.conf"
    log_info "  → ${autostart_dir}/diodon.desktop"
}