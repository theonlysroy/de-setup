#!/usr/bin/env bash
#===============================================================================
# 11-scripts.sh — Symlink all scripts to ~/.local/bin/
#   Ensures all xfce-setup scripts are accessible from $PATH
#===============================================================================

configure_11_scripts() {
    log_info "Symlinking scripts to ${LOCAL_BIN}..."

    ensure_dir "${LOCAL_BIN}"

    # Scripts that exist in the scripts/ directory
    local script_map=(
        "set-wallpaper.sh:xfce-set-wallpaper"
        "toggle-theme.sh:xfce-toggle-theme"
        "keybind-help.sh:xfce-keybind-help"
        "xrandr-setup.sh:xfce-xrandr-setup"
        "screenshot.sh:xfce-screenshot"
    )

    for entry in "${script_map[@]}"; do
        local src_name="${entry%%:*}"
        local link_name="${entry##*:}"
        local src_path="${SCRIPTS_DIR}/${src_name}"

        if [[ -f "$src_path" ]]; then
            install_script "$src_path" "$link_name"
        else
            log_warn "Script not found: ${src_path}"
        fi
    done

    # Also symlink any scripts from XFCE_SCRIPTS
    if [[ -d "${XFCE_SCRIPTS}" ]]; then
        for script in "${XFCE_SCRIPTS}"/*.sh; do
            [[ -f "$script" ]] || continue
            local name
            name=$(basename "$script" .sh)
            # Only symlink if not already linked
            if [[ ! -f "${LOCAL_BIN}/${name}" && ! -L "${LOCAL_BIN}/${name}" ]]; then
                install_script "$script" "$name"
            fi
        done
    fi

    # Ensure ~/.local/bin is in PATH
    local profile_file="${HOME}/.profile"
    local path_line='export PATH="${PATH}:${HOME}/.local/bin"'
    if ! grep -qF 'HOME/.local/bin' "$profile_file" 2>/dev/null; then
        echo "" >> "$profile_file"
        echo "# Added by de-setup xfce" >> "$profile_file"
        echo "$path_line" >> "$profile_file"
        log_info "Added ~/.local/bin to PATH in ${profile_file}"
    fi

    log_ok "Scripts linked. ${#script_map[@]} scripts available in PATH."
    log_info "  → Run 'xfce-set-wallpaper', 'xfce-toggle-theme', etc."
}