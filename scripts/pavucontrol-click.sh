#!/bin/sh
# pavucontrol-click.sh - aksi klik modul volume (section 1) di statusbar slstatus.
# Membuka pavucontrol-qt (fallback ke pavucontrol bila pavucontrol-qt tidak ada).
#
# PAVUCONTROL_CLICK_DRY_RUN=1 hanya mencetak program yang dipilih.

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
