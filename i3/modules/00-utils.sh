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