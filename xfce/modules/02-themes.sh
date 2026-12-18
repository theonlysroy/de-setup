#!/usr/bin/env bash
#===============================================================================
# 02-themes.sh — GTK & xfwm4 themes (cool/warm)
#   Installs to ~/.local/share/themes/
#   Color definitions to ~/.config/xfce/themes/
#===============================================================================

configure_02_themes() {
  log_info "Installing XFCE themes..."

  local cool_dir="${LOCAL_THEMES}/xfce-cool"
  local warm_dir="${LOCAL_THEMES}/xfce-warm"
  local color_dir="${XFCE_THEMES_SRC}"

  ensure_dir "${cool_dir}/gtk-3.0"
  ensure_dir "${cool_dir}/xfwm4"
  ensure_dir "${warm_dir}/gtk-3.0"
  ensure_dir "${warm_dir}/xfwm4"
  ensure_dir "${color_dir}"

    # ── Install COOL theme ──
    install_theme_family "cool" \
      "#0f1419" "#1a1f2e" "#e6e6e6" "#6b7280" "#38bdf8" "#0f172a"

    # ── Install WARM theme ──
    install_theme_family "warm" \
      "#1a0f0f" "#2e1a1a" "#e6e6e6" "#78716c" "#fb923c" "#1a0f0f"

    # ── Copy color definition files ──
    if [[ -f "${THEMES_DIR}/cool/colors.conf" ]]; then
      cp "${THEMES_DIR}/cool/colors.conf" "${color_dir}/cool.conf"
    fi
    if [[ -f "${THEMES_DIR}/warm/colors.conf" ]]; then
      cp "${THEMES_DIR}/warm/colors.conf" "${color_dir}/warm.conf"
    fi

    # ── GTK3 settings file (plain file, safe in TTY phase) ──
    mkdir -p "${HOME}/.config/gtk-3.0"
    cat > "${HOME}/.config/gtk-3.0/settings.ini" <<GTK3
[Settings]
gtk-font-name=JetBrainsMono Nerd Font 10
gtk-theme-name=xfce-cool
gtk-icon-theme-name=Adwaita
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-xft-antialias=1
gtk-xft-hintstyle=hintslight
gtk-xft-rgba=rgb
GTK3

    # ── Set active theme via xfconf (only available inside XFCE) ──
    if is_xfce; then
      xfce_set "xfwm4" "/general/theme" "xfce-cool"
    fi

    log_ok "Themes installed."
    log_info "  → ${cool_dir} (GTK3 + xfwm4)"
    log_info "  → ${warm_dir} (GTK3 + xfwm4)"
    log_info "  → Colors: ${color_dir}/{cool,warm}.conf"
}

install_theme_family() {
    local name="$1"
    local bg="$2"
    local surface="$3"
    local text="$4"
    local muted="$5"
    local accent="$6"
    local on_accent="$7"

    local gtk_dir="${LOCAL_THEMES}/xfce-${name}/gtk-3.0"
    local xfwm_dir="${LOCAL_THEMES}/xfce-${name}/xfwm4"

    # ── GTK theme CSS ──
    cat > "${gtk_dir}/gtk.css" <<GTKEOC
/* XFCE ${name} theme — squared borders, no shadows, accent border */
@define-color theme_bg ${bg};
@define-color theme_surface ${surface};
@define-color theme_text ${text};
@define-color theme_muted ${muted};
@define-color theme_accent ${accent};
@define-color theme_on_accent ${on_accent};

* {
    -GtkDialog-button-spacing: 0;
    -GtkDialog-content-area-border: 0;
    -GtkWidget-focus-line-width: 0;
    -GtkWidget-focus-padding: 0;
    background-clip: padding-box;
    background-origin: padding-box;
    border-radius: 0px !important;
}

window, decoration, notebook, button, entry, combobox,
scrollbar, menu, menuitem, toolbar, tooltip, popover,
dialog, .frame, .view, .cell {
    border-radius: 0px !important;
    box-shadow: none !important;
    text-shadow: none !important;
}

decoration, window {
    border: 1px solid ${accent};
    border-top: 2px solid ${accent};
}

button, entry, combobox, notebook tab {
    border: 1px solid ${accent};
    border-radius: 0px;
    padding: 4px 8px;
}

button:hover {
    background: ${surface};
    border-color: ${accent};
}

*:selected, *:selected:focus {
    background-color: ${accent};
    color: ${on_accent};
}

.titlebar {
    background: ${surface};
    color: ${text};
    border: none;
    box-shadow: none;
}

.titlebar .title {
    padding-left: 8px;
    font-weight: bold;
}

window > .titlebar > .titlebutton.close {
    background: ${accent};
    color: ${on_accent};
    border: none;
    min-width: 20px;
    min-height: 20px;
}

window > .titlebar > .titlebutton {
    background: transparent;
    color: ${text};
    border: none;
    min-width: 0px;
    min-height: 0px;
    padding: 0px;
}

menu {
    background: ${surface};
    border: 1px solid ${muted};
    padding: 4px;
}

menuitem {
    padding: 4px 8px;
}

menuitem:hover {
    background: ${accent};
    color: ${on_accent};
}

tooltip {
    background: ${surface};
    color: ${text};
    border: 1px solid ${accent};
}

scrollbar {
    background: ${bg};
    border: none;
}

scrollbar slider {
    background: ${muted};
    border: none;
    min-width: 6px;
    min-height: 6px;
}

scrollbar slider:hover {
    background: ${accent};
}

entry {
    background: ${bg};
    color: ${text};
}

combobox {
    background: ${surface};
    color: ${text};
}
GTKEOC

    # ── GTK theme index ──
    cat > "${LOCAL_THEMES}/xfce-${name}/index.theme" <<INDEOF
[Desktop Entry]
Type=X-GNOME-Metatheme
Name=xfce-${name}
Comment=${name} theme for XFCE desktop
Encoding=UTF-8

[XFCE]
Name=xfce-${name}
Comment=${name} theme for XFCE
INDEOF

    # ── xfwm4 theme ──
    cat > "${xfwm_dir}/themerc" <<WMEOF
show_app_icon=false
show_shadows=false
border_width=1
frame_border_color=${accent}
title_shadow_active=false
button_layout=O|X
title_position=left
active_text_color=${text}
inactive_text_color=${muted}
active_title_background=${surface}
inactive_title_background=${bg}
active_hilight_color=${accent}
inactive_hilight_color=${muted}
WMEOF

    # Minimal xfwm4 pixmaps (1x1 PNG placeholders)
    for pix in bottom-active.png bottom-inactive.png \
               left-active.png left-inactive.png \
               right-active.png right-inactive.png \
               top-left-active.png top-left-inactive.png \
               top-right-active.png top-right-inactive.png \
               title-1-active.png title-1-inactive.png \
               close-active.png close-inactive.png \
               maximize-active.png maximize-inactive.png \
               hide-active.png hide-inactive.png; do
        printf '\x89PNG\r\n\x1a\n\x00\x00\x00\rIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x02\x00\x00\x00\x90wS\xde\x00\x00\x00\x0cIDATx\x9cc\xf8\x0f\x00\x00\x01\x01\x00\x05\x18\xd8N\x00\x00\x00\x00IEND\xaeB`\x82' > "${xfwm_dir}/${pix}" 2>/dev/null || true
    done
}
