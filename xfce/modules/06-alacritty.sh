#!/usr/bin/env bash
#===============================================================================
# 06-alacritty.sh — Alacritty terminal configuration
#   Config in ~/.config/xfce/alacritty/
#   Symlinked to ~/.config/alacritty/
#===============================================================================

configure_06_alacritty() {
    log_info "Configuring Alacritty..."

    local alacritty_dir="${XFCE_CONFIG}/alacritty"
    ensure_dir "${alacritty_dir}"

    # Check skel for reference config
    local skel_config="${SCRIPT_DIR}/../skel/.config/alacritty/alacritty.toml"
    if [[ -f "$skel_config" ]]; then
        install_xfce_config "$skel_config" "alacritty/alacritty.toml"
    else
        # Write default config
        cat > "${alacritty_dir}/alacritty.toml" <<ALACRITTY
# ~/.config/xfce/alacritty/alacritty.toml
[env]
TERM = "alacritty"

[window]
decorations = "Full"
opacity = 1.0
dynamic_title = true

[font]
size = 10.0

[font.normal]
family = "Iosevka Nerd Font"
style = "Regular"

[font.bold]
family = "Iosevka Nerd Font"
style = "Bold"

[font.italic]
family = "Iosevka Nerd Font"
style = "Italic"

[colors]
draw_bold_text_with_bright_colors = true

[colors.primary]
background = "#0f1419"
foreground = "#e6e6e6"

[colors.normal]
black   = "#0f1419"
red     = "#f38ba8"
green   = "#a6e3a1"
yellow  = "#f9e2af"
blue    = "#89b4fa"
magenta = "#cba6f7"
cyan    = "#89b4fa"
white   = "#e6e6e6"

[colors.bright]
black   = "#585b70"
red     = "#f38ba8"
green   = "#a6e3a1"
yellow  = "#f9e2af"
blue    = "#89b4fa"
magenta = "#cba6f7"
cyan    = "#89b4fa"
white   = "#ffffff"

[selection]
save_to_clipboard = true

[cursor]
style = "Block"
unfocused_hollow = true

[mouse]
hide_when_typing = true

[shell]
program = "/usr/bin/fish"
ALACRITTY
    fi

    # ── Symlink to standard location ──
    symlink_config_to_standard "${alacritty_dir}/alacritty.toml" "${HOME}/.config/alacritty/alacritty.toml"

    log_ok "Alacritty configured."
    log_info "  → ${alacritty_dir}/alacritty.toml"
}