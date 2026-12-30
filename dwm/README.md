# dwm

Personal [dwm](https://dwm.suckless.org/) 6.8 configuration for the `suckless` X11 desktop: a tiling window manager with Tokyo Night colors, vanity gaps, a translucent bar, runtime keybindings and window rules, and clickable `slstatus` integration.

[![License: MIT/X](https://img.shields.io/badge/license-MIT%2FX-blue?style=flat-square)](LICENSE)
[![Version](https://img.shields.io/badge/version-6.8-blue?style=flat-square)](config.mk)
[![Part of suckless desktop](https://img.shields.io/badge/part%20of-suckless%20desktop-blue?style=flat-square)](../README.md)

The upstream README is preserved as [`README`](README). This file documents the local configuration and applied patches.

## Features

- Five layouts: `tile`, `dwindle`, `spiral`, `floating` and `monocle`; `dwindle` and `spiral` respect gaps via `patches-custom/dwm-fibonacci-gaps-6.8.diff`.
- Vanity gaps with 15 px inner/outer defaults and 0 px window borders, plus 15 px bar padding.
- Translucent bar: `baralpha` is `0xd0` (~82% opaque) and needs a compositing manager such as [picom](../picom/picom.conf). The window title shares the bar background and layout foreground (`SchemeNorm`); the active tag uses the accent color (`SchemeSel`).
- Colored, clickable status bar: `status2d` colors (`^c#RRGGBB^`) and `statuscmd` section markers (`\001`..`\010`) are forwarded to `slstatus` on click.
- Runtime keybindings in [`../scripts/keybinds`](../scripts/keybinds), reloaded with `Super+Shift+r` without recompiling.
- Runtime window rules in [`../scripts/rules`](../scripts/rules), including tag assignment, floating mode and top-right floating gaps.
- Autostart hook that runs [`../scripts/autostart.sh`](../scripts/autostart.sh) from the XDG config directory; starts wallpaper, picom, dunst, polkit and `slstatus`.
- `Super+/` opens the keybind cheatsheet via [`../scripts/cheatsheet.py`](../scripts/cheatsheet.py).

## Quickstart

Requires an X11 session with a C compiler, `make`, and development headers for Xlib, Xinerama, Xft, fontconfig and XRender (`-lX11 -lXinerama -lXft -lfontconfig -lXrender`).

Runtime dependencies:

- Fonts: **JetBrainsMono Nerd Font**, **Noto Sans CJK JP** and **Noto Color Emoji**.
- A compositor (`picom`) for the bar alpha.
- `slstatus` for the status bar, `dmenu` and `st` for the default keybindings.
- The repo's `scripts/` directory available at `${XDG_CONFIG_HOME:-$HOME/.config}/suckless` (created by [`../install.sh`](../install.sh)).

Build and install:

```sh
make
sudo make install
```

Expected: `dwm` is built from `dwm.c`, `drw.c` and `util.c` at version 6.8 from `config.mk`, then installed to `/usr/local/bin/dwm` with `dwm.1`.

Alternatively, run [`../install.sh`](../install.sh) from the repository root to build and install all five suckless tools and create the X session entry.

Start dwm from a display manager (the session entry installed by `install.sh`) or put `exec dwm` in `~/.xinitrc`. The bar appears when `slstatus` is running; the autostart script starts it automatically when the XDG config path is set up.

## Usage

`MODKEY` is Super (`Mod4Mask`). Tags are named `一`..`九`; the active tag uses the theme accent.

| Shortcut | Action |
| --- | --- |
| `Super+d` | Launch `dmenu_run` |
| `Super+Return` | Launch kitty |
| `Super+Shift+Return` | Launch `st` |
| `Super+Ctrl+Return` | Launch tabbed `st` (`tabbed -c -n st st -w`) |
| `Super+q` / `Super+Shift+q` | Close focused window / quit dwm |
| `Super+Shift+b` | Toggle the bar |
| `Super+Shift+l` | Cycle layout forward |
| `Super+Space` | Toggle focused window floating |
| `Super+f` / `Super+Shift+f` | Toggle fullscreen |
| `Super+Shift+r` | Reload `scripts/keybinds` |
| `Super+F5` | Reload `~/.Xresources` (`xrdb`) |
| `Super+/` | Show the keybind cheatsheet |
| `Super+1..9` | View tag 1..9 |
| `Super+Shift+1..9` | Move window to tag 1..9 and follow |
| `Super+Ctrl+1..9` | Toggle tag 1..9 in view |
| `Super+Ctrl+Shift+1..9` | Toggle tag 1..9 assignment |
| `Super+Ctrl+Left` / `Right` | View previous / next occupied tag |
| `Super+j` / `Super+k` | Focus next / previous window in stack |
| `Super+Left/Right/Up/Down` | Directional focus |
| `Super+Shift+Left/Right/Up/Down` | Move window in that direction |
| `Super+Alt+Left` / `Right` | Shrink / grow master area |
| `Super+Alt+h` / `l` | Increase / decrease all gaps |
| `Super+Alt+b` | Toggle gaps |
| `Super+Alt+Ctrl+b` | Reset gaps to defaults |

Full keybind reference: [`../scripts/keybinds`](../scripts/keybinds) and the generated cheatsheet section in [`../README.md`](../README.md).

Mouse:

| Input | Action |
| --- | --- |
| `Super+Left drag` | Move window |
| `Super+Right drag` | Resize window |
| `Super+Middle click` | Toggle floating |
| Middle click on window title | Zoom window to master |
| Left / right click on tag | View tag / toggle tag in view |
| `Super+Left` / `Super+Right` click on tag | Tag window / toggle tag assignment |
| Left click on layout symbol | Cycle layout |
| Right click on layout symbol | Reset to `tile` |
| Left click on status section | Run the matching `slstatus` click action |

Status clicks are resolved at click time from [`../scripts/statusclick`](../scripts/statusclick); see the [slstatus README](../slstatus/README.md) for the section map.

## Configuration

`config.h` is the active configuration. `config.def.h` is the template copied to `config.h` only when `config.h` is missing; keep them in sync when changing defaults. `config.mk` holds the version (`6.8`), install paths and compiler/linker flags. Includes `../themes/current.h` (currently `tokyonight-purple-dark.h`).

| Setting | Value | Description |
| --- | --- | --- |
| `MODKEY` | `Mod4Mask` | Super modifier |
| `baralpha` | `0xd0` | Bar background alpha (needs compositor) |
| `borderalpha` | `OPAQUE` | Window border alpha |
| `borderpx` | `0` | Window border size in px |
| `gappih` / `gappiv` | `15` | Inner horizontal / vertical gaps |
| `gappoh` / `gappov` | `15` | Outer horizontal / vertical gaps |
| `smartgaps` | `0` | Keep gaps with a single window |
| `vertpad` / `sidepad` | `15` | Bar vertical / horizontal padding |
| `showbar` / `topbar` | `1` / `1` | Show bar at the top |
| `mfact` / `nmaster` | `0.55` / `1` | Master area factor / count |
| `refreshrate` | `120` | Client move/resize refresh rate |
| `fonts` | JetBrainsMono Nerd Font 17, Noto Sans CJK JP 17, Noto Color Emoji 17 | Bar and menu fonts |
| `tags` | `一`..`九` | Nine tag labels |

- **Keybindings and rules:** edit [`../scripts/keybinds`](../scripts/keybinds) and [`../scripts/rules`](../scripts/rules); the format is documented at the top of each file. Validate with `python3 ../scripts/cheatsheet.py --check`.
- **Colors:** edit `../themes/current.h` (or the theme it includes) and rebuild dwm, st, dmenu, tabbed and slstatus.

## Patches

Patches are kept with provenance so every applied change stays traceable:

- Official patches in [`patches/`](patches/): `alpha`, `actualfullscreen`, `alwayscenter`, `attachaside`, `autostart`, `barpadding`, `hide_vacant_tags`, `status2d`, `status2d-barpadding`, `statuscmd`, `systray`, `vanitygaps` and `xrdb`.
- Adapted or local patches in [`patches-custom/`](patches-custom/): `dwm-alpha-6.8-adapted.diff`, `dwm-status2d-statuscmd-6.8.diff`, `dwm-systray-6.8-adapted.diff`, `dwm-fibonacci-gaps-6.8.diff`, `dwm-focusdir-movedir-6.8.diff`, `dwm-filekeys-6.8.diff`, `dwm-filerules-6.8.diff`, `dwm-floating-rulepos-6.8.diff`, `dwm-viewadjacenttags-6.8.diff`, `dwm-togglefullscr-6.8.diff`, `dwm-title-scheme-norm-6.8.diff` and theme/config fixes.

## Contributing

Edit `config.h` (and `config.def.h` when changing a template default), rebuild with `make`, and keep source changes in a matching `.diff` under `patches/` or `patches-custom/`. See the repo-wide [Contributing](../README.md#contributing) section and open changes against [funny-netizen/suckless](https://github.com/funny-netizen/suckless).

## License

MIT/X Consortium License — see [LICENSE](LICENSE). Repository-level licensing and attributions for the shared scripts and themes are described in the [root README](../README.md#license).
