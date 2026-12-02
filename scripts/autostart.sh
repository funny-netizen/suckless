#!/bin/sh
# ~/.fehbg &
xwallpaper --zoom ~/Pictures/Wallpapers/illustration-artwork-digital-art-fan-art-drawing-hd-wallpaper-e714d11719b85dc3a27337a8690980b7.jpg &
xrandr --output DP-4 --mode 2560x1440 --rate 60 &
picom --config ~/Projects/suckless/picom/picom.conf &
dunst --config ~/Projects/suckless/dunst/dunstrc &

/usr/lib/mate-polkit/polkit-mate-authentication-agent-1 &

slstatus &
nm-applet &
