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

# ── Install JetBrainsMono Nerd Font ──
install_font() {
    local name="$1"
    local dir="/usr/share/fonts/nerd-fonts/${name}"
    local zip_url="https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/${name}.zip"

    if [[ -d "$dir" ]]; then
        log_info "${name} Nerd Font already installed, skipping."
        return
    fi

    log_info "Downloading ${name} Nerd Font..."
    mkdir -p "$dir"
    local tmp_zip="/tmp/${name,,}.zip"
    curl -fsSL "$zip_url" -o "$tmp_zip"
    unzip -qo "$tmp_zip" -d "$dir"
    rm -f "$tmp_zip"
    log_ok "${name} Nerd Font installed."
}

install_font "JetBrainsMono"
install_font "Iosevka"

# ── Refresh font cache ──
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
