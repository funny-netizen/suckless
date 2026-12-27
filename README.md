# suckless

[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue?style=flat-square)](LICENSE) [![GitHub last commit](https://img.shields.io/github/last-commit/funny-netizen/suckless?style=flat-square)](https://github.com/funny-netizen/suckless/commits/main)

Personal [suckless](https://suckless.org/) desktop: **dwm** window manager,
**st** terminal, **dmenu** launcher, **slstatus** status bar and **tabbed**
terminal tabs, with a shared Tokyo Night theme, notifications (**dunst**),
compositor (**picom**) and helper scripts for clickable status modules.

Suckless core tools are configured in `config.h` and shell scripts. External
tools (`dunst`, `picom`, `kitty`, `htop`, `nvtop`) keep their configs in this
repo as well. Build artifacts (`*.o`, binaries) are not tracked; `patches/`
directories hold the reference diffs already applied to each project.

## Structure

| Directory | Contents |
|-----------|----------|
| `dwm/` | Dynamic window manager. Applied patches include vanitygaps, cfacts, attachaside, barpadding, hide_vacant_tags, focusadjacenttag, alwayscenter, systray, statuscmd and autostart; local additions add directional window moves (`movedir`), floating rules with top-right gaps, clickable status sections with `^c#RRGGBB^` colors, and runtime keybindings/rules. `vanitygaps.c` is `#include`d by `dwm/config.h`. |
| `st/` | Simple terminal. Patches/applied features: scrollback (1000 lines), boxdraw, alpha (`0.8`), anysize, lesscases (cursor shapes), bold-is-not-bright, ctrl-word-delete, blinking-cursor-fix and HarfBuzz ligatures (`hb.c`). |
| `dmenu/` | Dynamic menu. Patches: fuzzy matching (default on), highlight, case-insensitive, mouse support, floating bar padding, numbers. |
| `slstatus/` | Status bar feeding dwm: CPU, MEM, GPU/VRAM, volume, date, clock and network, with color codes and click markers. |
| `tabbed/` | XEmbed tab container for st (`tabbed -c -n st st -w`). Patches: autohide, cwd, drag, clientnumber, separator, move-clamped. |
| `kitty/` | Fallback terminal config (`kitty.conf` + theme files). |
| `htop/`, `nvtop/` | Module-specific monitor configs used by the statusbar popups (`HTOPRC`, `nvtop -c`). |
| `dunst/` | Notification daemon config `dunstrc` (dunst ≥1.13 syntax; Tokyo Night palette; `progress_bar` for `int:value` volume hints; icon theme `candy-icons-master` + hicolor) and `reload` restart script. |
| `picom/` | Compositor config (`picom.conf`, v13): glx, vsync, blur, shadows, rounded corners, inactive-window opacity/dim and open/close/tag animations. |
| `themes/` | Shared palette. `current.h` includes `tokyonight-purple-dark.h` (Tokyo Night Purple Dark, Storm palette + purple accent); `tokyonight-pastel.h` is kept as an alternative. Included by `dwm`, `st`, `dmenu`, `tabbed` and `slstatus`. |
| `scripts/` | `autostart.sh` (run by dwm), runtime configs (`keys`, `rules`, `statusclick`), media-key OSD (`volume.sh`), and one script per slstatus section: `slstatus-volume.sh`, `slstatus-network.sh`, `slstatus-monitor.sh`, `slstatus-calendar.sh`. |
| `install.sh` | Build and install only projects whose sources changed, plus the dwm X session entry. |

## Requirements

- C compiler, `make`, `pkg-config`
- X11 development headers: `libX11`, `libXft`, `libXinerama` (dwm, dmenu),
  `freetype2`, `fontconfig`, and `harfbuzz` (st ligatures)
- Fonts: **JetBrainsMono Nerd Font** (primary), **Noto Sans CJK JP**,
  **Noto Color Emoji**
- Runtime tools: `picom`, `dunst`, `kitty`, `st`, `tabbed`, `slstatus`,
  `Thunar`, `dmenu_run`, `flameshot`, `xwallpaper`, `pactl` / `pamixer`,
  `pavucontrol`, `nvidia-smi` (GPU/VRAM module), `ip`, `htop`, `nvtop`, `cal`,
  `notify-send`, `nm-connection-editor` / `nmcli` (optional NetworkManager GUI)
- dunst: `xdg-open`, icon theme `candy-icons-master` in `~/.local/share/icons`,
  `dmenu`

## Quickstart

Install the [Requirements](#requirements) first. Place this repo at
`${XDG_CONFIG_HOME:-$HOME/.config}/suckless` so dwm and the helper scripts find
their runtime configs; no absolute path is hardcoded.

Build and install everything that changed (uses `sudo` when not root):

```sh
./install.sh
```

`install.sh` checks `dwm`, `st`, `dmenu`, `slstatus` and `tabbed`, rebuilding
any project whose installed binary is missing or older than its sources or a
shared theme header. It also writes `/usr/share/xsessions/dwm.desktop` pointing
at `DWM_BIN` (default `dwm` from `PATH`, fallback `/usr/local/bin/dwm`).
Override `PREFIX`, `DWM_BIN` or `DEST` if needed.

Build one project manually:

```sh
cd tabbed    # or dwm / st / dmenu / slstatus
make
sudo make install
```

Clean build artifacts:

```sh
for p in dwm st dmenu slstatus tabbed; do make -C "$p" clean; done
```

Start dwm from a display manager via the installed session entry, or put
`exec dwm` in `~/.xinitrc` for `startx`. Log in and confirm the bar is shown:
`slstatus` is launched by `scripts/autostart.sh`.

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
| `Ctrl+Backspace` | Delete word (needs readline bindings in `~/.inputrc`) |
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
| `Ctrl+1..9`, `Ctrl+0` | Select tab 1..10 |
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
- `calendar` and `network-info` float at the top-right with 15 px gaps;
  `htop`/`nvtop` float centered. `kitty` is used only as a fallback when `st`
  is missing.

### Notifications and configs

Restart dunst with this repo's config and fire test notifications:

```sh
./dunst/reload
```

It kills dunst, waits 1 s for the D-Bus name to be released, restarts with
`dunst/dunstrc`, then sends 9 test notifications. Binds: `Ctrl+space` closes
one, `Ctrl+Shift+space` closes all, `Ctrl+grave` history.

## Configuration

Edit `config.h` in each project, then rebuild. Defaults live in `config.def.h`
(each Makefile copies it to `config.h` only when `config.h` is missing); keep
`config.h` and `config.def.h` in sync when changing template defaults. Applied
patches are kept in `patches/`.

| Setting | File | Current value | Description |
|---------|------|---------------|-------------|
| `alpha` | `st/config.h` | `0.8` | Background opacity (requires picom). |
| `cursorshape` | `st/config.h` | `0` | 0 block, 1 underline, 2 bar, 3 snowman. |
| `blinktimeout` | `st/config.h` | `800` | Cursor blink interval in ms. |
| `font` | `st/config.h` | JetBrainsMono Nerd Font 19 | Terminal font. |
| `fuzzy` | `dmenu/config.h` | `1` | Fuzzy matching enabled. |
| `MODKEY` | `dwm/config.h` | `Mod4Mask` | Super key for dwm. |
| `MODKEY` | `tabbed/config.h` | `ControlMask` | Ctrl for tabbed shortcuts. |
| `newposition` | `tabbed/config.h` | `-1` | New tab position (-1 = last/rightmost). |
| `separator` | `tabbed/config.h` | `4` | Gap between tabs in px. |
| `interval` | `slstatus/config.h` | `1000` | Status refresh interval in ms. |
| `gappih`/`gappiv`/`gappoh`/`gappov` | `dwm/config.h` | `15` | Inner/outer gaps. |
| `vertpad`/`sidepad` | `dwm/config.h` | `15` | Bar padding. |

- **Theme:** `themes/current.h` currently includes
  `tokyonight-purple-dark.h`. Rebuild `dwm`, `st`, `dmenu`, `tabbed` and
  `slstatus` after changing it; all five read `C_*` palette macros from
  `themes/current.h`.
- **dwm rules:** window classes map to tags and floating rules in
  `dwm/config.h`. Rules support right/top gaps (`>0` places the window at the
  workarea's top-right corner; `0` centers it).
- **st word delete:** `Ctrl+Backspace` / `Ctrl+Delete` delete a word; requires
  readline bindings in `~/.inputrc` (`\e[3;5~`: kill-word, `\e\177`:
  backward-kill-word).
- **Autostart:** dwm runs
  `${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/autostart.sh`, which
  starts `xwallpaper`, `picom`, `dunst`, the polkit-mate authentication agent
  and `slstatus` (`nm-applet` and an `xrandr` line are commented out).
- **X session:** `make install` does not install a session entry; `./install.sh`
  writes `/usr/share/xsessions/dwm.desktop` using `DWM_BIN`/`DEST`. For
  `startx`, use `exec dwm` in `~/.xinitrc`.

## Notes

- Single git repo at the root; nested `.git` directories and `*-backup` copies
  have been removed.
- `AGENTS.md` is local-only (gitignored).
- `tabbed/tabbed` and `tabbed/xembed` are ignored build artifacts.
- Popup scripts support dry-run env vars (`CAL_CLICK_DRY_RUN=1`,
  `NETWORK_CLICK_DRY_RUN=1`, `MONITOR_CLICK_DRY_RUN=1`) to print the command
  they would run.

## Contributing

Edit the relevant `config.h` (keep `config.def.h` in sync when changing template
defaults), rebuild that project (for example `make -C tabbed`), and open a pull
request or send a patch to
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
