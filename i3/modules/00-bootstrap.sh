#!/usr/bin/env bash
#===============================================================================
# 00-bootstrap.sh — TTY / first-time setup
#   Installs required packages and configures ~/.xinitrc so the user can
#   start i3 from a TTY via `startx` (no display manager).
#===============================================================================

configure_00_bootstrap() {
    log_info "Bootstrapping i3 from TTY (packages + ~/.xinitrc)..."

    install_packages \
        xorg xinit dbus-x11 \
        i3-wm i3lock polybar picom \
        x11-xserver-utils libnotify-bin \
        alacritty fish rofi dunst diodon blueman \
        pavucontrol pulseaudio pulseaudio-utils \
        network-manager-gnome thunar xfce4-power-manager \
        maim xclip xdotool brightnessctl feh

    disable_display_manager
    install_xinitrc "i3"

    log_ok "TTY bootstrap complete."
    log_info "  → ~/.xinitrc launches i3"
}
