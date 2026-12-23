#!/bin/sh
# network-status.sh - status jaringan untuk slstatus: ikon saja.
# Diadaptasi dari ~/.config/mango/scripts/network-status.sh (Waybar):
# device diambil dari default route, ikon mengikuti jenis koneksi.
# Warna memakai kode ^c#RRGGBB^ yang diparse dwm (cyan = terhubung,
# merah = terputus).
# Klik ikon: section 2 (\002 di slstatus/config.h) -> SIGRTMIN+2 ke
# slstatus, yang menjalankan scripts/network-click.sh.

RED='^c#f7768e^'
CYAN='^c#7dcfff^'

# Interface pembawa default route, else alamat global pertama.
dev=$(ip -4 route show default 2>/dev/null |
    awk '{ for (i = 1; i <= NF; i++) if ($i == "dev") { print $(i + 1); exit } }')
[ -n "$dev" ] || dev=$(ip -4 -o addr show scope global 2>/dev/null |
    awk '$2 != "lo" && $2 !~ /^(docker|veth|br-|virbr|tun|tap)/ { print $2; exit }')

if [ -z "$dev" ]; then
    printf "${RED}󰤮 "
    exit 0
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
