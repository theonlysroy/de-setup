#!/usr/bin/env bash
#===============================================================================
# fonts/install.sh — System-wide font installer
#
#   Run with: sudo ./fonts/install.sh
#===============================================================================
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

log_info()  { echo -e "${CYAN}[INFO]${NC}  $*"; }
log_ok()    { echo -e "${GREEN}[OK]${NC}    $*"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC}  $*"; }
log_error() { echo -e "${RED}[ERROR]${NC} $*"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$(id -u)" -ne 0 ]; then
    log_error "Must be run as root (sudo)."
    exit 1
fi

# ── Check download/extract tools ──
for tool in curl unzip; do
    if ! command -v "$tool" &>/dev/null; then
        log_error "Required tool not found: ${tool}"
        log_error "Install it first: sudo apt install curl unzip"
        exit 1
    fi
done

# ── Install a Nerd Font archive ──
install_font() {
    local name="$1"
    local zip_url="$2"
    local dir="/usr/share/fonts/nerd-fonts/${name}"

    if [[ -d "$dir" ]] && find "$dir" -type f \( -iname '*.ttf' -o -iname '*.otf' \) -print -quit | grep -q .; then
        log_info "${name} Nerd Font already installed, skipping."
        return
    fi
    if [[ -d "$dir" ]]; then
        log_warn "Incomplete ${name} font directory found; replacing it."
        rm -rf "$dir"
    fi

    log_info "Downloading ${name} Nerd Font..."
    log_info "  URL: ${zip_url}"

    local tmp_dir
    tmp_dir="$(mktemp -d "/tmp/nerd-font-${name,,}.XXXXXX")"

    local tmp_zip="${tmp_dir}/${name}.zip"
    local staging="${tmp_dir}/extract"
    mkdir -p "$staging"

    if ! curl --fail --location --show-error --progress-bar \
        --connect-timeout 20 \
        --retry 3 --retry-delay 2 \
        --speed-time 30 --speed-limit 1024 \
        "$zip_url" -o "$tmp_zip"; then
        rm -rf "$tmp_dir"
        log_error "Failed to download ${name} Nerd Font from:"
        log_error "  ${zip_url}"
        log_error "Check your network connection and re-run: sudo ./fonts/install.sh"
        return 1
    fi

    log_info "Extracting ${name} Nerd Font..."
    if ! unzip -qo "$tmp_zip" -d "$staging"; then
        rm -rf "$tmp_dir"
        log_error "Failed to extract ${name} Nerd Font archive (corrupt download?)."
        return 1
    fi

    if ! find "$staging" -type f \( -iname '*.ttf' -o -iname '*.otf' \) -print -quit | grep -q .; then
        rm -rf "$tmp_dir"
        log_error "No font files found in ${name} archive."
        return 1
    fi

    mkdir -p "$(dirname "$dir")"
    if ! mv "$staging" "$dir"; then
        rm -rf "$tmp_dir"
        log_error "Failed to install ${name} Nerd Font to ${dir}"
        return 1
    fi
    rm -rf "$tmp_dir"

    log_ok "${name} Nerd Font installed to ${dir}"
}

# ── Install JetBrainsMono Nerd Font ──
install_font "JetBrainsMono" \
    "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.zip"

# ── Install Iosevka Nerd Font ──
install_font "Iosevka" \
    "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/Iosevka.zip"

# ── Refresh font cache ──
log_info "Refreshing font cache..."
fc-cache -f "/usr/share/fonts/nerd-fonts" 2>/dev/null || true
log_ok "Font cache updated."

# ── Install fontconfig ──
cp "${SCRIPT_DIR}/configs/fonts/local.conf" "/etc/fonts/local.conf"
cp "${SCRIPT_DIR}/configs/fonts/69-emoji.conf" "/etc/fonts/conf.d/69-emoji.conf"
log_ok "Fontconfig installed (Bengali, Hindi, Emoji fallback)."

echo ""
log_ok "Font setup complete."
log_info "  → JetBrainsMono Nerd Font (system/desktop UI)"
log_info "  → Iosevka Nerd Font (terminal)"
log_info "  → Bengali, Hindi, Emoji fallback configured"
