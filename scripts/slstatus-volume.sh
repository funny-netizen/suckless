#!/bin/sh
# slstatus-volume.sh - modul volume slstatus (section 1 / SIGRTMIN+1).
#   (tanpa argumen) / status : teks volume berwarna untuk statusbar (pactl)
#   click                    : buka pavucontrol-qt (fallback pavucontrol)
#
# PAVUCONTROL_CLICK_DRY_RUN=1 hanya mencetak program yang dipilih untuk mode click.

status() {
    vol=$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -Po '[0-9]{1,3}(?=%)' | head -1)
    mute=$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null | grep -Po '(?<=Mute: )(yes|no)')

    if [ -z "$vol" ]; then
        exit 0
    fi

    if [ "$mute" = "yes" ] || [ "$vol" -eq 0 ]; then
        printf ' '
    elif [ "$vol" -lt 35 ]; then
        printf ' %s%%' "$vol"
    elif [ "$vol" -lt 75 ]; then
        printf ' %s%%' "$vol"
    else
        printf ' %s%%' "$vol"
    fi
}

click() {
    if command -v pavucontrol-qt >/dev/null 2>&1; then
        app=pavucontrol-qt
    elif command -v pavucontrol >/dev/null 2>&1; then
        app=pavucontrol
    else
        [ -n "$PAVUCONTROL_CLICK_DRY_RUN" ] && echo "program pavucontrol-qt belum terpasang"
        command -v notify-send >/dev/null 2>&1 &&
            notify-send "pavucontrol-qt belum terpasang" >/dev/null 2>&1 &
        exit 0
    fi

    if [ -n "$PAVUCONTROL_CLICK_DRY_RUN" ]; then
        echo "DRY: $app"
        exit 0
    fi

    "$app" >/dev/null 2>&1 &
}

case "${1:-status}" in
    status)
        status
        ;;
    click)
        click
        ;;
    *)
        echo "usage: $0 [status|click]" >&2
        exit 1
        ;;
esac
