#!/usr/bin/env bash
#===============================================================================
# xfce/install.sh — XFCE user-specific desktop installer
#   Run from a TTY as your normal user (do not use sudo):
#     bash ./xfce/install.sh   (phase 1: packages + ~/.xinitrc)
#     startx
#     bash ./xfce/install.sh   (phase 2 inside XFCE: xfconf settings)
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
        log_error "Do not run this installer with sudo/root."
        log_error "It writes configs to your user home and calls sudo only for packages."
        log_error "Run as your normal user: bash ${SCRIPT_DIR}/install.sh"
        exit 1
    fi

    log_info "Installing to:"
    log_info "  Config:  ${XFCE_CONFIG}"
    log_info "  Themes:  ${LOCAL_THEMES}"
    log_info "  Scripts: ${LOCAL_BIN} (symlinked)"
    echo ""

    local in_xfce=0
    if is_xfce; then
        in_xfce=1
        log_info "XFCE session detected — applying xfconf desktop settings."
    else
        log_info "No XFCE session detected — running TTY bootstrap first."
    fi
    echo ""

    # Phase 1 (TTY): packages + ~/.xinitrc only when not inside XFCE
    if [[ "${in_xfce}" -eq 0 ]]; then
        run_module "00-bootstrap"
    fi

    # File-based configs always run; xfconf parts only apply inside XFCE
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
    if [[ "${in_xfce}" -eq 1 ]]; then
        log_ok "XFCE setup complete!"
        log_info "  Restart the panel if needed: xfce4-panel -r"
    else
        log_ok "Phase 1 (TTY bootstrap) complete!"
        log_info "Packages and ~/.xinitrc are installed. No display manager is used."
        echo ""
        log_info "Next steps:"
        log_info "  1. From this TTY (after rebooting, log in at the TTY first), run:"
        log_info "       startx"
        log_info "     ~/.xinitrc will launch XFCE with startxfce4."
        log_info "  2. Inside XFCE, open a terminal and re-run this installer:"
        log_info "       bash ${SCRIPT_DIR}/install.sh"
        log_info "     It will auto-detect the XFCE session and apply xfconf settings."
    fi
}

main "$@"
