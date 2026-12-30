#!/bin/sh
# install.sh - set up the suckless desktop in four stages:
#   1. dependencies - install packages required to build and run the desktop
#   2. symlink      - link ${XDG_CONFIG_HOME:-$HOME/.config}/suckless to this repo
#   3. make         - compile/install dwm, st, dmenu, slstatus and tabbed, but
#                     only when `make -q` reports that a project is out of date
#   4. session      - install suckless.desktop, ~/.Xresources and ~/.xinitrc
#
# Assumes a minimal Arch Linux base is already installed (base, base-devel,
# linux-*, linux-*-headers, linux-firmware, btrfs-progs, amd-ucode, git,
# grub/efibootmgr, network-manager or dhcpcd, and the GPU/audio driver stacks
# are handled separately). Edit BUILD_PKGS, RUNTIME_PKGS and FONT_PKGS below
# to adjust the dependency set.
set -eu

PROJECTS="dwm st dmenu slstatus tabbed"
PREFIX=${PREFIX:-/usr/local}
DEST=${DEST:-/usr/share/xsessions}
NO_DEPS=0
DEPS_ONLY=0
DRY_RUN=0
LIST_ONLY=0

die() {
	echo "install.sh: error: $*" >&2
	exit 1
}

warn() {
	echo "install.sh: warning: $*" >&2
}

info() {
	echo "== $* =="
}

usage() {
	cat <<EOF
Usage: ./install.sh [options]

Flow:
  1. dependencies - install build/runtime/font packages via pacman --needed
  2. symlink      - link \${XDG_CONFIG_HOME:-\$HOME/.config}/suckless to this repo
  3. compile      - make -q per project; build and install only if changed
  4. session      - install suckless.desktop in $DEST
                    and ensure ~/.Xresources / ~/.xinitrc

Options:
  --deps-only       install dependencies only, then exit
  --no-deps         skip stage 1 (dependencies)
  --dry-run         print missing dependency packages without installing; exit
  --list            print the full dependency list and exit
  --prefix=DIR      install prefix for make install (default: /usr/local)
  --dest=DIR        X session directory (default: /usr/share/xsessions)
  -h, --help        show this help
EOF
}

while [ "$#" -gt 0 ]; do
	case "$1" in
	--deps-only)
		DEPS_ONLY=1
		;;
	--no-deps)
		NO_DEPS=1
		;;
	--dry-run)
		DRY_RUN=1
		;;
	--list)
		LIST_ONLY=1
		;;
	--prefix)
		[ "$#" -ge 2 ] || die "--prefix requires a directory"
		PREFIX=$2
		shift
		;;
	--prefix=*)
		PREFIX=${1#--prefix=}
		;;
	--dest)
		[ "$#" -ge 2 ] || die "--dest requires a directory"
		DEST=$2
		shift
		;;
	--dest=*)
		DEST=${1#--dest=}
		;;
	-h | --help)
		usage
		exit 0
		;;
	*)
		die "unknown option: $1 (try --help)"
		;;
	esac
	shift
done

