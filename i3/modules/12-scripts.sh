#!/usr/bin/env bash
#===============================================================================
# 12-scripts.sh — Symlink all i3 scripts to ~/.local/bin/
#===============================================================================

configure_12_scripts() {
    log_info "Symlinking i3 scripts to ${LOCAL_BIN}..."

    ensure_dir "${LOCAL_BIN}"

    local script_map=(
        "i3-set-wallpaper.sh:i3-set-wallpaper"
        "i3-toggle-theme.sh:i3-toggle-theme"
        "i3-screenshot.sh:i3-screenshot"
        "i3-xrandr-setup.sh:i3-xrandr-setup"
        "i3-autostart.sh:i3-autostart"
    )

    for entry in "${script_map[@]}"; do
        local src_name="${entry%%:*}"
        local link_name="${entry##*:}"
        local src_path="${I3_SCRIPTS}/${src_name}"

        if [[ -f "$src_path" ]]; then
            install_script "$src_path" "$link_name"
        else
            log_warn "Script not found: ${src_path}"
        fi
    done

    # ── Create keybind help script ──
    local help_script="${I3_SCRIPTS}/keybind-help.sh"
    if [[ ! -f "$help_script" ]]; then
        cat > "$help_script" <<'HELP'
#!/usr/bin/env bash
# keybind-help.sh — Show i3 keybinds in rofi

cat <<EOF
Super+Return       Terminal (Alacritty)
Super+Shift+b     Browser (Brave)
Super+b           LibreWolf
Super+e           File Manager (Thunar)
Super+d           Rofi Launcher
Super+Space       Rofi Launcher (alt)
Super+Tab         Rofi Window Switcher
Super+1..6        Switch Workspace
Super+Shift+1..6  Move Window to Workspace
Super+Shift+period  Move to Next Monitor
Super+Shift+comma   Move to Previous Monitor
Super+f           Toggle Fullscreen
Super+Shift+Space Toggle Floating
Super+v           Clipboard History
Super+Shift+s     Screenshot
Super+F5          Toggle Theme
Super+F6          Wallpaper Picker
Super+l           Lock Screen
Super+Shift+slash Keybind Help
Super+Shift+q     Kill Window
Super+Shift+c     Reload i3 Config
Super+Shift+r     Restart i3
Super+Shift+e     Exit i3
Super+Left/Down/Up/Right  Focus Window
Super+Shift+Left/Down/Up/Right  Move Window
Print             Full Screenshot
XF86Audio*        Volume Controls
XF86MonBrightness* Brightness Controls
HELP
        chmod +x "$help_script"
    fi

    install_script "$help_script" "i3-keybind-help"

    # ── Clock script for polybar dual timezone ──
    local clock_script="${I3_SCRIPTS}/i3-clock.sh"
    if [[ ! -f "$clock_script" ]]; then
        cat > "$clock_script" <<'CLOCK'
#!/usr/bin/env bash
# i3-clock.sh — Dual timezone clock for polybar

TZ1="Asia/Kolkata"
TZ2="Europe/London"

TIME1=$(TZ="$TZ1" date "+%H:%M")
TIME2=$(TZ="$TZ2" date "+%H:%M")

echo "IST ${TIME1}  LON ${TIME2}"
CLOCK
        chmod +x "$clock_script"
    fi

    # ── Bluetooth script for polybar ──
    local bt_script="${I3_SCRIPTS}/i3-bluetooth.sh"
    if [[ ! -f "$bt_script" ]]; then
        cat > "$bt_script" <<'BT'
#!/usr/bin/env bash
# i3-bluetooth.sh — Show bluetooth status for polybar

if command -v bluetoothctl &>/dev/null; then
    DEVICES=$(bluetoothctl devices Connected 2>/dev/null | wc -l)
    if [[ "$DEVICES" -gt 0 ]]; then
        echo ""
    else
        echo ""
    fi
else
    echo ""
fi
BT
        chmod +x "$bt_script"
    fi

    # Ensure ~/.local/bin is in PATH
    local profile_file="${HOME}/.profile"
    local path_line='export PATH="${PATH}:${HOME}/.local/bin"'
    if ! grep -qF 'HOME/.local/bin' "$profile_file" 2>/dev/null; then
        echo "" >> "$profile_file"
        echo "# Added by de-setup i3" >> "$profile_file"
        echo "$path_line" >> "$profile_file"
        log_info "Added ~/.local/bin to PATH in ${profile_file}"
    fi

    log_ok "Scripts linked. All i3 commands available in PATH."
}