#!/bin/sh
# tabbed-st.sh - terminal st bertab lewat tabbed (XEmbed, st -w).
# -c: tabbed ikut tertutup saat tab terakhir ditutup.
# -n st: WM_CLASS tabbed menjadi "st", jadi rule dwm untuk st berlaku.
exec tabbed -c -n st st -w
