#!/usr/bin/env bash
#===============================================================================
# 00-bootstrap.sh — TTY / first-time setup
#   Installs required packages and configures ~/.xinitrc so the user can
#   start XFCE from a TTY via `startx` (no display manager).
#
#   xfconf settings are applied later by re-running install.sh inside XFCE.
#===============================================================================

configure_00_bootstrap() {
    log_info "Bootstrapping XFCE from TTY (packages + ~/.xinitrc)..."

    install_packages \
        xorg xinit dbus-x11 \
        xfce4 xfce4-goodies xfce4-terminal \
        x11-xserver-utils libnotify-bin \
        alacritty fish rofi dunst diodon blueman \
        pavucontrol pulseaudio pulseaudio-utils \
        network-manager-gnome thunar \
        maim xclip xdotool brightnessctl feh

    disable_display_manager
    install_xinitrc "xfce"

    log_ok "TTY bootstrap complete."
    log_info "  → ~/.xinitrc launches XFCE with startxfce4"
}
