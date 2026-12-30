# tabbed

Personal [tabbed](https://tools.suckless.org/tabbed/) 0.9 configuration for the `suckless` X11 desktop: a lightweight XEmbed tab container used with `st`, styled with the shared Tokyo Night palette, tab numbers, drag reordering and cwd inheritance.

[![License: MIT/X](https://img.shields.io/badge/license-MIT%2FX-blue?style=flat-square)](LICENSE)
[![Version](https://img.shields.io/badge/version-0.9-blue?style=flat-square)](Makefile)
[![Part of suckless desktop](https://img.shields.io/badge/part%20of-suckless%20desktop-blue?style=flat-square)](../README.md)

The upstream README is preserved as [`README`](README). This file documents the local configuration and applied patches.

## Features

- XEmbed container that adds tabs to XEmbed-capable clients, primarily `st`; runs `tabbed -c -n st st -w` from dwm (`Super+Ctrl+Return`).
- Tab bar auto-hides when only one client is open (the `autohide` patch) and uses a 4 px separator between tabs.
- Each tab label is prefixed with its number (`1: title`, `2: title`, ...) via the `clientnumber` patch.
- New tabs inherit the focused tab's working directory (the `cwd` patch reads `/proc/<pid>/cwd`).
- Tabs can be reordered by dragging with the left mouse button (the `drag` patch); `Ctrl+1..9` and `Ctrl+0` clamp to the last tab (`move-clamped`).
- Tokyo Night colors via `../themes/current.h`; JetBrainsMono Nerd Font size 17; `newposition = -1` appends new tabs at the right.
- Builds both `tabbed` and the small `xembed` helper.

## Quickstart

Requires an X11 session, a C compiler, `make`, and development headers for Xlib, Xft, fontconfig and FreeType (flags are in [`Makefile`](Makefile); tabbed has no `config.mk`).

Runtime dependencies:

- Fonts: **JetBrainsMono Nerd Font**.
- An XEmbed client such as `st` (from this repo) for the default keybindings.
- `dmenu` for the `Ctrl+grave` tab picker.

Build and install:

```sh
make
sudo make install
```

Expected: `tabbed` and `xembed` are built, installed to `/usr/local/bin` with `tabbed.1` and `xembed.1`; the upstream `README` is installed as documentation (this `README.md` documents the local configuration).

Launch a terminal with tabs:

```sh
tabbed -c -n st st -w
```

`-c` closes tabbed when the last tab is closed, `-n st` sets the window class to `st` (so dwm rules apply), and `st -w` embeds st into tabbed's window id. The dwm keybinding `Super+Ctrl+Return` runs this command. The root [`../install.sh`](../install.sh) builds and installs tabbed with the other suckless tools.

## Usage

`MODKEY` is Control (`ControlMask`).

| Shortcut | Action |
| --- | --- |
| `Ctrl+Shift+Return`, `Ctrl+Shift+T` | Open a new tab (inherits focused tab cwd) |
| `Ctrl+Shift+W`, `Ctrl+q` | Close the active tab (closes tabbed on the last tab) |
| `Ctrl+Shift+Right` / `Ctrl+Shift+Left` | Next / previous tab (cycles) |
| `Ctrl+Shift+l` / `Ctrl+Shift+h` | Rotate tabs forward / backward |
| `Ctrl+Shift+j` / `Ctrl+Shift+k` | Move active tab left / right |
| `Ctrl+1..9`, `Ctrl+0` | Select tab 1..10 |
| `Ctrl+u` | Focus the next urgent tab |
| `Ctrl+Shift+u` | Toggle the urgent-tab switch |
| `Ctrl+grave` | Pick a tab with dmenu |
| `F11` | Toggle fullscreen |

Mouse on the tab bar: left click focuses a tab, middle click focuses and closes it, scroll wheel rotates tabs, and left-drag reorders tabs.

Common options (see [`tabbed.1`](tabbed.1) for the full list):

| Flag | Description |
| --- | --- |
| `-c` | Close tabbed when the last tab is closed |
| `-f` | Respawn the command when the last tab is closed |
| `-d` | Detach and print the XID to stdout |
| `-k` | Close the focused client on `WM_DELETE_WINDOW` |
| `-n name` | Set `WM_CLASS` |
| `-p pos` | Start new tabs at absolute or relative (`s+N`) position |
| `-r narg` | Replace the nth argument with the window id |
| `-s` | Disable automatic command spawning |
| `-o`, `-O`, `-t`, `-T`, `-u`, `-U` | Override normal/selected/urgent colors |
| `-v` | Print version to stderr and exit |

## Configuration

`config.h` is the active configuration; `config.def.h` is the template copied to `config.h` only when it is missing. Rebuild after edits. Includes `../themes/current.h` (currently `tokyonight-purple-dark.h`). `config.mk` does not exist; version, paths and flags live in [`Makefile`](Makefile).

| Setting | Value | Description |
| --- | --- | --- |
| `MODKEY` | `ControlMask` | Modifier for `keys[]` |
| `font` | `JetBrainsMono Nerd Font:size=17` | Tab bar font |
| `normbgcolor` / `normfgcolor` | `C_BG_ALT` / `C_FG_DIM` | Normal tab colors |
| `selbgcolor` / `selfgcolor` | `C_BLUE` / `C_BG` | Selected tab colors |
| `urgbgcolor` / `urgfgcolor` | `C_BG` / `C_RED` | Urgent tab colors |
| `tabwidth` | `200` | Tab width in px |
| `separator` | `4` | Gap between tabs in px |
| `before` / `after` / `titletrim` | `"<"` / `">"` / `"..."` | Overflow indicators and trim text |
| `foreground` | `True` | Focus new tabs automatically |
| `urgentswitch` | `False` | Do not auto-switch on urgency |
| `newposition` | `-1` | Append new tabs at the end |
| `npisrelative` | `False` | Treat `newposition` as absolute |

## Patches

- Official patches in [`patches/`](patches/): `autohide`, `clientnumber`, `cwd`, `drag`, `move-clamped` and `separator`.
- Local configuration patch in [`patches-custom/`](patches-custom/): `tabbed-config-custom.diff` (theme colors and font, added `Ctrl+Shift+T`, `Ctrl+Shift+W`, `Ctrl+Shift+Left`/`Right`, separator and append-at-end defaults).

## Contributing

Edit `config.h` (keep `config.def.h` in sync when changing template defaults), rebuild with `make`, and store source changes as diffs in `patches/` or `patches-custom/`. See the repo-wide [Contributing](../README.md#contributing) section and open changes against [funny-netizen/suckless](https://github.com/funny-netizen/suckless).

## License

MIT/X Consortium License — see [LICENSE](LICENSE). Repository-level licensing and attributions for shared scripts and themes are described in the [root README](../README.md#license).
