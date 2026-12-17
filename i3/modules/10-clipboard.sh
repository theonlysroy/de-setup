#!/usr/bin/env bash
#===============================================================================
# 10-clipboard.sh — Clipboard manager (Diodon) config for i3
#   Config in ~/.config/i3/diodon/
#===============================================================================

configure_10_clipboard() {
    log_info "Configuring Diodon for i3..."

    local diodon_dir="${I3_CONFIG}/diodon"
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

    log_ok "Diodon configured for i3."
    log_info "  → ${diodon_dir}/diodon.conf"
    log_info "  → Started via i3-autostart.sh"
}