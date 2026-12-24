# install.sh - build & install suckless projects (dwm, st, dmenu, slstatus, tabbed)
#              that changed since the installed binary; install the dwm
#              X session entry.
# A project with no source newer than its installed binary is left alone.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PREFIX="${PREFIX:-/usr/local}"
DWM_BIN="${DWM_BIN:-$(command -v dwm || echo /usr/local/bin/dwm)}"
DEST="${DEST:-/usr/share/xsessions}"

# minta akses root hanya untuk operasi yang butuh
if [ "$(id -u)" -eq 0 ]; then
	SUDO=
else
	SUDO=sudo
fi

# changed <project>: true if the installed binary is missing or any
# source of the project (or a shared theme header) is newer than it.
changed() {
	ch_proj=$1
	ch_installed="$PREFIX/bin/$ch_proj"

	# always rebuild if installed binary missing
	[ -e "$ch_installed" ] || return 0

	# check source files (excluding patches/ and .git) are newer than installed binary
	if [ -n "$(find "$ROOT/$ch_proj" -path "$ROOT/$ch_proj/patches*" -prune \
		-o -path "$ROOT/$ch_proj/.git" -prune \
		-o -type f \( -name '*.c' -o -name '*.h' -o -name 'Makefile' \
		-o -name 'config.mk' -o -name 'config.def.h' \
		-o -name 'dmenu_path' -o -name 'dmenu_run' \) \
		-newer "$ch_installed" -print -quit)" ]; then
		return 0
	fi

	# for dwm, st, dmenu, tabbed, also check themes
	case "$ch_proj" in
	dwm | st | dmenu | tabbed)
		[ -z "$(find "$ROOT/themes" -maxdepth 1 -type f -name '*.h' \
			-newer "$ch_installed" -print -quit)" ] || return 0
		;;
	esac

	return 1
}

for proj in dwm st dmenu slstatus tabbed; do
	if changed "$proj"; then
		echo "== $proj: changed, building & installing =="
		$SUDO make -C "$ROOT/$proj" install PREFIX="$PREFIX"
	else
		echo "== $proj: unchanged, skipped =="
	fi
done

# X session entry for dwm (skip if already pointing at $DWM_BIN)
if [ -f "$DEST/dwm.desktop" ] \
	&& grep -qx "Exec=$DWM_BIN" "$DEST/dwm.desktop" \
	&& grep -qx "TryExec=$DWM_BIN" "$DEST/dwm.desktop"; then
	echo "== dwm.desktop: unchanged, skipped =="
else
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
fi
