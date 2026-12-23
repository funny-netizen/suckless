#!/bin/sh
# monitor-click.sh - aksi klik modul CPU/MEM (htop) dan GPU/VRAM (nvtop)
# di statusbar slstatus (section 3-6, lihat slstatus/config.h + slstatus.c).
# Selalu dibuka di terminal st floating (class htop/nvtop, rule floating
# di dwm); kitty hanya fallback bila st tidak ada.
#
# Config terpisah dari global: htop memakai htop/htoprc lewat $HTOPRC,
# nvtop memakai nvtop/interface.ini lewat -c. Keduanya relatif ke
# ${XDG_CONFIG_HOME:-$HOME/.config}/suckless, jadi perubahan setup dari
# dalam modul ini tidak menyentuh ~/.config/htop atau ~/.config/nvtop.
#
# MONITOR_CLICK_DRY_RUN=1 hanya mencetak perintah, tidak membuka apa pun.

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/suckless"
HTOPRC_MODULE="$CONFIG_DIR/htop/htoprc"
NVTOP_CONF_MODULE="$CONFIG_DIR/nvtop/interface.ini"

app=$1
case "$app" in
    htop|nvtop) ;;
    *)
        echo "usage: $0 htop|nvtop" >&2
        exit 1
        ;;
esac

if ! command -v "$app" >/dev/null 2>&1; then
    [ -n "$MONITOR_CLICK_DRY_RUN" ] && echo "program $app belum terpasang"
    command -v notify-send >/dev/null 2>&1 &&
        notify-send "$app belum terpasang" >/dev/null 2>&1 &
    exit 0
fi

if [ -n "$MONITOR_CLICK_DRY_RUN" ]; then
    if [ "$app" = htop ]; then
        echo "DRY: HTOPRC=$HTOPRC_MODULE st -c htop -T htop -e htop"
    else
        echo "DRY: st -c nvtop -T nvtop -e nvtop -c $NVTOP_CONF_MODULE"
    fi
    exit 0
fi

if command -v st >/dev/null 2>&1; then
    if [ "$app" = htop ]; then
        if [ -f "$HTOPRC_MODULE" ]; then
            HTOPRC="$HTOPRC_MODULE" st -c htop -T htop -e htop >/dev/null 2>&1 &
        else
            st -c htop -T htop -e htop >/dev/null 2>&1 &
        fi
    else
        if [ -f "$NVTOP_CONF_MODULE" ]; then
            st -c nvtop -T nvtop -e nvtop -c "$NVTOP_CONF_MODULE" >/dev/null 2>&1 &
        else
            st -c nvtop -T nvtop -e nvtop >/dev/null 2>&1 &
        fi
    fi
elif command -v kitty >/dev/null 2>&1; then
    if [ "$app" = htop ]; then
        HTOPRC="$HTOPRC_MODULE" kitty --class htop --title htop htop >/dev/null 2>&1 &
    else
        kitty --class nvtop --title nvtop nvtop -c "$NVTOP_CONF_MODULE" >/dev/null 2>&1 &
    fi
elif command -v notify-send >/dev/null 2>&1; then
    notify-send "$app" "st/kitty tidak ditemukan" >/dev/null 2>&1 &
fi
