#!/usr/bin/env bash
#===============================================================================
# 05-dunst.sh — Notification daemon (Dunst) configuration
#   Config in ~/.config/xfce/dunst/
#   Symlinked to ~/.config/dunst/ so dunst finds it
#===============================================================================

configure_05_dunst() {
    log_info "Configuring Dunst notifications..."

    local dunst_dir="${XFCE_CONFIG}/dunst"
    ensure_dir "${dunst_dir}"

    if [[ -f "${CONFIGS_DIR}/dunst/dunstrc" ]]; then
        install_xfce_config "${CONFIGS_DIR}/dunst/dunstrc" "dunst/dunstrc"
    else
        # Write default config
        cat > "${dunst_dir}/dunstrc" <<DUNSTRC
# ~/.config/xfce/dunst/dunstrc
[global]
    monitor = 0
    follow = mouse
    geometry = "320x50-10+40"
    height = 200
    word_wrap = yes
    align = left
    vertical_alignment = top
    ellipsize = middle
    stack_duplicates = true
    hide_duplicate_count = false
    origin = top-center
    offset = "0x20"
    width = 320
    show_action_buttons = true
    frame_width = 1
    frame_color = "#38bdf8"
    separator_color = frame
    corner_radius = 0
    font = "JetBrainsMono Nerd Font 10"
    line_height = 2
    format = "<b>%s</b>\\n%b"
    markup = full
    timeout = 5
    idle_threshold = 30
    history_length = 30
    sound = "/usr/share/sounds/freedesktop/stereo/message-new-instant.oga"
    mouse_left_click = close_current
    mouse_middle_click = pause
    mouse_right_click = context
    icon_position = left
    min_icon_size = 32
    max_icon_size = 64

[urgency_low]
    background = "#1a1f2e"
    foreground = "#6b7280"
    timeout = 5
    frame_color = "#6b7280"

[urgency_normal]
    background = "#1a1f2e"
    foreground = "#e6e6e6"
    timeout = 5
    frame_color = "#38bdf8"

[urgency_critical]
    background = "#2e1a1a"
    foreground = "#fb923c"
    timeout = 0
    frame_color = "#fb923c"
DUNSTRC
    fi

    # ── Symlink to standard location ──
    symlink_config_to_standard "${dunst_dir}/dunstrc" "${HOME}/.config/dunst/dunstrc"

    log_ok "Dunst configured."
    log_info "  → ${dunst_dir}/dunstrc"
}