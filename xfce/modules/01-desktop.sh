#!/usr/bin/env bash
#===============================================================================
# 01-desktop.sh — XFCE desktop settings (panel, workspaces, keybinds, WM)
#   All settings via xfconf-query (user-specific, stored in ~/.config/xfce4/)
#   Configuration values are read from configs/xfce-desktop.conf
#
#   NOTE: The xfce-cool theme must be installed first (module 02-themes)
#         for the xfwm4 theme setting to take effect.
#===============================================================================

configure_01_desktop() {
    log_info "Configuring XFCE desktop settings..."

    # ── Clock config (dual timezone) — standalone file, not xfconf ──
    local clock_file="${XFCE_CONFIG}/clock.rc"
    safe_write "$clock_file" \
"[clock]
timezones=Asia/Calcutta,Europe/London
display-format=%H:%M %d-%b-%y
display-secondiary-timezone=true
secondiary-timezone-format=%H:%M %Z
secondiary-timezone-location=auto
tooltip-format=%A %d %B %Y
font-name=JetBrainsMono Nerd Font 10"

    if ! is_xfce; then
        log_warn "Not running inside XFCE. Skipping xfconf settings (will apply on re-run inside XFCE)."
        return
    fi

    # ── Free <Super>Tab from XFCE's default window cycle binding ──
    xfconf-query -c xfce4-keyboard-shortcuts -p '/xfwm4/custom/<Super>Tab' -r 2>/dev/null || true

    # ── Reset panel before applying settings ──
    xfconf-query -c xfce4-panel -p /panels -r -R 2>/dev/null || true

    # ── Apply all settings from config file ──
    local config_file="${CONFIGS_DIR}/xfce-desktop.conf"
    if [[ -f "$config_file" ]]; then
        xfce_apply_config "$config_file"
        log_ok "Applied settings from: xfce-desktop.conf"
    else
        log_warn "Config file not found: ${config_file}"
    fi

    log_ok "Desktop settings applied."
    log_info "  → 6 workspaces, Super+1..6 to switch"
    log_info "  → Keybinds: terminal, browser, rofi, screenshot, etc."
    log_info "  → Panel: dual monitor, workspace switcher | clock | tray"
    log_info "  → WM: squared borders, no shadows, title left, close only"
}