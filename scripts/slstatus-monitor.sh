#!/bin/sh
# slstatus-monitor.sh - modul monitor slstatus (sections 3-6).
#   (tanpa argumen) / status / all : teks GPU+VRAM berwarna (satu query nvidia-smi)
#   gpu | vram                     : teks polos (kompatibilitas)
#   click htop | nvtop             : aksi klik section 3-6 (terminal floating)
#
# Section 3-4 (CPU/MEM) teksnya native slstatus; script ini hanya menangani click htop.
# MONITOR_CLICK_DRY_RUN=1 hanya mencetak perintah mode click, tidak membuka apa pun.

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/suckless"
HTOPRC_MODULE="$CONFIG_DIR/htop/htoprc"
NVTOP_CONF_MODULE="$CONFIG_DIR/nvtop/interface.ini"

status() {
    data=$(nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null \
          | head -1)
    [ -n "$data" ] || exit 0
    util=${data%%,*}
    rest=${data#*,}
    used=${rest%%,*}
    total=${rest#*,}
    util=${util# }; used=${used# }; total=${total# }
    case "$used:$total" in
      *[!0-9:]*) exit 0 ;;
    esac
    [ "$total" -gt 0 ] || exit 0
    vram=$((used * 100 / total))
    printf '^c#9db891^\005GPU %s%%\005 ^c#8fb8b6^\006VRAM %s%%\006 ^c#565f89^│ ' "$util" "$vram"
}

click() {
    app=$1
    case "$app" in
        htop|nvtop) ;;
        *)
            echo "usage: $0 click htop|nvtop" >&2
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
}

case "${1:-status}" in
    status|all)
        status
        ;;
    gpu)
        val=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -1)
        [ -n "$val" ] && printf 'GPU %s%%' "$val"
        ;;
    vram)
        val=$(nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null \
              | head -1 | awk -F', *' '{printf "%d", $1 * 100 / $2}')
        [ -n "$val" ] && printf 'VRAM %s%%' "$val"
        ;;
    click)
        click "$2"
        ;;
    *)
        echo "usage: $0 [status|gpu|vram|click htop|nvtop]" >&2
        exit 1
        ;;
esac
