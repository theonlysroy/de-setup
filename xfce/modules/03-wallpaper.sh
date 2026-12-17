#!/usr/bin/env bash
#===============================================================================
# 03-wallpaper.sh — Wallpaper management
#   Images in ~/.config/xfce/wallpapers/
#   Scripts symlinked to ~/.local/bin/
#===============================================================================

configure_03_wallpaper() {
    log_info "Setting up wallpapers..."

    ensure_dir "${XFCE_WALLPAPERS}"
    ensure_dir "${LOCAL_BACKGROUNDS}"

    # Copy wallpapers from repo if present
    if [[ -d "${SCRIPT_DIR}/wallpapers" ]]; then
        cp -r "${SCRIPT_DIR}/wallpapers/"* "${XFCE_WALLPAPERS}/" 2>/dev/null || true
        log_ok "Wallpapers copied to ${XFCE_WALLPAPERS}"
    else
        log_info "No wallpapers/ directory found. Place images in:"
        log_info "  ${XFCE_WALLPAPERS}"
    fi

    # Symlink to standard backgrounds location
    ln -sfn "${XFCE_WALLPAPERS}" "${LOCAL_BACKGROUNDS}/xfce-wallpapers" 2>/dev/null || true

    log_ok "Wallpaper directory ready."
    log_info "  → ${XFCE_WALLPAPERS}"
}