#!/bin/sh
# slstatus-clock.sh - modul clock slstatus (section 8 / SIGRTMIN+8).
#   click : buka jam di terminal st floating kanan atas; teks jam di-center
#           dalam window 26x5 (2 baris kosong + 9 spasi sebelum jam).
#
# CLOCK_CLICK_DRY_RUN=1 hanya mencetak perintah, tidak membuka apa pun.

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/suckless"

click() {
    watch_cmd='printf "\n\n         %s\n" "$(date +%T)"'

    if ! command -v watch >/dev/null 2>&1; then
        [ -n "$CLOCK_CLICK_DRY_RUN" ] && echo "program watch belum terpasang"
        command -v notify-send >/dev/null 2>&1 &&
            notify-send "watch belum terpasang" >/dev/null 2>&1 &
        exit 0
    fi

    if [ -n "$CLOCK_CLICK_DRY_RUN" ]; then
        echo "DRY: st -c clock-info -T Clock -g 26x5 -e watch -t -n 1 '$watch_cmd'"
        exit 0
    fi

    if command -v st >/dev/null 2>&1; then
        st -c clock-info -T Clock -g 26x5 -e \
            watch -t -n 1 "$watch_cmd" \
            >/dev/null 2>&1 &
    elif command -v kitty >/dev/null 2>&1; then
        kitty --config "$CONFIG_DIR/kitty/kitty.conf" \
            --class clock-info --title Clock --geometry=26x5 \
            watch -t -n 1 "$watch_cmd" \
            >/dev/null 2>&1 &
    elif command -v notify-send >/dev/null 2>&1; then
        notify-send "Clock" "st/kitty tidak ditemukan" >/dev/null 2>&1 &
    fi
}

case "${1:-click}" in
    click)
        click
        ;;
    *)
        echo "usage: $0 [click]" >&2
        exit 1
        ;;
esac
