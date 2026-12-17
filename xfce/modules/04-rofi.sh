#!/usr/bin/env bash
#===============================================================================
# 04-rofi.sh — Rofi launcher configuration
#   Config in ~/.config/xfce/rofi/
#   Symlinked to ~/.config/rofi/ so rofi finds it automatically
#===============================================================================

configure_04_rofi() {
    log_info "Configuring Rofi..."

    local rofi_dir="${XFCE_CONFIG}/rofi"
    ensure_dir "${rofi_dir}"
    ensure_dir "${rofi_dir}/themes"

    # ── Main config ──
    if [[ -f "${CONFIGS_DIR}/rofi/config.rasi" ]]; then
        install_xfce_config "${CONFIGS_DIR}/rofi/config.rasi" "rofi/config.rasi"
    else
        # Write default config
        cat > "${rofi_dir}/config.rasi" <<ROFICONF
/* ~/.config/xfce/rofi/config.rasi */
configuration {
    modes: "combi";
    combi-modes: "run,drun,window";
    display-on: "mouse";
    font: "JetBrainsMono Nerd Font 11";
    show-icons: true;
    width: 40;
    lines: 8;
    columns: 1;
    spacing: 2;
    padding: 4;
    location: 0;
    terminal: "alacritty";
    scrollbar: false;
    sidebar-mode: false;
    case-sensitive: false;
    sort: true;
    sorting-method: "fzf";
    matching: "fuzzy";
}

@theme "${rofi_dir}/themes/xfce-theme.rasi"
ROFICONF
    fi

    # ── Theme file ──
    if [[ -f "${CONFIGS_DIR}/rofi/xfce-theme.rasi" ]]; then
        install_xfce_config "${CONFIGS_DIR}/rofi/xfce-theme.rasi" "rofi/themes/xfce-theme.rasi"
    else
        # Write a minimal theme
        cat > "${rofi_dir}/themes/xfce-theme.rasi" <<ROFITHEME
/* XFCE Rofi theme */
* {
    background:     #0f1419;
    background-alt: #1a1f2e;
    foreground:     #e6e6e6;
    selected:       #38bdf8;
    active:         #38bdf8;
    urgent:         #fb923c;

    border-color: #38bdf8;
    spacing: 2;
    padding: 4;
    margin: 0;
}

window {
    transparency: "real";
    background-color: @background;
    border: 1px solid @border-color;
    width: 40%;
    location: center;
    anchor: center;
    fullscreen: false;
}

mainbox {
    children: [ inputbar, listview ];
}

inputbar {
    background-color: @background-alt;
    text-color: @foreground;
    padding: 4px;
    border: 0;
}

listview {
    background-color: @background;
    columns: 1;
    lines: 8;
    cycle: true;
    dynamic: true;
}

element {
    padding: 4px;
    background-color: transparent;
    text-color: @foreground;
}

element selected {
    background-color: @selected;
    text-color: #0f1419;
}

element-icon {
    size: 24px;
}

element-text {
    vertical-align: 0.5;
    horizontal-align: 0.0;
}
ROFITHEME
    fi

    # ── Symlink to standard location ──
    symlink_config_to_standard "${rofi_dir}/config.rasi" "${HOME}/.config/rofi/config.rasi"

    log_ok "Rofi configured."
    log_info "  → ${rofi_dir}/config.rasi"
    log_info "  → ${rofi_dir}/themes/xfce-theme.rasi"
}