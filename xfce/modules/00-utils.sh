#!/usr/bin/env bash
#===============================================================================
# 00-utils.sh — Shared utility functions for XFCE user-specific installer
#===============================================================================

[[ -n "${_XFCE_UTILS_LOADED:-}" ]] && return || _XFCE_UTILS_LOADED=1

# ---- Colors ----
WHITE='\033[1;37m'
NC='\033[0m'

# ---- Run a module by ID ----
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

# ---- Ensure a directory exists ----
ensure_dir() {
    local dir="$1"
    if [[ ! -d "$dir" ]]; then
        mkdir -p "$dir"
        log_info "Created directory: ${dir}"
    fi
}

# ---- Copy file with backup ----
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

# ---- Write a file with backup ----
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

# ---- Symlink script to ~/.local/bin ----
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

# ---- Install a config file under XFCE_CONFIG ----
install_xfce_config() {
    local src="$1"
    local rel_path="$2"  # relative to XFCE_CONFIG
    local dst="${XFCE_CONFIG}/${rel_path}"
    safe_copy "$src" "$dst"
}

# ---- Symlink a config to its standard location (so app finds it) ----
symlink_config_to_standard() {
    local src="$1"       # file under XFCE_CONFIG
    local std_path="$2"  # standard config path (e.g., ~/.config/rofi/config.rasi)

    ensure_dir "$(dirname "$std_path")"
    if [[ -f "$std_path" && ! -L "$std_path" && ! -f "${std_path}.bak" ]]; then
        mv "$std_path" "${std_path}.bak"
        log_info "Backed up: ${std_path} → ${std_path}.bak"
    fi
    if [[ -L "$std_path" ]]; then
        rm "$std_path"
    fi
    ln -sf "$src" "$std_path"
    log_ok "Symlinked: ${std_path} → ${src}"
}

# ---- Detect if running in XFCE ----
is_xfce() {
    [[ "${XDG_CURRENT_DESKTOP,,}" == *"xfce"* ]]
}

# ---- XFCE xfconf helpers ----
xfce_property() {
    local channel="$1"
    local property="$2"
    local default="${3:-}"
    xfconf-query -c "$channel" -p "$property" 2>/dev/null || echo "$default"
}

xfce_set() {
    local channel="$1"
    local property="$2"
    local value="$3"
    xfconf-query -c "$channel" -p "$property" -n -t string -s "$value" 2>/dev/null \
        || xfconf-query -c "$channel" -p "$property" -s "$value"
}

xfce_set_int() {
    local channel="$1"
    local property="$2"
    local value="$3"
    xfconf-query -c "$channel" -p "$property" -n -t int -s "$value" 2>/dev/null \
        || xfconf-query -c "$channel" -p "$property" -s "$value"
}

xfce_set_bool() {
    local channel="$1"
    local property="$2"
    local value="$3"
    xfconf-query -c "$channel" -p "$property" -n -t bool -s "$value" 2>/dev/null \
        || xfconf-query -c "$channel" -p "$property" -s "$value"
}

# ---- Apply settings from a desktop config file ----
# Config format (pipe-delimited):
#   channel | property | type | value
# Lines starting with # or empty lines are ignored.
# Use \({LOCAL_BIN}\) as a placeholder — expanded at runtime.
# Types: string, int, uint, bool, int[], string[]
xfce_apply_config() {
    local config_file="$1"
    local line_num=0

    if [[ ! -f "$config_file" ]]; then
        log_warn "Config file not found: ${config_file}"
        return
    fi

    while IFS='|' read -r channel property type value; do
        line_num=$((line_num + 1))

        # Trim whitespace from channel, property, type (single words)
        channel="${channel// /}"
        property="${property// /}"
        type="${type// /}"
        # Trim leading/trailing whitespace from value but preserve internal spaces
        value="${value## }"
        value="${value%% }"

        # Skip comments and empty lines
        [[ -z "$channel" || "$channel" == \#* ]] && continue
        [[ -z "$property" || -z "$type" ]] && continue

        # Expand placeholders
        value="${value//\${LOCAL_BIN}/${LOCAL_BIN}}"

        case "$type" in
            int)     xfce_set_int   "$channel" "$property" "$value" ;;
            uint)    xfce_set_int   "$channel" "$property" "$value" ;;
            bool)    xfce_set_bool  "$channel" "$property" "$value" ;;
            string)  xfce_set       "$channel" "$property" "$value" ;;
            int[])
                local -a args=(-c "$channel" -p "$property" -n -a)
                for v in $value; do
                    args+=(-t int -s "$v")
                done
                xfconf-query "${args[@]}" 2>/dev/null \
                    || {
                        # Property exists — remove and recreate
                        xfconf-query -c "$channel" -p "$property" -r -R 2>/dev/null || true
                        xfconf-query "${args[@]}"
                    }
                ;;
            string[])
                local -a args=(-c "$channel" -p "$property" -n -a)
                for v in $value; do
                    args+=(-t string -s "$v")
                done
                xfconf-query "${args[@]}" 2>/dev/null \
                    || {
                        xfconf-query -c "$channel" -p "$property" -r -R 2>/dev/null || true
                        xfconf-query "${args[@]}"
                    }
                ;;
            *)     log_warn "Unknown type '${type}' at line ${line_num}: ${channel} | ${property} | ${type} | ${value}" ;;
        esac
    done < "$config_file"
}

# ---- Generate base16 palette from accent color ----
generate_base16() {
    local accent="$1"
    local muted="$2"
    local bg="$3"
    local text="$4"
    # Simplified — returns a string of 16 base16 colors
    cat <<BASE16
base00="${bg}"
base01="#1a1f2e"
base02="${muted}"
base03="#585b70"
base04="#6c7086"
base05="${text}"
base06="#cdd6f4"
base07="#ffffff"
base08="#f38ba8"
base09="${accent}"
base0A="#f9e2af"
base0B="#a6e3a1"
base0C="#89b4fa"
base0D="#89b4fa"
base0E="#cba6f7"
base0F="#f38ba8"
BASE16
}