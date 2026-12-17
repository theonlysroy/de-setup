#!/usr/bin/env bash
#===============================================================================
# 11-apps.sh — Default applications and env vars for i3
#===============================================================================

configure_11_apps() {
    log_info "Configuring default applications for i3..."

    # ── Profile env vars ──
    local profile_file="${HOME}/.profile"
    append_if_missing "$profile_file" 'export TERMINAL="alacritty"'
    append_if_missing "$profile_file" 'export BROWSER="brave"'
    append_if_missing "$profile_file" 'export EDITOR="nvim"'
    append_if_missing "$profile_file" 'export VISUAL="nvim"'

    # ── Ensure screenshots dir ──
    ensure_dir "${HOME}/Pictures/Screenshots"

    # ── Set default terminal via update-alternatives ──
    if command -v update-alternatives &>/dev/null && command -v alacritty &>/dev/null; then
        log_info "Run manually to set default terminal:"
        log_info "  sudo update-alternatives --set x-terminal-emulator /usr/bin/alacritty"
    fi

    log_ok "Applications configured."
    log_info "  → Terminal: Alacritty"
    log_info "  → Browser: Brave"
    log_info "  → Editor: Neovim"
}