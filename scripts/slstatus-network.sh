#!/bin/sh
# slstatus-network.sh - modul network slstatus (section 2 / SIGRTMIN+2).
#   (tanpa argumen) / status : ikon koneksi berwarna untuk statusbar
#   click                    : aksi klik (NM GUI / info di terminal floating)
#   --show nm|dhcpcd|generic : tampilan internal di dalam terminal
#
# NETWORK_CLICK_DRY_RUN=1 hanya mencetak keputusan mode click, tidak membuka apa pun.

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/suckless"

# Interface pembawa default route, else alamat global pertama.
detect_dev() {
    dev=$(ip -4 route show default 2>/dev/null |
        awk '{ for (i = 1; i <= NF; i++) if ($i == "dev") { print $(i + 1); exit } }')
    [ -n "$dev" ] || dev=$(ip -4 -o addr show scope global 2>/dev/null |
        awk '$2 != "lo" && $2 !~ /^(docker|veth|br-|virbr|tun|tap)/ { print $2; exit }')
    printf '%s' "$dev"
}

status() {
    RED='^c#f7768e^'
    CYAN='^c#7dcfff^'

    dev=$(detect_dev)

    if [ -z "$dev" ]; then
        printf "${RED}󰤮 "
        return 0
    fi

    addr=$(ip -4 -o addr show dev "$dev" scope global 2>/dev/null |
        awk '{ print $4; exit }' | cut -d/ -f1)
    oper=$(cat "/sys/class/net/$dev/operstate" 2>/dev/null)

    if [ -e "/sys/class/net/$dev/wireless" ]; then
        icon="󰤨 "
    else
        icon="󰈀 "
    fi

    if [ "$oper" = "down" ] || [ -z "$addr" ]; then
        printf "${RED}󰤮 "
    else
        printf "${CYAN}%s" "$icon"
    fi
}

