#!/usr/bin/env bash
#===============================================================================
# i3/install.sh — i3 user-specific desktop installer
#   Installs everything to ~/.config/i3/ and ~/.local/
#   No system-wide changes (fonts handled separately by fonts/install.sh)
#
#   Run as your normal user (no sudo):
#     bash ./i3/install.sh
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
MODULES_DIR="${SCRIPT_DIR}/modules"
THEMES_DIR="${SCRIPT_DIR}/themes"
CONFIGS_DIR="${SCRIPT_DIR}/configs"
SCRIPTS_DIR="${SCRIPT_DIR}/scripts"

# ── User home paths ──
export I3_CONFIG="${HOME}/.config/i3"
export I3_SCRIPTS="${I3_CONFIG}/scripts"
export I3_WALLPAPERS="${I3_CONFIG}/wallpapers"
export I3_THEMES="${I3_CONFIG}/themes"
export LOCAL_BIN="${HOME}/.local/bin"
export LOCAL_BACKGROUNDS="${HOME}/.local/share/backgrounds"

# ── Source utilities ──
source "${MODULES_DIR}/00-utils.sh"

# ── Main ──
main() {
    while IFS= read -r line; do echo -e "${CYAN}${line}${NC}"; done < "${SCRIPT_DIR}/banner.txt"
    echo ""

    if [[ "${EUID}" -eq 0 ]]; then
        log_warn "Running as root. i3 configs will go to root's home."
        log_warn "Run as your normal user instead."
    fi

    log_info "Installing to:"
    log_info "  Config:  ${I3_CONFIG}"
    log_info "  Scripts: ${LOCAL_BIN} (symlinked)"
    echo ""

    # Run all modules
    run_module "01-i3-config"
    run_module "02-polybar"
    run_module "03-rofi"
    run_module "04-dunst"
    run_module "05-alacritty"
    run_module "06-wallpaper"
    run_module "07-autostart"
    run_module "08-screenshot"
    run_module "09-monitor"
    run_module "10-clipboard"
    run_module "11-apps"
    run_module "12-scripts"

    echo ""
    log_ok "i3 setup complete!"
    log_info "  Log out, select i3 in LightDM, and log back in."
}

main "$@"