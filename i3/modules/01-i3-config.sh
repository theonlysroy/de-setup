#!/usr/bin/env bash
#===============================================================================
# 01-i3-config.sh — i3 window manager configuration
#   Config at ~/.config/i3/config (standard location)
#   Keybinds, gaps, workspace management, window rules
#===============================================================================

configure_01_i3_config() {
    log_info "Generating i3 config..."

    ensure_dir "${I3_CONFIG}"

    local cfg="${I3_CONFIG}/config"

    # Backup existing config
    if [[ -f "$cfg" && ! -f "${cfg}.bak" ]]; then
        cp "$cfg" "${cfg}.bak"
        log_info "Backed up: ${cfg} → ${cfg}.bak"
    fi

    cat > "$cfg" <<'I3CONFIG'
#===============================================================================
# i3 config — ~/.config/i3/config
# Keybinds, gaps, workspace management, window rules
# Companion apps: polybar, rofi, dunst, diodon, alacritty
#===============================================================================

# ── Mod key ──
set $mod Mod4

# ── Font ──
font pango:JetBrainsMono Nerd Font 10

# ── Gaps ──
set $gaps_inner 4
set $gaps_outer 6
gaps inner $gaps_inner
gaps outer $gaps_outer
smart_gaps on
smart_borders on

# ── Workspaces ──
set $ws1 "1"
set $ws2 "2"
set $ws3 "3"
set $ws4 "4"
set $ws5 "5"
set $ws6 "6"

workspace 1 output primary
workspace 2 output primary
workspace 3 output primary
workspace 4 output primary
workspace 5 output primary
workspace 6 output primary

# ── Window rules ──
# Floating windows
for_window [class="(?i)blueman-manager"] floating enable
for_window [class="(?i)pavucontrol"] floating enable
for_window [class="(?i)file-roller"] floating enable
for_window [class="(?i)galculator"] floating enable
for_window [class="(?i)Xfce4-power-manager-settings"] floating enable
for_window [class="(?i)Lxappearance"] floating enable
for_window [title="(?i)save as"] floating enable
for_window [title="(?i)open file"] floating enable

# No title bars for specific apps
for_window [class="(?i)Alacritty"] border pixel 1
for_window [class="(?i)Brave-browser"] border pixel 1
for_window [class="(?i)thunar"] border pixel 1

# Assign apps to workspaces
assign [class="(?i)Brave-browser"] → 1
assign [class="(?i)Librewolf"] → 1
assign [class="(?i)Alacritty"] → 2
assign [class="(?i)thunar"] → 3
assign [class="(?i)Zed"] → 4
assign [class="(?i)Slack"] → 5

# ── Layout defaults ──
workspace_layout tabbed
default_border pixel 1
default_floating_border pixel 1
hide_edge_borders both

# ── Colors ──
#                       border  bg      text    indicator child_border
client.focused          #38bdf8 #1a1f2e #e6e6e6 #38bdf8   #38bdf8
client.focused_inactive #6b7280 #0f1419 #6b7280 #6b7280   #6b7280
client.unfocused        #6b7280 #0f1419 #6b7280 #6b7280   #6b7280
client.urgent           #fb923c #2e1a1a #e6e6e6 #fb923c   #fb923c
client.placeholder      #0f1419 #0f1419 #e6e6e6 #0f1419   #0f1419
client.background       #0f1419

# ── Keybinds: Navigation ──
# Switch workspaces
bindsym $mod+1 workspace 1
bindsym $mod+2 workspace 2
bindsym $mod+3 workspace 3
bindsym $mod+4 workspace 4
bindsym $mod+5 workspace 5
bindsym $mod+6 workspace 6

# Move window to workspace
bindsym $mod+Shift+1 move container to workspace 1
bindsym $mod+Shift+2 move container to workspace 2
bindsym $mod+Shift+3 move container to workspace 3
bindsym $mod+Shift+4 move container to workspace 4
bindsym $mod+Shift+5 move container to workspace 5
bindsym $mod+Shift+6 move container to workspace 6

# Move window between monitors
bindsym $mod+Shift+period move workspace to output right
bindsym $mod+Shift+comma move workspace to output left

# ── Keybinds: Window management ──
# Focus
bindsym $mod+Left focus left
bindsym $mod+Down focus down
bindsym $mod+Up focus up
bindsym $mod+Right focus right

# Move windows
bindsym $mod+Shift+Left move left
bindsym $mod+Shift+Down move down
bindsym $mod+Shift+Up move up
bindsym $mod+Shift+Right move right

# Split
bindsym $mod+ctrl+vertical split v
bindsym $mod+ctrl+horizontal split h

# Fullscreen
bindsym $mod+f fullscreen toggle

# Floating toggle
bindsym $mod+Shift+space floating toggle

# Focus mode
bindsym $mod+space focus mode_toggle

# Kill window
bindsym $mod+Shift+q kill

# Reload / restart
bindsym $mod+Shift+c reload
bindsym $mod+Shift+r restart
bindsym $mod+Shift+e exec "i3-nagbar -t warning -m 'Exit i3?' -b 'Yes' 'i3-msg exit'"

# ── Keybinds: Launchers ──
# Terminal
bindsym $mod+Return exec alacritty

# Browser
bindsym $mod+Shift+b exec brave
bindsym $mod+b exec librewolf

# File manager
bindsym $mod+e exec thunar

# Rofi launcher (combi mode)
bindsym $mod+d exec rofi -show combi -config ~/.config/i3/rofi/config.rasi
bindsym $mod+space exec rofi -show combi -config ~/.config/i3/rofi/config.rasi

# Rofi window switcher
bindsym $mod+Tab exec rofi -show window -config ~/.config/i3/rofi/config.rasi

# Rofi keybind help
bindsym $mod+Shift+slash exec rofi -show keys -modi keys:~/.config/i3/scripts/keybind-help.sh

# ── Keybinds: Utilities ──
# Screenshot
bindsym $mod+Shift+s exec ~/.local/bin/i3-screenshot

# Clipboard
bindsym $mod+v exec diodon --show-at-cursor

# Theme toggle
bindsym $mod+F5 exec ~/.local/bin/i3-toggle-theme

# Wallpaper picker
bindsym $mod+F6 exec ~/.local/bin/i3-set-wallpaper

# Lock screen
bindsym $mod+l exec i3lock -c 0f1419

# ── Keybinds: Media keys ──
# Volume
bindsym XF86AudioRaiseVolume exec pactl set-sink-volume @DEFAULT_SINK@ +5%
bindsym XF86AudioLowerVolume exec pactl set-sink-volume @DEFAULT_SINK@ -5%
bindsym XF86AudioMute exec pactl set-sink-mute @DEFAULT_SINK@ toggle
bindsym XF86AudioMicMute exec pactl set-source-mute @DEFAULT_SOURCE@ toggle

# Brightness
bindsym XF86MonBrightnessUp exec brightnessctl s +5%
bindsym XF86MonBrightnessDown exec brightnessctl s 5%-

# ── Autostart ──
# Exec at startup (use exec_always for restarts)
exec_always --no-startup-id ~/.config/i3/scripts/i3-autostart.sh

# ── Polybar ──
exec_always --no-startup-id polybar -c ~/.config/i3/polybar/config.ini main

# ── Wallpaper ──
exec_always --no-startup-id ~/.local/bin/i3-set-wallpaper --init

# ── Monitor setup ──
exec_always --no-startup-id ~/.local/bin/i3-xrandr-setup

# ── Notifications ──
exec_always --no-startup-id dunst -config ~/.config/i3/dunst/dunstrc

# ── Clipboard ──
exec_always --no-startup-id diodon --background

# ── Compositor (for transparency/shadows) ──
exec_always --no-startup-id picom --config ~/.config/i3/picom.conf

# ── Screenshots directory ──
exec_always --no-startup-id mkdir -p ~/Pictures/Screenshots
I3CONFIG

    log_ok "i3 config generated: ${cfg}"

    # ── Create picom config ──
    local picom_cfg="${I3_CONFIG}/picom.conf"
    if [[ ! -f "$picom_cfg" ]]; then
        cat > "$picom_cfg" <<PICOM
# ~/.config/i3/picom.conf
backend = "glx";
vsync = true;
shadow = false;
fading = true;
fade-in-step = 0.03;
fade-out-step = 0.03;
fade-delta = 4;
inactive-opacity = 1.0;
active-opacity = 1.0;
frame-opacity = 1.0;
inactive-opacity-override = false;
blur-method = "none";
corner-radius = 0;
rounded-corners = 0;
PICOM
        log_ok "Picocom config created: ${picom_cfg}"
    fi

    log_info "  → 6 workspaces (Super+1..6)"
    log_info "  → Gaps: inner 4, outer 6"
    log_info "  → Window rules, keybinds, autostart configured"
}