#!/bin/sh
cfg="${XDG_CONFIG_HOME:-$HOME/.config}/suckless"

# ~/.fehbg &
xwallpaper --zoom "$HOME/Pictures/Wallpapers/night-clouds-scenery.jpg"

#xrandr --output DP-4 --mode 2560x1440 --rate 60 &
picom --config "$cfg/picom/picom.conf" &
dunst --config "$cfg/dunst/dunstrc" &

/usr/lib/mate-polkit/polkit-mate-authentication-agent-1 &

slstatus &
#nm-applet &
