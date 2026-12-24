#!/bin/sh
# dwm autostart: all helper scripts live in ~/Projects/suckless/scripts.
cfg="${XDG_CONFIG_HOME:-$HOME/.config}/suckless"

xwallpaper --zoom "$HOME/Pictures/Wallpapers/night-clouds-scenery.jpg"

picom --config "$cfg/picom/picom.conf" &
dunst --config "$cfg/dunst/dunstrc" &

/usr/lib/mate-polkit/polkit-mate-authentication-agent-1 &

slstatus &
