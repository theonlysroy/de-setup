#!/usr/bin/env bash
#===============================================================================
# 02-polybar.sh — Polybar panel configuration
#   Matches the XFCE panel layout:
#     Left:   workspace switcher (6 workspaces)
#     Center: date & time (dual timezone: Asia/Calcutta & Europe/London)
#     Right:  tray icons (bluetooth, audio, battery)
#   Config at ~/.config/i3/polybar/config.ini
#===============================================================================

configure_02_polybar() {
    log_info "Configuring Polybar..."

    local polybar_dir="${I3_CONFIG}/polybar"
    ensure_dir "${polybar_dir}"

    local cfg="${polybar_dir}/config.ini"

    cat > "$cfg" <<'POLYBAR'
;===============================================================================
; Polybar config — ~/.config/i3/polybar/config.ini
; Layout: [workspaces] | [date] | [tray]
;===============================================================================

[colors]
background = #0f1419
background-alt = #1a1f2e
foreground = #e6e6e6
foreground-alt = #6b7280
primary = #38bdf8
secondary = #fb923c
alert = #f38ba8

[bar/main]
; Monitor
monitor = ${env:MONITOR:}
monitor-fallback = eDP-1

; Size and position
width = 100%
height = 28
offset-x = 0
offset-y = 0
radius = 0
fixed-center = true

; Background and foreground
background = ${colors.background}
foreground = ${colors.foreground}

; Line
line-size = 2
line-color = ${colors.primary}

; Border
border-size = 0
border-color = #00000000

; Padding
padding-left = 2
padding-right = 2
module-margin-left = 1
module-margin-right = 1

; Fonts
font-0 = JetBrainsMono Nerd Font:style=Medium:size=10;2
font-1 = JetBrainsMono Nerd Font:size=10;2
font-2 = Iosevka Nerd Font:size=9;2

; Modules (left to right)
modules-left = i3
modules-center = date
modules-right = pulseaudio bluetooth battery

; Tray
tray-position = right
tray-padding = 2
tray-background = ${colors.background}
tray-offset-x = 0
tray-offset-y = 0
tray-maxsize = 20

; Separator
separator = " "
separator-font = 2

; Click actions
enable-click = true
enable-scroll = true

; Cursor
cursor-click = pointer
cursor-scroll = ns-resize

; ======== MODULES ========

[module/i3]
type = internal/i3
; Show only the current workspace on each monitor
show-urgent = true
show-marked = true
; Strip workspace numbers to show just the number
index-sort = true
wrapping-scroll = true
; Colors for workspace states
;                           background  foreground  underline
format = <label-state> <label-mode>
label-focused = %index%
label-focused-background = ${colors.primary}
label-focused-foreground = ${colors.background}
label-focused-underline = ${colors.primary}
label-focused-padding = 2

label-unfocused = %index%
label-unfocused-background = ${colors.background-alt}
label-unfocused-foreground = ${colors.foreground-alt}
label-unfocused-padding = 2

label-urgent = %index%
label-urgent-background = ${colors.alert}
label-urgent-foreground = ${colors.background}
label-urgent-padding = 2

label-visible = %index%
label-visible-background = ${colors.background-alt}
label-visible-foreground = ${colors.foreground}
label-visible-padding = 2

label-separator = " "
label-separator-padding = 0

[module/date]
type = internal/date
; Dual timezone: local (Asia/Calcutta) and secondary (Europe/London)
interval = 1
date = %H:%M %d-%b-%y
date-alt = %A %d %B %Y
label = %date%
label-background = ${colors.background}
label-foreground = ${colors.foreground}
label-padding = 2
format = <label>
format-background = ${colors.background}
format-foreground = ${colors.foreground}
format-padding = 2

; Timezone can be set via env var
; TZ=Asia/Kolkata polybar ...
; For dual timezone, a custom script is used
format-custom = <label>
exec-custom = ~/.config/i3/scripts/i3-clock.sh
click-left = ~/.config/i3/scripts/i3-clock.sh --toggle

[module/pulseaudio]
type = internal/pulseaudio
; Volume control
use-ui-max = false
interval = 5

format-volume = <ramp-volume> <label-volume>
format-volume-background = ${colors.background}
format-volume-foreground = ${colors.foreground}
format-volume-padding = 2

format-muted = <label-muted>
format-muted-background = ${colors.background}
format-muted-foreground = ${colors.alert}
format-muted-padding = 2

label-volume = %percentage%
label-muted = MUTED

ramp-volume-0 = 
ramp-volume-1 = 
ramp-volume-2 = 

click-right = pavucontrol

[module/bluetooth]
type = custom/script
; Shows bluetooth status
exec = ~/.config/i3/scripts/i3-bluetooth.sh
interval = 10
click-left = blueman-manager
format-padding = 2
format-background = ${colors.background}
format-foreground = ${colors.primary}

[module/battery]
type = internal/battery
; Battery status
battery = BAT0
adapter = ADP1
full-at = 98

format-charging = <animation-charging> <label-charging>
format-charging-background = ${colors.background}
format-charging-foreground = ${colors.foreground}
format-charging-padding = 2

format-discharging = <ramp-capacity> <label-discharging>
format-discharging-background = ${colors.background}
format-discharging-foreground = ${colors.foreground}
format-discharging-padding = 2

format-full = <label-full>
format-full-background = ${colors.background}
format-full-foreground = ${colors.primary}
format-full-padding = 2

label-charging = %percentage%%
label-discharging = %percentage%%
label-full = FULL

ramp-capacity-0 = 
ramp-capacity-1 = 
ramp-capacity-2 = 
ramp-capacity-3 = 
ramp-capacity-4 = 

animation-charging-0 = 
animation-charging-1 = 
animation-charging-2 = 
animation-charging-3 = 
animation-charging-4 = 
animation-charging-framerate = 1
POLYBAR

    log_ok "Polybar config generated: ${cfg}"
    log_info "  → Layout: [workspaces] | [clock] | [pulseaudio bluetooth battery tray]"
}