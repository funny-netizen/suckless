#!/bin/sh
# dwm autostart: all helper scripts live under ${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts.
cfg="${XDG_CONFIG_HOME:-$HOME/.config}/suckless"
autostart_dir="${XDG_CONFIG_HOME:-$HOME/.config}/autostart"

wallpaper="$HOME/Pictures/Wallpapers/night-clouds-scenery.jpg"
if [ -f "$wallpaper" ]; then
	xwallpaper --zoom "$wallpaper"
else
	for fallback in /usr/share/backgrounds/*.jpg /usr/share/backgrounds/*.jpeg /usr/share/backgrounds/*.png; do
		if [ -f "$fallback" ]; then
			xwallpaper --zoom "$fallback"
			break
		fi
	done
fi

# Run ~/.config/autostart/*.desktop (9router.desktop, lxrandr-autostart.desktop).
# -s limits the search to this dir so /etc/xdg/autostart entries (picom.desktop)
# are not started a second time.
if command -v dex >/dev/null 2>&1; then
	dex -a -s "$autostart_dir"
fi

picom --config "$cfg/picom/picom.conf" &
dunst --config "$cfg/dunst/dunstrc" &

/usr/lib/mate-polkit/polkit-mate-authentication-agent-1 &

slstatus &
