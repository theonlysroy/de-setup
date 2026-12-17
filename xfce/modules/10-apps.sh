#!/usr/bin/env bash
#===============================================================================
# 10-apps.sh — Default applications, audio, bluetooth, battery configs
#   All user-specific, no system-wide changes
#===============================================================================

configure_10_apps() {
    log_info "Configuring applications, audio, bluetooth, battery..."

    # ── Default applications ──
    if is_xfce; then
        xfce_set "xfce4-session" "/general/terminal" "alacritty"
    fi

    # ── Profile env vars ──
    local profile_file="${HOME}/.profile"
    append_if_missing "$profile_file" 'export TERMINAL="alacritty"'
    append_if_missing "$profile_file" 'export BROWSER="brave"'
    append_if_missing "$profile_file" 'export EDITOR="nvim"'
    append_if_missing "$profile_file" 'export VISUAL="nvim"'

    # ── Audio: ensure pipewire/pulse starts ──
    local autostart_dir="${HOME}/.config/autostart"
    ensure_dir "${autostart_dir}"

    cat > "${autostart_dir}/pulseaudio.desktop" <<DESKEOF
[Desktop Entry]
Type=Application
Name=PulseAudio Sound System
Exec=pulseaudio --start
Terminal=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
DESKEOF

    # ── Bluetooth applet ──
    cat > "${autostart_dir}/blueman.desktop" <<DESKEOF
[Desktop Entry]
Type=Application
Name=Blueman Applet
Comment=Bluetooth manager applet
Exec=blueman-applet
Terminal=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
DESKEOF

    # ── Power manager ──
    if is_xfce && command -v xfce4-power-manager &>/dev/null; then
        xfce_set_bool "xfce4-power-manager" "/xfce4-power-manager/show-tray-icon" true
        xfce_set_int "xfce4-power-manager" "/xfce4-power-manager/power-button-action" 3
        xfce_set_int "xfce4-power-manager" "/xfce4-power-manager/lid-action-on-ac" 1
        xfce_set_int "xfce4-power-manager" "/xfce4-power-manager/lid-action-on-battery" 3
        xfce_set_int "xfce4-power-manager" "/xfce4-power-manager/critical-power-level" 5
    fi

    log_ok "Applications and services configured."
    log_info "  → Terminal: Alacritty"
    log_info "  → Browser: Brave"
    log_info "  → Editor: Neovim"
    log_info "  → Audio: PulseAudio autostart"
    log_info "  → Bluetooth: Blueman applet autostart"
}

append_if_missing() {
    local file="$1"
    local line="$2"
    if ! grep -qF "$line" "$file" 2>/dev/null; then
        echo "$line" >> "$file"
        log_info "Added to ${file}: ${line}"
    fi
}