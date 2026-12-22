#!/bin/sh
# install-xsession.sh - pasang entri X session untuk dwm
set -eu

DWM_BIN="${DWM_BIN:-$(command -v dwm || echo /usr/local/bin/dwm)}"
DEST="${DEST:-/usr/share/xsessions}"

# minta akses root hanya untuk operasi yang butuh
if [ "$(id -u)" -eq 0 ]; then
	SUDO=
else
	SUDO=sudo
fi

$SUDO mkdir -p "$DEST"

$SUDO tee "$DEST/dwm.desktop" >/dev/null <<EOF
[Desktop Entry]
Name=dwm
Comment=Dynamic window manager
Exec=$DWM_BIN
TryExec=$DWM_BIN
Type=Application
DesktopNames=dwm
EOF

echo "installed: $DEST/dwm.desktop -> $DWM_BIN"
