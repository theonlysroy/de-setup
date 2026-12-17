#!/usr/bin/env bash
#===============================================================================
# xfce/install.sh — XFCE user-specific desktop installer
#     bash ./xfce/install.sh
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

# ── User home paths (targets for installation) ──
export XFCE_CONFIG="${HOME}/.config/xfce"
export XFCE_SCRIPTS="${XFCE_CONFIG}/scripts"
export XFCE_WALLPAPERS="${XFCE_CONFIG}/wallpapers"
export XFCE_THEMES_SRC="${XFCE_CONFIG}/themes"       # color definitions
export LOCAL_BIN="${HOME}/.local/bin"
export LOCAL_THEMES="${HOME}/.local/share/themes"
export LOCAL_BACKGROUNDS="${HOME}/.local/share/backgrounds"
export XFCE4_CONFIG="${HOME}/.config/xfce4"           # standard XFCE config

# ── Source utilities ──
source "${MODULES_DIR}/00-utils.sh"

# ── Main ──
main() {
    while IFS= read -r line; do echo -e "${CYAN}${line}${NC}"; done < "${SCRIPT_DIR}/banner.txt"
    echo ""

    if [[ "${EUID}" -eq 0 ]]; then
        log_warn "Running as root. XFCE configs will go to root's home."
        log_warn "Run as your normal user instead."
    fi

    log_info "Installing to:"
    log_info "  Config:  ${XFCE_CONFIG}"
    log_info "  Themes:  ${LOCAL_THEMES}"
    log_info "  Scripts: ${LOCAL_BIN} (symlinked)"
    echo ""

    # Run all modules
    run_module "01-desktop"
    run_module "02-themes"
    run_module "03-wallpaper"
    run_module "04-rofi"
    run_module "05-dunst"
    run_module "06-alacritty"
    run_module "07-clipboard"
    run_module "08-monitor"
    run_module "09-screenshot"
    run_module "10-apps"
    run_module "11-scripts"

    echo ""
    log_ok "XFCE setup complete!"
    log_info "  Log out and back in, or run: xfce4-panel -r"
}

main "$@"