case "$PREFIX" in
/*) ;;
*) die "--prefix must be an absolute path: $PREFIX" ;;
esac
PREFIX=${PREFIX%/}
[ -n "$PREFIX" ] || PREFIX=/
case "$DEST" in
/*) ;;
*) die "--dest must be an absolute path: $DEST" ;;
esac
DEST=${DEST%/}
[ -n "$DEST" ] || DEST=/
[ "$NO_DEPS" -eq 0 ] || [ "$DEPS_ONLY" -eq 0 ] || die "--no-deps and --deps-only are mutually exclusive"

# ---------------------------------------------------------------------------
# Dependency lists (stage 1)
# ---------------------------------------------------------------------------
# Build libraries/headers required by the Makefiles and config.mk files of the
# five suckless projects (compiler, make, pkg-config wrapper etc. come from
# base-devel, which is assumed to be installed already).
BUILD_PKGS="
libx11
libxft
libxinerama
libxrender
freetype2
fontconfig
harfbuzz
imlib2
zlib
ncurses
pkgconf
"
# Package roles:
#   libx11      - X11 client library (dwm, st, dmenu, slstatus, tabbed)
#   libxft      - Xft font rendering (dwm, st, dmenu, tabbed)
#   libxinerama - multi-monitor support (dwm, dmenu)
#   libxrender  - X Render extension (dwm, st)
#   freetype2   - font rasterizer (dwm, st, dmenu, tabbed)
#   fontconfig  - font discovery (dwm, st, dmenu, tabbed)
#   harfbuzz    - text shaping/ligatures (st/hb.c)
#   imlib2      - image loading for icat/graphics (st)
#   zlib        - compressed image data (st/graphics.c)
#   ncurses     - tic(1) for installing st-256color terminfo
#   pkgconf     - pkg-config used by st/config.mk

# X session, compositor, notifications, launchers, monitors and helper tools
# called from scripts/ (autostart, keybinds, statusbar clicks, cheatsheet).
RUNTIME_PKGS="
bash
coreutils
grep
gawk
procps-ng
dbus
xdg-user-dirs
xdg-utils
mesa
libinput
xorg-server
xorg-xinit
xorg-xrandr
xorg-xrdb
xwallpaper
dex
picom
dunst
libnotify
hicolor-icon-theme
kitty
thunar
flameshot
libpulse
pavucontrol-qt
iproute2
htop
nvtop
util-linux
python
less
mate-polkit
"
# Package roles:
#   bash           - scripts/volume.sh (#!/usr/bin/env bash)
#   coreutils      - date, printf, mktemp, etc. used by helper scripts
#   grep           - GNU grep -P in slstatus-volume.sh/volume.sh
#   gawk           - awk formatting in slstatus-calendar.sh
#   procps-ng      - watch(1) for slstatus-clock.sh
#   dbus           - dbus-run-session in ~/.xinitrc, notify-send backend
#   xdg-user-dirs  - xdg-user-dirs-update
#   xdg-utils      - xdg-open and desktop integration
#   mesa           - GLX/OpenGL userspace needed by picom
#   libinput       - input driver for xorg-server
#   xorg-server    - X11 server
#   xorg-xinit     - startx for ~/.xinitrc
#   xorg-xrandr    - RandR tools
#   xorg-xrdb      - loads ~/.Xresources (Xft.dpi, cursor size)
#   xwallpaper     - wallpaper set by scripts/autostart.sh
#   dex            - launches ~/.config/autostart/*.desktop from scripts/autostart.sh
#   picom          - compositor for dwm/st alpha and blur
#   dunst          - notification daemon (dunst/reload, dunst/config)
#   libnotify      - notify-send used by volume/monitor/status scripts
#   hicolor-icon-theme - fallback icon theme
#   kitty          - fallback terminal for popups/keybinds; kitty/ config
#   thunar         - file manager on Super+e
#   flameshot      - screenshot keybinds (Print / Super+Print)
#   libpulse       - pactl used by slstatus-volume.sh and volume.sh
#   pavucontrol-qt - volume control GUI on statusbar click
#   iproute2       - ip used by slstatus-network.sh
#   htop           - Super+click CPU/MEM monitor popup
#   nvtop          - Super+click GPU/VRAM monitor popup
#   util-linux     - cal used by slstatus-calendar.sh
#   python         - scripts/cheatsheet.py
#   less           - pager inside st/kitty
#   mate-polkit    - polkit authentication agent started by autostart.sh

# Fonts referenced by st/config.h, tabbed/config.h, dwm/config.h and CJK/emoji
# fallbacks in fontconfig.
FONT_PKGS="
ttf-jetbrains-mono-nerd
noto-fonts-cjk
noto-fonts-emoji
"
# Package roles:
#   ttf-jetbrains-mono-nerd - JetBrainsMono Nerd Font (dwm/st/tabbed fonts)
#   noto-fonts-cjk          - CJK fallback glyphs
#   noto-fonts-emoji        - color emoji fallback glyphs

if [ "$LIST_ONLY" -eq 1 ]; then
	echo "== build =="
	# shellcheck disable=SC2086
	printf '%s\n' $BUILD_PKGS
	echo "== runtime =="
	# shellcheck disable=SC2086
	printf '%s\n' $RUNTIME_PKGS
	echo "== fonts =="
	# shellcheck disable=SC2086
	printf '%s\n' $FONT_PKGS
	exit 0
fi

require_pacman() {
	command -v pacman >/dev/null 2>&1 || die "pacman not found (this script targets Arch Linux)"
}

if [ "$DRY_RUN" -eq 1 ]; then
	require_pacman
	missing=
	for pkg in $BUILD_PKGS $RUNTIME_PKGS $FONT_PKGS; do
		if ! pacman -Q "$pkg" >/dev/null 2>&1; then
			missing="$missing $pkg"
		fi
	done
	if [ -z "$missing" ]; then
		echo "== all dependency packages already installed =="
	else
		echo "== would install:$missing =="
	fi
	exit 0
fi

# ---------------------------------------------------------------------------
# Preflight
# ---------------------------------------------------------------------------
REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)
if [ "$DEPS_ONLY" -eq 0 ]; then
	command -v make >/dev/null 2>&1 || die "make not found (install base-devel)"
	for p in $PROJECTS; do
		[ -f "$REPO_ROOT/$p/Makefile" ] || die "missing $p/Makefile in $REPO_ROOT (run install.sh from the repo root)"
	done
fi

if [ "$(id -u)" -eq 0 ]; then
	SUDO=
	if [ -n "${SUDO_USER:-}" ] && [ "$SUDO_USER" != "root" ]; then
		REAL_USER=$SUDO_USER
	else
		REAL_USER=root
	fi
	REAL_HOME=$(getent passwd "$REAL_USER" | cut -d: -f6)
else
	command -v sudo >/dev/null 2>&1 || die "sudo not found"
	SUDO=sudo
	REAL_USER=$(id -un)
	REAL_HOME=${HOME:-$(getent passwd "$REAL_USER" | cut -d: -f6)}
fi
[ -n "$REAL_HOME" ] || die "cannot determine home directory for $REAL_USER"

# Run user-file operations as the real user, never as root.
run_as_user() {
	if [ "$(id -un)" = "$REAL_USER" ]; then
		"$@"
	elif command -v runuser >/dev/null 2>&1; then
		runuser -u "$REAL_USER" -- "$@"
	else
		su -s /bin/sh "$REAL_USER" -c 'exec "$@"' sh "$@"
	fi
}

install_packages() {
	missing=
	for pkg in "$@"; do
		if ! pacman -Q "$pkg" >/dev/null 2>&1; then
			missing="$missing $pkg"
		fi
	done

	if [ -z "$missing" ]; then
		echo "== all dependency packages already installed =="
		return 0
	fi
	echo "== installing:$missing =="
	# shellcheck disable=SC2086
	$SUDO pacman -S --needed $missing || die "failed to install packages:$missing (check network and pacman mirrors)"
}

# ---------------------------------------------------------------------------
# Stage 2: config symlink
# ---------------------------------------------------------------------------
ensure_config_symlink() {
	if [ -n "${XDG_CONFIG_HOME:-}" ] && [ "$(id -un)" = "$REAL_USER" ]; then
		CONFIG_BASE=$XDG_CONFIG_HOME
	else
		CONFIG_BASE=$REAL_HOME/.config
	fi
	case "$CONFIG_BASE" in
	/*) ;;
	*) die "XDG_CONFIG_HOME must be an absolute path: $CONFIG_BASE" ;;
	esac
	CONFIG_LINK=$CONFIG_BASE/suckless

	if [ -L "$CONFIG_LINK" ]; then
		_target=$(readlink -f "$CONFIG_LINK" 2>/dev/null || readlink "$CONFIG_LINK")
		if [ "$_target" = "$REPO_ROOT" ]; then
			echo "== config symlink ok: $CONFIG_LINK -> $REPO_ROOT =="
		else
			die "$CONFIG_LINK points to $_target, expected $REPO_ROOT (move or remove it manually)"
		fi
	elif [ -e "$CONFIG_LINK" ]; then
		die "$CONFIG_LINK already exists as a file or directory (move or remove it manually)"
	else
		run_as_user mkdir -p "$CONFIG_BASE" || die "cannot create $CONFIG_BASE"
		run_as_user ln -s "$REPO_ROOT" "$CONFIG_LINK" || die "cannot create symlink $CONFIG_LINK"
		echo "== created config symlink: $CONFIG_LINK -> $REPO_ROOT =="
	fi
}

# ---------------------------------------------------------------------------
# Stage 3: compile and install only changed projects (decided by make -q)
# ---------------------------------------------------------------------------
# Shared theme headers are included by every project's config.h. If one is
# newer than the reference binary, touch config.h so make sees the change.
theme_newer_than() {
	for h in "$REPO_ROOT"/themes/*.h; do
		[ -f "$h" ] || continue
		[ "$h" -nt "$1" ] && return 0
	done
	return 1
}

compile_project() {
	p=$1
	dir=$REPO_ROOT/$p
	installed=$PREFIX/bin/$p
	local_bin=$dir/$p
	status="up to date"

	ref=$installed
	[ -f "$ref" ] || ref=$local_bin
	if [ -f "$dir/config.h" ] && [ -f "$ref" ] && theme_newer_than "$ref"; then
		run_as_user touch "$dir/config.h"
	fi

	printf '  %-10s ' "$p"

	if run_as_user make -q -C "$dir" all >"$LOG" 2>&1; then
		:
	else
		rc=$?
		[ "$rc" -eq 1 ] || build_failed "$p"
		run_as_user make -C "$dir" >"$LOG" 2>&1 || build_failed "$p"
		status="built"
	fi

	if [ ! -x "$installed" ] || { [ -x "$local_bin" ] && [ "$local_bin" -nt "$installed" ]; }; then
		$SUDO make -C "$dir" install PREFIX="$PREFIX" >"$LOG" 2>&1 || build_failed "$p"
		status="installed"
	fi

	echo "$status"
}

build_failed() {
	echo "FAILED"
	cat "$LOG" >&2
	rm -f "$LOG"
	die "build/install failed in $1"
}

# ---------------------------------------------------------------------------
# Stage 4: X session entry, .xinitrc and .Xresources
# ---------------------------------------------------------------------------
# write_file <path> <content> <as_user: 0|1>
write_file() {
	_path=$1
	_content=$2
	_as_user=$3
	_tmp=$(mktemp) || die "mktemp failed"
	printf '%s\n' "$_content" >"$_tmp"
	chmod 644 "$_tmp"
	if [ -f "$_path" ] && cmp -s "$_path" "$_tmp"; then
		echo "== $_path: unchanged, skipped =="
		rm -f "$_tmp"
		return 0
	fi
	if [ -e "$_path" ] && [ ! -e "$_path.bak" ]; then
		if [ "$_as_user" -eq 1 ]; then
			run_as_user cp "$_path" "$_path.bak" || die "cannot back up $_path"
		else
			$SUDO cp "$_path" "$_path.bak" || die "cannot back up $_path"
		fi
		echo "== backed up $_path to $_path.bak =="
	fi
	if [ "$_as_user" -eq 1 ]; then
		run_as_user cp "$_tmp" "$_path" || die "cannot write $_path as $REAL_USER"
	else
		$SUDO cp "$_tmp" "$_path" || die "cannot write $_path"
	fi
	echo "== wrote $_path =="
	rm -f "$_tmp"
}

setup_session() {
	$SUDO mkdir -p "$DEST" || die "cannot create $DEST"

	# Entry for display managers. startx uses ~/.xinitrc instead.
	write_file "$DEST/suckless.desktop" "$(cat <<EOF
[Desktop Entry]
Name=suckless
Comment=Personal suckless desktop
Exec=dbus-run-session $PREFIX/bin/dwm
TryExec=$PREFIX/bin/dwm
Type=Application
DesktopNames=dwm
EOF
)" 0

	# Before .xinitrc, because .xinitrc loads it.
	if [ -e "$REAL_HOME/.Xresources" ]; then
		echo "== keeping existing $REAL_HOME/.Xresources =="
	else
		write_file "$REAL_HOME/.Xresources" "Xft.dpi: 120
Xcursor.theme: Nordzy-cursors-white
Xcursor.size: 36" 1
	fi

	write_file "$REAL_HOME/.xinitrc" "$(cat <<EOF
#!/bin/sh
# generated by install.sh

# Arch system snippets (exports DISPLAY/XAUTHORITY to systemd and D-Bus)
if [ -d /etc/X11/xinit/xinitrc.d ]; then
	for f in /etc/X11/xinit/xinitrc.d/?*.sh; do
		[ -x "\$f" ] && . "\$f"
	done
	unset f
fi

[ -f "\$HOME/.Xresources" ] && xrdb -merge "\$HOME/.Xresources"

# personal environment variables (startx does not read this by itself)
[ -f "\$HOME/.xprofile" ] && . "\$HOME/.xprofile"

# reuse the systemd user bus; start a new one only if there is none
if [ -n "\${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
	exec $PREFIX/bin/dwm
else
	exec dbus-run-session $PREFIX/bin/dwm
fi
EOF
)" 1
}

# ---------------------------------------------------------------------------
# Main: preflight -> dependencies -> symlink -> compile -> session -> verify
# ---------------------------------------------------------------------------
info "preflight: repo=$REPO_ROOT user=$REAL_USER home=$REAL_HOME prefix=$PREFIX"

if [ "$NO_DEPS" -eq 0 ]; then
	require_pacman
	info "stage 1: dependencies"
	# shellcheck disable=SC2086
	install_packages $BUILD_PKGS $RUNTIME_PKGS $FONT_PKGS
else
	info "stage 1: dependencies skipped (--no-deps)"
fi

if [ "$DEPS_ONLY" -eq 1 ]; then
	info "dependencies complete (--deps-only)"
	exit 0
fi

info "stage 2: config symlink"
ensure_config_symlink

info "stage 3: compile suckless projects"
[ -z "$SUDO" ] || $SUDO -v # ask for the password before the list is drawn
LOG=$(mktemp) || die "mktemp failed"
for p in $PROJECTS; do
	compile_project "$p"
done
rm -f "$LOG"

info "stage 4: X session entry and user session files"
setup_session

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
info "summary"
failed=0
for p in $PROJECTS; do
	if [ -x "$PREFIX/bin/$p" ]; then
		echo "  ok: $PREFIX/bin/$p"
	elif command -v "$p" >/dev/null 2>&1; then
		warn "$p found at $(command -v "$p"), not in $PREFIX/bin"
	else
		warn "missing binary: $PREFIX/bin/$p"
		failed=1
	fi
done
if infocmp st-256color >/dev/null 2>&1; then
	echo "  ok: terminfo st-256color"
else
	warn "terminfo st-256color not found; run: tic -sx $REPO_ROOT/st/st.info"
	failed=1
fi
if command -v python3 >/dev/null 2>&1; then
	python3 "$REPO_ROOT/scripts/cheatsheet.py" --check || failed=1
fi
for asset in \
	"$REAL_HOME/Pictures/Wallpapers/night-clouds-scenery.jpg:wallpaper (autostart falls back to /usr/share/backgrounds)" \
	"$REAL_HOME/.local/share/icons/candy-icons-master:dunst icon theme (falls back to hicolor)" \
	"$REAL_HOME/.local/share/icons/Nordzy-cursors-white:cursor theme from ~/.Xresources (falls back to default)"; do
	_path=${asset%%:*}
	_label=${asset#*:}
	[ -e "$_path" ] || warn "missing asset: $_label: $_path"
done
[ "$failed" -eq 0 ] || die "verification failed; see warnings above"
info "installation complete"
