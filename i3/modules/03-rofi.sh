#!/usr/bin/env bash
#===============================================================================
# 03-rofi.sh — Rofi launcher configuration for i3
#   Config in ~/.config/i3/rofi/
#   Referenced by i3 config with -config flag
#===============================================================================

configure_03_rofi() {
    log_info "Configuring Rofi for i3..."

    local rofi_dir="${I3_CONFIG}/rofi"
    ensure_dir "${rofi_dir}"

    cat > "${rofi_dir}/config.rasi" <<ROFICONF
/* ~/.config/i3/rofi/config.rasi */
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

@theme "${rofi_dir}/i3-theme.rasi"
ROFICONF

    cat > "${rofi_dir}/i3-theme.rasi" <<ROFITHEME
/* i3 Rofi theme — matches i3 color scheme */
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

    log_ok "Rofi configured for i3."
    log_info "  → ${rofi_dir}/config.rasi"
    log_info "  → ${rofi_dir}/i3-theme.rasi"
}