# suckless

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
| `dwm/` | dynamic window manager. Key additions: vanitygaps, systray, focusdir, setcfact, cyclelayout, autostart patch. `vanitygaps.c` is `#include`d by `dwm.c`. Layout bar: Button1=cycle maju, Button2=cycle mundur, Button3=reset ke tile. Symbols: 󰕰/󰯌/󰕭/󰖱/󰖯 (`nf-md-view_grid`, `nf-md-view_split_vertical`, `nf-md-view_column`, `nf-md-window_open`, `nf-md-window_maximize`). |
| `st/` | simple terminal. Patches: scrollback (1000 lines), boxdraw, alpha (opacity `0.8`), anysize, lesscases (sequential cursor shapes), bold-is-not-bright, ctrl-word-delete (Ctrl+Backspace), blinking-cursor-fix. Cursor: blinking underline (`cursorshape = 1`, `blinktimeout = 800`). `boxdraw.c`/`boxdraw_data.h` included. |
| `dmenu/` | dynamic menu. Patches: fuzzy matching (default on), floating bar padding, highlight. |
| `slstatus/` | status bar feeding dwm's bar. |
| `dunst/` | notification daemon config `dunstrc` (dunst ≥1.13 syntax; Tokyo Night palette; `progress_bar` for `int:value` volume hints; icons `~/.local/share/icons/candy-icons-master` + hicolor) + `reload` restart script. |
| `picom/` | compositor config (`picom.conf`): glx, vsync, rounded corners, shadows, fade, blur. |
| `themes/` | shared color scheme. `current.h` includes `tokyonight-pastel.h` (Tokyo Night Pastel); all projects `#include "../themes/current.h"`. |
| `scripts/` | `autostart.sh` (called by dwm), `volume.sh`, `volume-pamixer.sh`, `volume-status.sh`. |

## Requirements

- X11 (`libX11`, `libXft`, `libXinerama`, `libXrandr`, `freetype`, `fontconfig`, ...)
- C compiler + `make`
- Fonts: **JetBrainsMono Nerd Font** (primary), **Noto Sans CJK JP**, **Noto Color Emoji**
- dwm: `picom`, `dunst`, `kitty`, `st`, `Thunar`, `dmenu`, `flameshot`, `xwallpaper`, `nm-applet`, `slstatus`, `pamixer`/`pactl`
- dunst: `xdg-open`, icon theme `candy-icons-master` (`~/.local/share/icons`), `dmenu`

## Build & install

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

Clean build artifacts:

```sh
for p in dwm st dmenu slstatus; do make -C "$p" clean; done
```

## Configuration

Edit `config.h` in each project, then `make` again. Defaults come from
`config.def.h`; applied suckless patches are kept in `patches/`.

- **Theme:** change `themes/current.h` (currently includes
  `tokyonight-pastel.h`), rebuild all projects.
- **st word delete:** `Ctrl+Backspace` / `Ctrl+Delete` delete a word.
  Requires readline bindings in `~/.inputrc` (`\e[3;5~`: kill-word,
  `\e\177`: backward-kill-word).
- **dwm keybindings:** `dwm/config.h`. `MODKEY` = Super (Mod4).
  `MODKEY+Return` st, `MODKEY+Shift+Return` kitty, `MODKEY+d` dmenu,
  `MODKEY+e` Thunar, `MODKEY+q` kill client, `MODKEY+Shift+q` quit,
  `MODKEY+b` toggle bar, `MODKEY+1..9` tags, `MODKEY+Mod1+l` cycle layout.
  Tags: 空 海 山 川 森 風 火 水 月.
- **Autostart:** dwm runs `${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/autostart.sh`
  (wallpaper, `xrandr`, `picom`, `dunst`, polkit agent, `slstatus`, `nm-applet`).
  All script paths resolve via `XDG_CONFIG_HOME` with `~/.config` fallback; no
  hardcoded absolute paths. Adjust wallpaper/agent for your machine.
- **X session:** `make install` does not install a display-manager session entry.
  Run `sudo scripts/install-xsession.sh` to write `/usr/share/xsessions/dwm.desktop`
  (override `DWM_BIN` / `DEST` as needed). Untuk `startx`, cukup `exec dwm` di `~/.xinitrc`.

## Notes

- Single git repo at the root; nested `.git` directories and `*-backup`
  copies have been removed.
