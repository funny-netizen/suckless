#!/bin/sh
vol=$(pactl get-sink-volume @DEFAULT_SINK@ | grep -Po '[0-9]{1,3}(?=%)' | head -1)
mute=$(pactl get-sink-mute @DEFAULT_SINK@ | grep -Po '(?<=Mute: )(yes|no)')

if [ "$mute" = "yes" ] || [ "$vol" -eq 0 ]; then
    printf ' '
elif [ "$vol" -lt 35 ]; then
    printf ' %s%%' "$vol"
elif [ "$vol" -lt 75 ]; then
    printf ' %s%%' "$vol"
else
    printf ' %s%%' "$vol"
fi