#!/bin/sh
# calendar-click.sh - aksi klik modul tanggal (📅) di statusbar slstatus
# (section 7 / SIGRTMIN+7, lihat slstatus/config.h + slstatus.c).
# Membuka `cal` di terminal st floating (class calendar, rule floating
# di dwm; kitty hanya fallback bila st tidak ada).
#
# CAL_CLICK_DRY_RUN=1 hanya mencetak perintah, tidak membuka apa pun.

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/suckless"

# Mode tampil di dalam terminal: "$0 --show"
if [ "$1" = "--show" ]; then
    cal
    printf '\nPress q to quit... '
    if [ -t 0 ]; then
        saved=$(stty -g)
        stty -echo -icanon min 1 2>/dev/null
        while :; do
            c=$(dd bs=1 count=1 2>/dev/null)
            case "$c" in q|Q) break ;; esac
        done
        stty "$saved" 2>/dev/null
    else
        read _ || true
    fi
    printf '\n'
    exit 0
fi

if ! command -v cal >/dev/null 2>&1; then
    [ -n "$CAL_CLICK_DRY_RUN" ] && echo "program cal belum terpasang"
    command -v notify-send >/dev/null 2>&1 &&
        notify-send "cal belum terpasang" >/dev/null 2>&1 &
    exit 0
fi

if [ -n "$CAL_CLICK_DRY_RUN" ]; then
    echo "DRY: st -c calendar -T Calendar -g 26x12 -e sh $CONFIG_DIR/scripts/calendar-click.sh --show"
    exit 0
fi

if command -v st >/dev/null 2>&1; then
    st -c calendar -T Calendar -g 26x12 -e \
        sh "$CONFIG_DIR/scripts/calendar-click.sh" --show \
        >/dev/null 2>&1 &
elif command -v kitty >/dev/null 2>&1; then
    kitty --config "$CONFIG_DIR/kitty/kitty.conf" \
        --class calendar --title Calendar --geometry=26x12 \
        sh "$CONFIG_DIR/scripts/calendar-click.sh" --show \
        >/dev/null 2>&1 &
elif command -v notify-send >/dev/null 2>&1; then
    notify-send "Calendar" "st/kitty tidak ditemukan" >/dev/null 2>&1 &
fi
