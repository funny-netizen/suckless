#!/bin/sh
# slstatus-calendar.sh - modul calendar slstatus (section 7 / SIGRTMIN+7).
#   (tanpa argumen) / click : buka `cal` di terminal st floating
#   --show                  : mode tampil internal di dalam terminal
#
# CAL_CLICK_DRY_RUN=1 hanya mencetak perintah, tidak membuka apa pun.

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/suckless"

show() {
    width=${CAL_WIDTH:-26}
    case "$width" in ''|*[!0-9]*) width=26 ;; esac
    printf '\n'
    cal --color=always | awk -v w="$width" '
        function vislen(s) { gsub(/\033\[[0-9;]*m/, "", s); return length(s) }
        { line[NR] = $0; n = vislen($0); if (n > max) max = n }
        END {
            pad = int((w - max) / 2)
            if (pad < 0) pad = 0
            for (i = 1; i <= NR; i++) printf "%*s%s\n", pad, "", line[i]
        }'
    footer='Press q to quit... '
    fpad=$(( (width - ${#footer}) / 2 ))
    [ "$fpad" -lt 0 ] && fpad=0
    printf '\n%*s%s' "$fpad" "" "$footer"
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
}

click() {
    if ! command -v cal >/dev/null 2>&1; then
        [ -n "$CAL_CLICK_DRY_RUN" ] && echo "program cal belum terpasang"
        command -v notify-send >/dev/null 2>&1 &&
            notify-send "cal belum terpasang" >/dev/null 2>&1 &
        exit 0
    fi

    if [ -n "$CAL_CLICK_DRY_RUN" ]; then
        echo "DRY: st -c calendar -T Calendar -g 26x12 -e sh $0 --show"
        exit 0
    fi

    if command -v st >/dev/null 2>&1; then
        st -c calendar -T Calendar -g 26x12 -e \
            sh "$0" --show \
            >/dev/null 2>&1 &
    elif command -v kitty >/dev/null 2>&1; then
        kitty --config "$CONFIG_DIR/kitty/kitty.conf" \
            --class calendar --title Calendar --geometry=26x12 \
            sh "$0" --show \
            >/dev/null 2>&1 &
    elif command -v notify-send >/dev/null 2>&1; then
        notify-send "Calendar" "st/kitty tidak ditemukan" >/dev/null 2>&1 &
    fi
}

case "${1:-click}" in
    click)
        click
        ;;
    --show)
        show
        ;;
    *)
        echo "usage: $0 [click|--show]" >&2
        exit 1
        ;;
esac
