#!/usr/bin/env bash
#===============================================================================
# 00-utils.sh — Shared utility functions for i3 user-specific installer
#===============================================================================

[[ -n "${_I3_UTILS_LOADED:-}" ]] && return || _I3_UTILS_LOADED=1

WHITE='\033[1;37m'
NC='\033[0m'

run_module() {
    local module_id="$1"
    local module_file="${MODULES_DIR}/${module_id}.sh"

    if [[ ! -f "$module_file" ]]; then
        log_warn "Module '${module_id}' not found, skipping."
        return
    fi

    log_info "── Running module: ${module_id} ──"
    source "$module_file"

    local func_name="configure_${module_id//-/_}"
    if declare -f "$func_name" >/dev/null 2>&1; then
        $func_name
        log_ok "Module '${module_id}' completed."
    else
        log_error "Module '${module_id}' has no function '${func_name}'."
    fi
}

ensure_dir() {
    local dir="$1"
    if [[ ! -d "$dir" ]]; then
        mkdir -p "$dir"
        log_info "Created directory: ${dir}"
    fi
}

safe_copy() {
    local src="$1"
    local dst="$2"
    if [[ -f "$dst" && ! -f "${dst}.bak" ]]; then
        cp "$dst" "${dst}.bak"
        log_info "Backed up: ${dst} → ${dst}.bak"
    fi
    ensure_dir "$(dirname "$dst")"
    cp "$src" "$dst"
    log_ok "Installed: ${dst}"
}

safe_write() {
    local file="$1"
    local content="$2"
    if [[ -f "$file" && ! -f "${file}.bak" ]]; then
        cp "$file" "${file}.bak"
        log_info "Backed up: ${file} → ${file}.bak"
    fi
    ensure_dir "$(dirname "$file")"
    echo "$content" > "$file"
    log_ok "Written: ${file}"
}

install_script() {
    local src="$1"
    local name="$2"
    local target="${LOCAL_BIN}/${name}"

    chmod +x "$src"
    ensure_dir "$(dirname "$target")"

    if [[ -L "$target" ]]; then
        rm "$target"
    elif [[ -f "$target" || -d "$target" ]]; then
        mv "$target" "${target}.bak"
        log_info "Backed up: ${target} → ${target}.bak"
    fi

    ln -sf "$src" "$target"
    log_ok "Symlinked: ${target} → ${src}"
}

install_i3_config() {
    local src="$1"
    local rel_path="$2"
    local dst="${I3_CONFIG}/${rel_path}"
    safe_copy "$src" "$dst"
}

append_if_missing() {
    local file="$1"
    local line="$2"
    if ! grep -qF "$line" "$file" 2>/dev/null; then
        echo "$line" >> "$file"
        log_info "Added to ${file}: ${line}"
    fi
}

# ---- Detect if running in an i3 session ----
is_i3() {
    # Must be inside a graphical X session (false on a bare TTY)
    [[ -n "${DISPLAY:-}" ]] || return 1
    [[ "${XDG_CURRENT_DESKTOP:-}" == *[Ii]3* ]] && return 0
    [[ "${DESKTOP_SESSION:-}" == *[Ii]3* ]] && return 0
    # Fallback for startx/xinit sessions where env vars may be unset
    pgrep -u "${USER:-$(id -un)}" -x i3 &>/dev/null && return 0
    command -v i3-msg &>/dev/null && i3-msg -t get_version &>/dev/null && return 0
    return 1
}

# ---- Install system packages (TTY phase) ----
install_packages() {
    local packages=("$@")

    if ! command -v apt-get &>/dev/null; then
        log_warn "apt-get not found. Install these packages manually:"
        log_warn "  ${packages[*]}"
        return 0
    fi

    local -a sudo_cmd=()
    if [[ "${EUID}" -ne 0 ]]; then
        if command -v sudo &>/dev/null; then
            sudo_cmd=(sudo)
        else
            log_warn "sudo not found and not running as root. Install these packages manually:"
            log_warn "  ${packages[*]}"
            return 0
        fi
    fi

    log_info "Installing packages: ${packages[*]}"
    "${sudo_cmd[@]}" apt-get update || log_warn "apt-get update failed; trying install anyway..."
    if ! "${sudo_cmd[@]}" apt-get install -y "${packages[@]}"; then
        log_error "Package installation failed. Install manually:"
        log_error "  sudo apt install ${packages[*]}"
        return 1
    fi
}

# ---- Disable display managers so the system boots to a TTY ----
disable_display_manager() {
    if ! command -v systemctl &>/dev/null; then
        log_warn "systemctl not found; ensure no display manager starts at boot."
        return 0
    fi

    local -a sudo_cmd=()
    if [[ "${EUID}" -ne 0 ]]; then
        if command -v sudo &>/dev/null; then
            sudo_cmd=(sudo)
        else
            log_warn "sudo not found; cannot disable display manager automatically."
            return 0
        fi
    fi

    local dm
    for dm in lightdm gdm3 gdm sddm lxdm xdm; do
        if systemctl is-enabled "${dm}.service" &>/dev/null; then
            log_info "Disabling display manager ${dm} (TTY + startx workflow)..."
            "${sudo_cmd[@]}" systemctl disable --now "${dm}.service" \
                || log_warn "Could not disable ${dm}.service; disable it manually."
        fi
    done
}

# ---- Install ~/.xinitrc (launch DE from TTY, no display manager) ----
install_xinitrc() {
    local default_session="$1"   # xfce | i3
    local session_dir="${HOME}/.config/de-setup"
    local session_file="${session_dir}/session"

    ensure_dir "${session_dir}"
    echo "${default_session}" > "${session_file}"

    local content
    content=$(cat <<'EOF'
#!/bin/sh
# ~/.xinitrc — managed by de-setup
# Launch a desktop session from a TTY without a display manager:
#   startx
# Override the default session with DE_SESSION:
#   DE_SESSION=xfce startx
#   DE_SESSION=i3 startx

SESSION="${DE_SESSION:-$(cat "$HOME/.config/de-setup/session" 2>/dev/null || echo xfce)}"

case "$SESSION" in
    xfce|xfce4)
        if [ -z "$DBUS_SESSION_BUS_ADDRESS" ] && command -v dbus-launch >/dev/null 2>&1; then
            exec dbus-launch --exit-with-session startxfce4
        fi
        exec startxfce4
        ;;
    i3)
        if [ -z "$DBUS_SESSION_BUS_ADDRESS" ] && command -v dbus-launch >/dev/null 2>&1; then
            exec dbus-launch --exit-with-session i3
        fi
        exec i3
        ;;
    *)
        echo "Unknown session '$SESSION'. Use DE_SESSION=xfce or DE_SESSION=i3." >&2
        exit 1
        ;;
esac
EOF
)

    safe_write "${HOME}/.xinitrc" "${content}"
    chmod +x "${HOME}/.xinitrc"
    log_ok "Installed ~/.xinitrc (default session: ${default_session})"
}