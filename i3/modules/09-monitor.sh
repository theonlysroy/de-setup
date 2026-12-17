#!/usr/bin/env bash
#===============================================================================
# 09-monitor.sh — Display/monitor configuration for i3
#   xrandr script in ~/.config/i3/scripts/
#   Symlinked to ~/.local/bin/
#===============================================================================

configure_09_monitor() {
    log_info "Creating display setup script for i3..."

    ensure_dir "${I3_SCRIPTS}"

    local script="${I3_SCRIPTS}/i3-xrandr-setup.sh"

    cat > "$script" <<'XRANDR'
#!/usr/bin/env bash
# i3-xrandr-setup.sh — Apply monitor layout for i3
# HDMI-1-0 (left, primary) | eDP-1 (right)

set -euo pipefail

EXTERNAL="HDMI-1-0"
LAPTOP="eDP-1"

if xrandr | grep -q "^${EXTERNAL} connected"; then
    xrandr --output "$EXTERNAL" --mode 1920x1080 --rate 60 --left-of "$LAPTOP"
    xrandr --output "$LAPTOP" --mode 1920x1080 --rate 60 --right-of "$EXTERNAL"
    xrandr --output "$EXTERNAL" --primary
else
    xrandr --output "$LAPTOP" --mode 1920x1080 --rate 60 --primary
    xrandr --output "$EXTERNAL" --off
fi
XRANDR
    chmod +x "$script"

    log_ok "Display script created: ${script}"
}