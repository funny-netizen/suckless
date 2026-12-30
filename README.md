# suckless

[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue?style=flat-square)](LICENSE)
[![GitHub last commit](https://img.shields.io/github/last-commit/funny-netizen/suckless?style=flat-square)](https://github.com/funny-netizen/suckless/commits/main)
[![Platform: Arch Linux](https://img.shields.io/badge/platform-Arch%20Linux-blue?style=flat-square)](install.sh)
[![Upstream: suckless](https://img.shields.io/badge/upstream-suckless.org-blue?style=flat-square)](https://suckless.org/)

Personal [suckless](https://suckless.org/) desktop for Arch Linux: **dwm**
window manager, **st** terminal, **dmenu** launcher, **slstatus** status bar
and **tabbed** terminal tabs, joined by a shared Tokyo Night theme, **dunst**
notifications, **picom** compositing and clickable status scripts.

Each tool keeps its own `config.h` (generated from `config.def.h` only when it
is missing). Applied diffs live in `<project>/patches/` (official patches) and
`<project>/patches-custom/` (adapted or local changes). Build artifacts
(`*.o`, binaries) are ignored. Per-project documentation:
[dwm](dwm/README.md) · [st](st/README.md) · [dmenu](dmenu/README.md) ·
[slstatus](slstatus/README.md) · [tabbed](tabbed/README.md).

## Quickstart

Target: Arch Linux with `pacman` and `sudo`. The five suckless tools are built
from this repo; `install.sh` installs their dependencies from the official
repositories. Run from the repository root:

```sh
./install.sh
```

`install.sh` uses `pacman` and `sudo` (unless already root), never writes user
files as root, and runs seven stages:

1. Install core build, runtime and font dependencies (`pavucontrol-qt` or `pavucontrol`).
2. Prompt for optional groups (`y`/`n`/`none`): GPU driver, network service, audio stack.
3. Build `dwm`, `st`, `dmenu`, `slstatus` and `tabbed`.
4. Install all five with `sudo make -C <project> install PREFIX=...`; verify binaries and `st-256color` terminfo.
5. Install `/usr/share/xsessions/dwm.desktop` and write `~/.xinitrc` (`xrdb -merge ~/.Xresources`, `exec dbus-run-session <prefix>/bin/dwm`).
6. Create the config symlink, deploy `~/.Xresources` when absent, create `~/Pictures/Screenshots`, and warn about missing non-package assets.
7. Verify binaries, terminfo, config symlink and `scripts/cheatsheet.py --check`; print remaining manual steps.

Options: `--deps-only`, `--build-only`, `--prefix=DIR` (default `/usr/local`),
`--help`. If the config symlink path already exists and points elsewhere (or
is a real directory), the installer stops without overwriting it. See
[Requirements](#requirements) for the full package list.

Start dwm from a display manager through the installed session entry, or run:

```sh
startx
```

`~/.xinitrc` loads `~/.Xresources` and starts dwm inside `dbus-run-session`;
`scripts/autostart.sh` then starts `xwallpaper`, `picom`, `dunst`, the
polkit-mate agent and `slstatus`. Confirm the install with:

```sh
infocmp st-256color >/dev/null && echo "terminfo ok"
slstatus -s -1
python3 scripts/cheatsheet.py --check
```

`slstatus -s -1` prints one status line to stdout; under dwm the bar shows the
same sections and updates every second. Build a single project manually with:

```sh
make -C dwm
sudo make -C dwm install
```

Replace `dwm` with `st`, `dmenu`, `slstatus` or `tabbed` as needed. Clean all
build artifacts with:

```sh
for p in dwm st dmenu slstatus tabbed; do make -C "$p" clean; done
```

## Structure

| Directory | Contents |
|-----------|----------|
| `dwm/` | Dynamic window manager. Official patches: `alpha`, `actualfullscreen`, `alwayscenter`, `attachaside`, `autostart`, `barpadding`, `hide_vacant_tags`, `status2d`, `statuscmd`, `systray`, `vanitygaps` and `xrdb`. Local patches add gap-aware `dwindle`/`spiral` layouts, directional focus/move (`focusdir`/`movedir`), floating rules with top-right gaps, view-adjacent-tag keybinds, `Super+f` fullscreen, clickable status sections with `^c#RRGGBB^` colors and runtime keybindings/rules. |
| `st/` | Simple terminal. Features: scrollback with reflow (`1000` lines), `boxdraw`, `alpha` (`0.8`), `anysize`, `lesscases` cursor shapes, bold-is-not-bright, ctrl-word-delete, blinking-cursor fix, HarfBuzz ligatures (`hb.c`), Kitty graphics protocol (`graphics.c`) and the `icat-mini.sh` image helper. |
| `dmenu/` | Dynamic menu. Patches: fuzzy matching (default on), highlight, case-insensitive, mouse support, floating bar padding and item numbers. |
| `slstatus/` | Status bar feeding dwm: CPU, MEM, GPU/VRAM, volume, date, clock and network, using `status2d` colors and `statuscmd` click markers. |
| `tabbed/` | XEmbed tab container for st (`tabbed -c -n st st -w`). Patches: autohide, cwd, drag, clientnumber, separator and move-clamped. |
| `kitty/` | Fallback terminal config (`kitty.conf` + theme files). |
| `htop/`, `nvtop/` | Module-specific monitor configs used by the statusbar popups (`HTOPRC`, `nvtop -c`). |
| `dunst/` | Notification daemon config `dunstrc` (dunst ≥1.13 syntax; Tokyo Night palette; `progress_bar` for `int:value` volume hints; icon theme `candy-icons-master` + hicolor) and the `reload` restart script. |
| `picom/` | Compositor config (`picom.conf`, v13): glx, vsync, blur, shadows, rounded corners, inactive-window opacity/dim and open/close/tag animations (dmenu slides down from top; dunst notifications slide in from the right). |
| `themes/` | Shared palette. `current.h` includes `tokyonight-purple-dark.h` (Tokyo Night Purple Dark, Storm palette + purple accent), included by `dwm`, `st`, `dmenu`, `tabbed` and `slstatus` through `config.h`. |
| `scripts/` | `autostart.sh` (run by dwm), runtime configs (`keybinds`, `rules`, `statusclick`), cheatsheet generator (`cheatsheet.py`), media-key OSD (`volume.sh`) and the status scripts: `slstatus-volume.sh`, `slstatus-network.sh`, `slstatus-monitor.sh`, `slstatus-calendar.sh`, `slstatus-clock.sh`. |
| `install.sh` | Full Arch Linux installer: core dependencies, optional GPU/network/audio groups, build and install of all five suckless projects, X session and user config, `${XDG_CONFIG_HOME:-$HOME/.config}/suckless` symlink, and verification. |

## Requirements

`./install.sh` installs these packages from the Arch repositories:

- **Build:** `base-devel`, `libx11`, `libxft`, `libxinerama`, `libxrender`, `freetype2`, `fontconfig`, `harfbuzz`, `imlib2`, `zlib`, `ncurses` (`tic`).
- **Runtime:** `bash`, `coreutils`, `grep`, `gawk`, `procps-ng`, `dbus`, `xdg-user-dirs`, `xdg-utils`, `mesa`, `libinput`, `xorg-server`, `xorg-xinit`, `xorg-xrandr`, `xorg-xrdb`, `xwallpaper`, `picom`, `dunst`, `libnotify`, `hicolor-icon-theme`, `kitty`, `thunar`, `flameshot`, `libpulse` (`pactl`), `pavucontrol-qt` (or `pavucontrol`), `iproute2`, `htop`, `nvtop`, `util-linux` (`cal`), `python`, `less`, `mate-polkit`.
- **Fonts:** `ttf-jetbrains-mono-nerd` (JetBrainsMono Nerd Font), `noto-fonts-cjk` (Noto Sans CJK JP), `noto-fonts-emoji` (Noto Color Emoji).
- **Optional groups** (`y`/`n`/`none`): GPU driver (NVIDIA `nvidia-open`, or `nvidia-open-dkms` + kernel headers; Intel `mesa vulkan-intel`; AMD `mesa vulkan-radeon`); network service (`networkmanager` + `network-manager-applet` or `dhcpcd`, enabled with `systemctl`); audio stack (PipeWire `pipewire wireplumber pipewire-pulse` or PulseAudio `pulseaudio pulseaudio-alsa`, user services).
- **Built from this repo:** `dwm`, `st`, `dmenu` (+ `dmenu_run`, `dmenu_path`, `stest`), `slstatus`, `tabbed` (+ `xembed`).
- **Non-package assets:** `~/Pictures/Wallpapers/night-clouds-scenery.jpg` (wallpaper; falls back to `/usr/share/backgrounds`), `~/.local/share/icons/candy-icons-master` (dunst icons; falls back to `hicolor`), `~/.local/share/icons/Nordzy-cursors-white` (cursor theme from `~/.Xresources`; falls back to default) and the `${XDG_CONFIG_HOME:-$HOME/.config}/suckless` symlink created by `install.sh`.

## Usage

### dwm

`MODKEY` is Super (`Mod4`). Tags: 一 二 三 四 五 六 七 八 九.

Press `Super+/` to open the keybind cheatsheet popup
(`scripts/cheatsheet.py click`); it is sized to ~80% of the connected monitor
(16:9) using st's font cell size, overridable with `CHEATSHEET_SCALE` or
`CHEATSHEET_WIDTH`/`CHEATSHEET_HEIGHT`. From a terminal,
`scripts/cheatsheet.py --show` prints the plain-text cheatsheet, `--markdown`
prints the tables below, `--check` validates `scripts/keybinds`,
`scripts/rules`, and this generated block, and `--sync-readme` regenerates it.

<!-- BEGIN dwm cheatsheet (generated by scripts/cheatsheet.py --markdown; do not edit) -->
**Keyboard** — layouts: tile → dwindle → spiral → floating → monocle

**Launchers**

| Shortcut | Action |
|----------|--------|
| `Super+d` | Launch dmenu |
| `Super+Return` | Launch kitty |
| `Super+Shift+Return` | Launch st |
| `Super+Ctrl+Return` | Launch tabbed st (tabbed -c -n st st -w) |
| `Super+e` | Open Thunar file manager |
| `Super+/` | Show keybind cheatsheet popup |

**Window / WM control**

| Shortcut | Action |
|----------|--------|
| `Super+q` | Close focused window |
| `Super+Shift+q` | Quit dwm |
| `Super+Shift+b` | Toggle status bar |
| `Super+Shift+l` | Cycle layout forward |
| `Super+Space` | Toggle focused window floating |
| `Super+f / Super+Shift+f` | Toggle fullscreen |
| `Super+F5` | Reload ~/.Xresources |
| `Super+Shift+r` | Reload runtime keybindings (scripts/keybinds) |

**Tags**

| Shortcut | Action |
|----------|--------|
| `Super+0` | View all tags |
| `Super+Shift+0` | Assign window to all tags |
| `Super+1..9` | View tag 1..9 |
| `Super+Ctrl+1..9` | Toggle tag 1..9 in view |
| `Super+Shift+1..9` | Move window to tag 1..9 and follow |
| `Super+Ctrl+Shift+1..9` | Toggle tag 1..9 assignment |

**Monitors**

| Shortcut | Action |
|----------|--------|
| `Super+comma/period` | Focus previous / next monitor |
| `Super+Shift+comma/period` | Send window to previous / next monitor |

**Adjacent tags**

| Shortcut | Action |
|----------|--------|
| `Super+Ctrl+Left` | View previous occupied tag |
| `Super+Ctrl+Right` | View next occupied tag |

**Layout / master / stack**

| Shortcut | Action |
|----------|--------|
| `Super+Alt+Left/Right` | Shrink / grow master area |
| `Super+j/k` | Focus next / previous window in stack |
| `Super+i/o` | Increase / decrease master windows |

**Gaps (vanitygaps)**

| Shortcut | Action |
|----------|--------|
| `Super+Alt+h/l` | Increase / decrease all gaps |
| `Super+Alt+Shift+h/l` | Increase / decrease outer gaps |
| `Super+Ctrl+Alt+h/l` | Increase / decrease inner gaps |
| `Super+Alt+b` | Toggle gaps |
| `Super+Ctrl+Alt+b` | Reset gaps to defaults |

**Directional focus / move**

| Shortcut | Action |
|----------|--------|
| `Super+Left/Right` | Focus window left / right |
| `Super+Up/Down` | Focus window up / down |
| `Super+Shift+Left/Right` | Move window left / right |
| `Super+Shift+Up/Down` | Move window up / down |

**Media / screenshots**

| Shortcut | Action |
|----------|--------|
| `Volume Up` | Volume up (dunst OSD) |
| `Volume Down` | Volume down (dunst OSD) |
| `Mute` | Mute volume (dunst OSD) |
| `Print` | Screenshot selection (flameshot gui) |
| `Super+Print` | Full screenshot to ~/Pictures/Screenshots/ |

**Mouse**

| Input | Action |
|----------|--------|
| `Super+Left drag` | Move window |
| `Super+Middle click` | Toggle focused window floating |
| `Super+Right drag` | Resize window |
| `Middle click on window title` | Zoom window to master area |
| `Left click on tag` | View tag |
| `Super+Left click on tag` | Assign focused window to tag |
| `Right click on tag` | Toggle tag in view |
| `Super+Right click on tag` | Toggle focused window tag assignment |
| `Left click on layout symbol` | Cycle layout forward |
| `Right click on layout symbol` | Reset layout to tile |

**Status bar (left click)**

| Section | Action |
|----------|--------|
| `Volume` | Open pavucontrol |
| `Network` | Show network info popup |
| `CPU / MEM` | Open htop |
| `GPU / VRAM` | Open nvtop |
| `Calendar` | Show calendar popup |
| `Clock` | Show clock popup |
<!-- END dwm cheatsheet -->

Active tag uses the theme accent.

### st

`Ctrl+Shift` is `TERMMOD`.

| Key | Action |
|-----|--------|
| `Ctrl+Shift+C` / `Ctrl+Shift+V` | Copy / paste clipboard |
| `Ctrl+Shift+Y` | Paste primary selection |
| `Ctrl+Shift+=` / `Ctrl+Shift+-` | Zoom in / out |
| `Ctrl+Shift+0` | Reset zoom |
| `Shift+PageUp` / `Shift+PageDown` | Scrollback page up / down |
| `Shift+Home` / `Shift+End` | Scrollback start / end |
| `Ctrl+Backspace` | Delete word (`\033\177`, readline default `backward-kill-word`) |
| `Shift+Enter` | Insert newline instead of submitting |

Cursor: blinking block (`cursorshape = 0`, `blinktimeout = 800`). Ligatures use
JetBrainsMono `calt`/`liga` features; they break across color/style/selection
boundaries by terminal design.

### tabbed (st tabs)

`tabbed` grabs keys with `MODKEY = ControlMask`. `Super+Ctrl+Return` in
`scripts/keybinds` runs `tabbed -c -n st st -w`, so `Ctrl+Shift+Return`
also opens a new tab, and the tab bar appears only with two or more tabs.

| Key | Action |
|-----|--------|
| `Ctrl+Shift+Return` / `Ctrl+Shift+T` | New st tab (inherits active tab cwd) |
| `Ctrl+Shift+W` / `Ctrl+q` | Close active tab (closes tabbed on last tab) |
| `Ctrl+Shift+Right` / `Left` | Next / previous tab, wrapping around |
| `Ctrl+1..9` | Select tab 1..9 |
| `Ctrl+0` | Select the last tab (clamped to existing tabs) |
| `Ctrl+Shift+h` / `l` | Rotate tabs backward / forward |
| `Ctrl+Shift+j` / `k` | Move active tab left / right |
| `Ctrl+u` | Focus urgent tab |
| `Ctrl+Shift+u` | Toggle urgent switch |
| `Ctrl+grave` | Pick a tab via dmenu |
| `F11` | Toggle fullscreen |

Mouse on the tab bar: left click selects, middle click closes, scroll wheel
rotates. New tabs are appended at the end (`newposition = -1`); drag reorders tabs.

### Statusbar

`slstatus` updates every second. Clickable sections (left click) are marked in
`slstatus/config.h` and handled in `slstatus.c` via `SIGRTMIN+N`:

| Section | Module | Left click |
|---------|--------|------------|
| 1 | Volume | `scripts/slstatus-volume.sh click` (`pavucontrol-qt` / `pavucontrol`) |
| 2 | Network | `scripts/slstatus-network.sh click` |
| 3-4 | CPU / MEM | `scripts/slstatus-monitor.sh click htop` |
| 5-6 | GPU / VRAM | `scripts/slstatus-monitor.sh click nvtop` |
| 7 | Date | `scripts/slstatus-calendar.sh click` |
| 8 | Clock | `scripts/slstatus-clock.sh click` |

- `slstatus-volume.sh` prints the volume status (`pactl`) and opens
  `pavucontrol-qt` (fallback `pavucontrol`) on click.
- `slstatus-network.sh` prints the network icon; click opens the NetworkManager
  GUI when NetworkManager is active and `nm-connection-editor` exists;
  otherwise it opens a floating st terminal (`class network-info`) with a
  one-screen summary (`q` quits).
- `slstatus-monitor.sh` prints GPU/VRAM (single `nvidia-smi` query per refresh)
  and opens floating st terminals for `htop` (`htop/htoprc`) or `nvtop`
  (`nvtop/interface.ini`) on click. CPU/MEM numbers stay native slstatus.
- `slstatus-calendar.sh` opens a floating st `cal` popup (`q` quits).
- `slstatus-clock.sh` opens a top-right floating st running `watch` with the
  `date +%T` output centered inside the 26x5 window (class `clock-info`).
- `calendar`, `clock-info` and `network-info` float at the top-right with 15 px
  gaps; `htop`/`nvtop` float centered. `kitty` is used only as a fallback when
  `st` is missing.

### Notifications and configs

Restart dunst with this repo's config and fire test notifications:

```sh
./dunst/reload
```

It kills dunst, waits 1 s for the D-Bus name to be released, restarts with
`dunst/dunstrc`, then sends 9 test notifications. Binds: `Ctrl+space` closes
one, `Ctrl+Shift+space` closes all, `Ctrl+grave` history.

## Configuration

Edit `config.h` in each project, then rebuild; `config.def.h` is copied to
`config.h` only when `config.h` is missing, so keep them in sync when changing
template defaults. Applied patches live in `patches/` (official) and
`patches-custom/` (adapted or local); per-project READMEs list every patch and
full config table. Selected settings:

| Setting | File | Current value | Description |
|---------|------|---------------|-------------|
| `MODKEY` | `dwm/config.h` | `Mod4Mask` | Super key for dwm. |
| `gappih`/`gappiv`/`gappoh`/`gappov` | `dwm/config.h` | `15` | Inner/outer gaps. |
| `baralpha` | `dwm/config.h` | `0xd0` | Bar background alpha (requires picom). |
| `vertpad`/`sidepad` | `dwm/config.h` | `15` | Bar padding. |
| `fuzzy` | `dmenu/config.h` | `1` | Fuzzy matching enabled. |
| `barpadh`/`barpadv` | `dmenu/config.h` | `15` / `15` | Floating bar padding. |
| `font` | `st/config.h` | JetBrainsMono Nerd Font 19 | Terminal font. |
| `alpha` | `st/config.h` | `0.8` | Background opacity (requires picom). |
| `cursorshape` | `st/config.h` | `0` | 0 block, 1 underline, 2 bar, 3 snowman. |
| `blinktimeout` | `st/config.h` | `800` | Cursor blink interval in ms. |
| `MODKEY` | `tabbed/config.h` | `ControlMask` | Ctrl for tabbed shortcuts. |
| `newposition` | `tabbed/config.h` | `-1` | New tab position (-1 = last/rightmost). |
| `separator` | `tabbed/config.h` | `4` | Gap between tabs in px. |
| `interval` | `slstatus/config.h` | `1000` | Status refresh interval in ms. |

- **Theme:** `themes/current.h` currently includes
  `tokyonight-purple-dark.h`. Rebuild `dwm`, `st`, `dmenu`, `tabbed` and
  `slstatus` after changing it; all five read `C_*` palette macros from
  `themes/current.h` through their `config.h`.
- **dwm keybindings and rules:** edit `scripts/keybinds` and `scripts/rules`
  and reload keybindings with `Super+Shift+r`; the file formats are documented
  at the top of each file. Rules support `rightgap`/`topgap` (`>0` places the
  floating window at the workarea's top-right corner with that gap; `0` or
  omitted centers it). Validate with `python3 scripts/cheatsheet.py --check`.
  The built-in rules in `dwm/config.h` remain as fallback.
- **st word delete:** `Ctrl+Backspace` sends `\033\177` and `Ctrl+Delete`
  sends `\033[3;5~` from `st/config.h`; bash/readline binds both by default
  (`backward-kill-word`, `kill-word`), so no `~/.inputrc` is needed.
- **Autostart:** dwm runs
  `${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/autostart.sh`, which
  starts `xwallpaper` (repo wallpaper or system fallback), `picom`, `dunst`,
  the polkit-mate authentication agent and `slstatus`.
- **X session:** `./install.sh` installs `/usr/share/xsessions/dwm.desktop`
  and writes `~/.xinitrc` with `xrdb -merge ~/.Xresources` and
  `exec dbus-run-session /usr/local/bin/dwm` (or the chosen `PREFIX`; existing
  user files are backed up to `.bak` before replacement). Running plain
  `make install` only installs the binaries and terminfo, not the session
  entry.

## Notes

- Runtime configs are read from `${XDG_CONFIG_HOME:-$HOME/.config}/suckless`; the symlink to this repo is required for keybindings, rules, status clicks, autostart and popup scripts.
- `AGENTS.md` is local-only (gitignored); `tabbed/tabbed` and `tabbed/xembed` are ignored build artifacts.
- Popup scripts support dry-run env vars (`CAL_CLICK_DRY_RUN=1`, `CLOCK_CLICK_DRY_RUN=1`, `NETWORK_CLICK_DRY_RUN=1`, `MONITOR_CLICK_DRY_RUN=1`, `PAVUCONTROL_CLICK_DRY_RUN=1`) to print the command they would run.
- `install.sh` cannot install non-package assets; follow the warnings it prints for a missing wallpaper, icon theme or cursor theme.

## Contributing

Edit the relevant `config.h` (keep `config.def.h` in sync when changing
template defaults), rebuild that project (for example `make -C tabbed`), and
keep source changes in a matching diff under `patches/` or `patches-custom/`.
Validate the runtime config with `python3 scripts/cheatsheet.py --check`, then
open a pull request or send a patch to
[funny-netizen/suckless](https://github.com/funny-netizen/suckless).

## License

Personal configuration files, themes, helper scripts and modifications in this
repo are licensed under **GPL-3.0-or-later** (see [LICENSE](LICENSE) for the full
GNU GPLv3 text).

Bundled upstream projects keep their original licenses: `dwm`, `st`, `dmenu`
and `tabbed` use the MIT/X Consortium License
([dwm/LICENSE](dwm/LICENSE), [st/LICENSE](st/LICENSE),
[dmenu/LICENSE](dmenu/LICENSE), [tabbed/LICENSE](tabbed/LICENSE));
`slstatus` uses the ISC License ([slstatus/LICENSE](slstatus/LICENSE)).
