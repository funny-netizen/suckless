# suckless

[![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue?style=flat-square)](LICENSE) [![GitHub last commit](https://img.shields.io/github/last-commit/funny-netizen/suckless?style=flat-square)](https://github.com/funny-netizen/suckless/commits/main)

Personal [suckless](https://suckless.org/) setup: **dwm** window manager,
**st** terminal, **dmenu** launcher, **slstatus** status bar, plus theming,
notifications (**dunst**), compositor (**picom**) and helper scripts.

Everything is configured in C headers (`config.h`) / shell scripts — no
runtime config files for the core tools. Build artifacts (`*.o`, binaries)
are not tracked; `patches/` directories are kept so you can re-apply or
review applied patches.

## Structure

| Directory | Contents |
|-----------|----------|
| `dwm/` | dynamic window manager. Key additions: vanitygaps, systray, focusdir, setcfact, cyclelayout, autostart patch. `vanitygaps.c` is `#include`d by `dwm/config.h`. Layout bar: Button1=cycle maju, Button2=cycle mundur, Button3=reset ke tile. Symbols: 󰕰/󰯌/󰕭/󰖱/󰖯 (`nf-md-view_grid`, `nf-md-view_split_vertical`, `nf-md-view_column`, `nf-md-window_open`, `nf-md-window_maximize`). |
| `st/` | simple terminal. Patches: scrollback (1000 lines), boxdraw, alpha (opacity `0.8`), anysize, lesscases (sequential cursor shapes), bold-is-not-bright, ctrl-word-delete (Ctrl+Backspace), blinking-cursor-fix. Cursor: blinking block (`cursorshape = 0`, `blinktimeout = 800`). `boxdraw.c`/`boxdraw_data.h` included. |
| `dmenu/` | dynamic menu. Patches: fuzzy matching (default on), floating bar padding, highlight. |
| `slstatus/` | status bar feeding dwm's bar. |
| `dunst/` | notification daemon config `dunstrc` (dunst ≥1.13 syntax; Tokyo Night palette; `progress_bar` for `int:value` volume hints; icons `~/.local/share/icons/candy-icons-master` + hicolor) + `reload` restart script. |
| `picom/` | compositor config (`picom.conf`): glx, vsync, rounded corners, shadows, fade, blur. |
| `themes/` | shared color scheme. `current.h` includes `tokyonight-pastel.h` (Tokyo Night Pastel); included by `dwm`, `st` and `dmenu` via `#include "../themes/current.h"` (`slstatus` does not). |
| `scripts/` | `autostart.sh` (called by dwm), `install-xsession.sh`, `volume.sh`, `volume-pamixer.sh`, `volume-status.sh`. |

## Requirements

- X11 development headers/libraries (`libX11`, `libXft`, `libXinerama`, `freetype2`, `fontconfig`)
- C compiler + `make`
- Fonts: **JetBrainsMono Nerd Font** (primary), **Noto Sans CJK JP**, **Noto Color Emoji**
- dwm: `picom`, `dunst`, `kitty`, `st`, `Thunar`, `dmenu`, `flameshot`, `xwallpaper`, `nm-applet`, `slstatus`, `pamixer`/`pactl`
- dunst: `xdg-open`, icon theme `candy-icons-master` (`~/.local/share/icons`), `dmenu`

## Quickstart

Install the [Requirements](#requirements) first. Place this repo at
`${XDG_CONFIG_HOME:-$HOME/.config}/suckless` so dwm and the helper scripts find
their runtime configs; no absolute path is hardcoded.

Each project is standalone suckless:

```sh
cd dwm      # or st / dmenu / slstatus
make
sudo make install   # installs to PREFIX, default /usr/local
```

Build everything:

```sh
for p in dwm st dmenu slstatus; do make -C "$p"; done
```

Start a display-manager session by installing the X session entry, or run `exec dwm`
from `~/.xinitrc` for `startx`. Verify the desktop by logging into dwm: the status
bar comes from `slstatus`, launched by `scripts/autostart.sh`.

Clean build artifacts:

```sh
for p in dwm st dmenu slstatus; do make -C "$p" clean; done
```

## Usage

Common tasks after installation:

- Switch layout: `MODKEY+Mod1+l` cycles layouts; click the layout symbol to cycle
  forward (Button1), backward (Button2), or reset to tile (Button3).
- Open a terminal with `MODKEY+Return` (`st`), `MODKEY+Shift+Return` (`kitty`),
  or `MODKEY+d` (`dmenu_run`).
- Restart notifications with the repo's config:

```sh
./dunst/reload
```

This kills dunst, waits 1 s for the D-Bus name to be released, restarts with
`dunst/dunstrc`, and sends 9 test notifications.
- Install the display-manager session entry (override `DWM_BIN` / `DEST` as needed):

```sh
sudo scripts/install-xsession.sh
```

When `DWM_BIN` resolves to `/usr/local/bin/dwm`, the script prints
`installed: /usr/share/xsessions/dwm.desktop -> /usr/local/bin/dwm`.

## Configuration

Edit `config.h` in each project, then `make` again. Defaults come from
`config.def.h` (each Makefile copies it to `config.h` only when `config.h` is
missing); applied suckless patches are kept in `patches/`.

| Setting | File | Current value | Description |
|---------|------|---------------|-------------|
| `cursorshape` | `st/config.h` | `0` | Cursor shape: 0 block, 1 underline, 2 bar, 3 snowman. |
| `blinktimeout` | `st/config.h` | `800` | Blink interval in ms; `0` disables blinking (shape 3 never blinks). |
| `alpha` | `st/config.h` | `0.8` | Background opacity (requires `picom`). |
| `MODKEY` | `dwm/config.h` | `Mod4Mask` | Super key for dwm shortcuts. |
| `fuzzy` | `dmenu/config.h` | `1` | Fuzzy matching on by default. |

- **Theme:** change `themes/current.h` (currently includes
  `tokyonight-pastel.h`), rebuild `dwm`, `st` and `dmenu`.
- **st word delete:** `Ctrl+Backspace` / `Ctrl+Delete` delete a word.
  Requires readline bindings in `~/.inputrc` (`\e[3;5~`: kill-word,
  `\e\177`: backward-kill-word).
- **dwm keybindings:** `dwm/config.h`. `MODKEY` = Super (Mod4).
  `MODKEY+Return` st, `MODKEY+Shift+Return` kitty, `MODKEY+d` dmenu,
  `MODKEY+e` Thunar, `MODKEY+q` kill client, `MODKEY+Shift+q` quit,
  `MODKEY+b` toggle bar, `MODKEY+1..9` tags, `MODKEY+Mod1+l` cycle layout.
  Tags: 空 海 山 川 森 風 火 水 月.
- **Autostart:** dwm runs `${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/autostart.sh`
  (`xwallpaper`, `picom`, `dunst`, polkit agent, `slstatus`, `nm-applet`; an
  `xrandr` line is commented out).
  Runtime config paths resolve via `XDG_CONFIG_HOME` with `~/.config` fallback; no
  hardcoded dotfiles path. Adjust wallpaper/agent for your machine.
- **X session:** `make install` does not install a display-manager session entry.
  Run `sudo scripts/install-xsession.sh` to write `/usr/share/xsessions/dwm.desktop`
  (override `DWM_BIN` / `DEST` as needed). Untuk `startx`, cukup `exec dwm` di `~/.xinitrc`.

## Notes

- Single git repo at the root; nested `.git` directories and `*-backup`
  copies have been removed.
- `config.h` and `config.def.h` are kept in sync for `dwm` (layouts, volume keys)
  and `st` (cursor settings).

## Contributing

Edit the relevant `config.h` (keep `config.def.h` in sync when changing template
defaults), rebuild that project (for example `make -C dwm`), and open a pull request
or send a patch to [funny-netizen/suckless](https://github.com/funny-netizen/suckless).

## License

Personal configuration files, themes, helper scripts, and modifications in this
repo are licensed under **GPL-3.0-or-later** (see [LICENSE](LICENSE) for the full
GNU GPLv3 text).

The bundled upstream projects keep their original licenses: `dwm`, `st` and
`dmenu` use the MIT/X Consortium License ([dwm/LICENSE](dwm/LICENSE),
[st/LICENSE](st/LICENSE), [dmenu/LICENSE](dmenu/LICENSE)), and `slstatus` uses
the ISC License ([slstatus/LICENSE](slstatus/LICENSE)).
