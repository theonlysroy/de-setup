#!/usr/bin/env bash
#===============================================================================
# i3/install.sh — i3 user-specific desktop installer
#   Installs everything to ~/.config/i3/ and ~/.local/
#   TTY first run installs packages + ~/.xinitrc; fonts handled separately by fonts/install.sh
#
#   Run from a TTY as your normal user (do not use sudo):
#     bash ./i3/install.sh
#     startx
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
        log_error "Do not run this installer with sudo/root."
        log_error "It writes configs to your user home and calls sudo only for packages."
        log_error "Run as your normal user: bash ${SCRIPT_DIR}/install.sh"
        exit 1
    fi

    log_info "Installing to:"
    log_info "  Config:  ${I3_CONFIG}"
    log_info "  Scripts: ${LOCAL_BIN} (symlinked)"
    echo ""

    local in_i3=0
    if is_i3; then
        in_i3=1
        log_info "i3 session detected — applying configuration."
    else
        log_info "No i3 session detected — running TTY bootstrap first."
    fi
    echo ""

    # Phase 1 (TTY): packages + ~/.xinitrc only when not inside i3
    if [[ "${in_i3}" -eq 0 ]]; then
        run_module "00-bootstrap"
    fi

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
    if [[ "${in_i3}" -eq 1 ]]; then
        log_ok "i3 setup complete!"
        if command -v i3-msg &>/dev/null; then
            i3-msg reload 2>/dev/null || true
            i3-msg restart 2>/dev/null || true
            log_info "  Reloaded i3."
        else
            log_info "  Restart i3 to apply: Super+Shift+r"
        fi
    else
        log_ok "i3 setup complete (TTY installation)!"
        log_info "Packages, ~/.xinitrc, and all i3 configs are installed."
        log_info "No display manager is used."
        echo ""
        log_info "Next steps:"
        log_info "  1. From this TTY (after rebooting, log in at the TTY first), run:"
        log_info "       startx"
        log_info "     ~/.xinitrc will launch i3."
        log_info "  2. Optional: if you re-run this installer inside i3 it will reload i3:"
        log_info "       bash ${SCRIPT_DIR}/install.sh"
        log_info "  To start the other desktop instead: DE_SESSION=xfce startx"
    fi
}

main "$@"