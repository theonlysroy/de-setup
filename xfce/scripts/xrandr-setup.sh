#!/usr/bin/env bash
#===============================================================================
# xrandr-setup.sh — Display monitor configuration via xrandr
#   - HDMI-1-0 external on the left of laptop eDP-1
#   - External marked primary when connected
#   - Standalone laptop when HDMI not connected
#===============================================================================

# Detect connected monitors
INTERNAL="eDP-1"
EXTERNAL="HDMI-1-0"

if xrandr | grep -q "^${EXTERNAL} connected"; then
    # External monitor connected: place on left, primary = external
    xrandr --output "${EXTERNAL}" --mode 1920x1080 --rate 60 --pos 0x0 --primary \
           --output "${INTERNAL}" --mode 1920x1080 --rate 60 --pos 1920x0
else
    # No external monitor: internal is primary
    xrandr --output "${INTERNAL}" --mode 1920x1080 --rate 60 --primary \
           --output "${EXTERNAL}" --off
fi