show() {
    dev=${NETWORK_DEV:-$(detect_dev)}
    width=${NETWORK_WIDTH:-40}
    case "$width" in ''|*[!0-9]*) width=40 ;; esac

    body=$(
    case "$1" in
        nm)
            echo "=== NetworkManager ==="
            nmcli general 2>/dev/null
            echo
            nmcli device status 2>/dev/null
            echo
            nmcli connection show --active 2>/dev/null
            ;;
        dhcpcd)
            # Ringkasan satu layar, tanpa sudo: sisa lease dari valid_lft kernel.
            printf '\n'
            if [ -z "$dev" ]; then
                echo "No active interface."
            else
                oper=$(cat "/sys/class/net/$dev/operstate" 2>/dev/null)
                addr4=$(ip -o -4 addr show dev "$dev" scope global 2>/dev/null |
                    awk '{ for (i = 1; i <= NF; i++) if ($i == "inet") { print $(i + 1); exit } }')
                left=$(ip -o -4 addr show dev "$dev" scope global 2>/dev/null |
                    awk '{ for (i = 1; i <= NF; i++) if ($i == "valid_lft") { v = $(i + 1); sub(/sec$/, "", v); print v; exit } }')
                addr6=$(ip -o -6 addr show dev "$dev" scope global 2>/dev/null |
                    awk '{ for (i = 1; i <= NF; i++) if ($i == "inet6") { print $(i + 1); exit } }')
                prefix6=$addr6
                if [ -n "$addr6" ] && command -v python3 >/dev/null 2>&1; then
                    prefix6=$(python3 - "$addr6" 2>/dev/null <<'EOF'
import sys, ipaddress
try:
    i = ipaddress.IPv6Interface(sys.argv[1])
    print(f"{i.network.network_address.compressed}/{i.network.prefixlen}")
except Exception:
    print(sys.argv[1])
EOF
)
                fi
                gw=$(ip -4 route show default dev "$dev" 2>/dev/null |
                    awk '{ for (i = 1; i <= NF; i++) if ($i == "via") { print $(i + 1); exit } }')
                mac=$(cat "/sys/class/net/$dev/address" 2>/dev/null)
                spd=$(cat "/sys/class/net/$dev/speed" 2>/dev/null)

                case "$left" in
                    forever) lease='forever' ;;
                    ''|*[!0-9]*) lease='-' ;;
                    *)
                        h=$((left / 3600)); m=$(((left % 3600) / 60))
                        if [ "$h" -ge 24 ]; then
                            lease="$((h / 24))d $((h % 24))h ${m}m left"
                        else
                            lease="${h}h ${m}m left"
                        fi
                        ;;
                esac
                link=''
                case "$spd" in
                    ''|*[!0-9]*) ;;
                    *)
                        if [ "$spd" -gt 0 ]; then
                            if [ $((spd % 1000)) -eq 0 ]; then
                                link="$((spd / 1000)) Gbps"
                            else
                                link="$spd Mbps"
                            fi
                        fi
                        ;;
                esac

                printf '  \033[1m%s (%s) · DHCP\033[0m\n' "$dev" \
                    "$(printf %s "$oper" | tr '[:lower:]' '[:upper:]')"
                printf '  %-8s%s\n' IP "${addr4:--}"
                [ -n "$prefix6" ] && printf '  %-8s%s\n' IPv6 "$prefix6"
                printf '  %-8s%s\n' Gateway "${gw:--}"
                if grep -q '^nameserver' /etc/resolv.conf 2>/dev/null; then
                    awk '/^nameserver/ {
                        if (!d) { printf "  %-8s%s\n", "DNS", $2; d = 1 }
                        else printf "          %s\n", $2
                    }' /etc/resolv.conf
                fi
                printf '  %-8s%s\n' Lease "$lease"
                [ -n "$mac" ] && [ "$mac" != '00:00:00:00:00:00' ] &&
                    printf '  %-8s%s\n' MAC "$mac"
                [ -n "$link" ] && printf '  %-8s%s\n' Link "$link"
            fi
            ;;
        *)
            echo "=== ${dev:-tidak ada interface} ==="
            ip -brief addr 2>/dev/null
            echo
            ip route 2>/dev/null
            echo
            grep '^nameserver' /etc/resolv.conf 2>/dev/null
            ;;
    esac
    )

    # Center the block in the window (ANSI aware); footer aligns to block.
    pad=$(printf '%s\n' "$body" | awk -v w="$width" '
        function vislen(s) { gsub(/\033\[[0-9;]*m/, "", s); return length(s) }
        { n = vislen($0); if (n > max) max = n }
        END { p = int((w - max) / 2); if (p < 0) p = 0; print p }')
    printf '%s\n' "$body" | awk -v p="$pad" '
        { if ($0 == "") printf "\n"; else printf "%*s%s\n", p, "", $0 }'

    # English footer; q quits without Enter, falling back to a line read
    # when stdin is not a terminal.
    nl='\n'
    [ "$1" = dhcpcd ] && nl=''
    printf "${nl}%*s%s" "$pad" "" "  Press q to quit... "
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
}

click() {
    dev=$(detect_dev)
    # Jaga nama interface dari output ip tetap aman untuk dioper sebagai env.
    case "$dev" in
        *[!A-Za-z0-9_.:-]*) dev="" ;;
    esac

    nm_running=0
    if command -v nmcli >/dev/null 2>&1 &&
       [ "$(nmcli -t -f RUNNING general 2>/dev/null)" = "yes" ]; then
        nm_running=1
    fi
    [ "$nm_running" -eq 0 ] && pgrep -x NetworkManager >/dev/null 2>&1 && nm_running=1

    dhcpcd_running=0
    pgrep -x dhcpcd >/dev/null 2>&1 && dhcpcd_running=1

    if [ "$nm_running" -eq 1 ] && command -v nm-connection-editor >/dev/null 2>&1; then
        [ -n "$NETWORK_CLICK_DRY_RUN" ] &&
            { echo "DRY: nm-connection-editor (NetworkManager aktif)"; exit 0; }
        exec nm-connection-editor >/dev/null 2>&1 &
        exit 0
    fi

    if [ "$nm_running" -eq 1 ]; then
        mode=nm
    elif [ "$dhcpcd_running" -eq 1 ]; then
        mode=dhcpcd
    else
        mode=generic
    fi

    [ -n "$NETWORK_CLICK_DRY_RUN" ] &&
        { echo "DRY: terminal floating --show $mode (dev=${dev:-?})"; exit 0; }

    NETWORK_DEV=$dev
    export NETWORK_DEV

    if command -v st >/dev/null 2>&1; then
        st -c network-info -T "Network Info" -g 40x14 -e \
            sh "$0" --show "$mode" \
            >/dev/null 2>&1 &
    elif command -v kitty >/dev/null 2>&1; then
        kitty --config "$CONFIG_DIR/kitty/kitty.conf" \
            --class network-info --title "Network Info" \
            --geometry=40x14 \
            sh "$0" --show "$mode" \
            >/dev/null 2>&1 &
    elif command -v notify-send >/dev/null 2>&1; then
        notify-send "Network Info" "dev: ${dev:-?} (mode: $mode)" >/dev/null 2>&1 &
    fi
}

case "${1:-status}" in
    status)
        status
        ;;
    click)
        click
        ;;
    --show)
        show "$2"
        ;;
    *)
        echo "usage: $0 [status|click|--show nm|dhcpcd|generic]" >&2
        exit 1
        ;;
esac
