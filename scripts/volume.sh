#!/usr/bin/env bash

# Original source: https://gitlab.com/Nmoleo/i3-volume-brightness-indicator
# Simplified: volume only

# See README.md for usage instructions
volume_step=5
max_volume=100
notification_timeout=1000

# Specify Icon Theme here:
volume_theme_icon="audio-volume-high"

# Uses regex to get volume from pactl
function get_volume {
    pactl get-sink-volume @DEFAULT_SINK@ | grep -Po '[0-9]{1,3}(?=%)' | head -1
}

# Uses regex to get mute status from pactl
function get_mute {
    pactl get-sink-mute @DEFAULT_SINK@ | grep -Po '(?<=Mute: )(yes|no)'
}

# Returns a mute icon, a volume-low icon, or a volume-high icon, depending on the volume
function get_volume_icon {
    volume=$(get_volume)
    mute=$(get_mute)
    if [ "$volume" -eq 0 ] || [ "$mute" == "yes" ] ; then
        volume_icon=" "
    elif [ "$volume" -lt 50 ] ; then
        volume_icon=" "
    else
        volume_icon=" "
    fi
}

# Displays a volume notification using notify-send
# - stack tag: notifikasi menimpa yang lama, tidak menumpuk
# - int:value: progress bar dunst (progress_bar_height di dunstrc)
function show_volume_notif {
    mute=$(get_mute)
    volume=$(get_volume)
    get_volume_icon
    if [ "$mute" == "yes" ] || [ "$volume" -eq 0 ]; then
        label="<b>Muted</b>"
    else
        label="<b>${volume}%</b>"
    fi
    notify-send -a volume -u low -t $notification_timeout \
        -h int:value:$volume \
        -h string:x-dunst-stack-tag:volume \
        "$volume_icon" "$label"
}

# Main function - Takes user input, "volume_up", "volume_down", or "volume_mute"
case $1 in
    up)
    # Unmutes and increases volume, then displays the notification
    pactl set-sink-mute @DEFAULT_SINK@ 0
    volume=$(get_volume)
    if [ $(( "$volume" + "$volume_step" )) -gt $max_volume ]; then
        pactl set-sink-volume @DEFAULT_SINK@ $max_volume%
    else
        pactl set-sink-volume @DEFAULT_SINK@ +$volume_step%
    fi
    show_volume_notif
    ;;

    down)
    # Lowers volume and displays the notification
    pactl set-sink-volume @DEFAULT_SINK@ -$volume_step%
    show_volume_notif
    ;;

    mute)
    # Toggles mute and displays the notification
    pactl set-sink-mute @DEFAULT_SINK@ toggle
    show_volume_notif
    ;;
esac