# st

Personal [st](https://st.suckless.org/) 0.9.3 terminal configuration for the `suckless` X11 desktop: Tokyo Night colors, 0.8 background alpha, scrollback with reflow, HarfBuzz ligatures, box-drawing support and the Kitty graphics protocol.

[![License: MIT/X](https://img.shields.io/badge/license-MIT%2FX-blue?style=flat-square)](LICENSE)
[![Version](https://img.shields.io/badge/version-0.9.3-blue?style=flat-square)](config.mk)
[![Part of suckless desktop](https://img.shields.io/badge/part%20of-suckless%20desktop-blue?style=flat-square)](../README.md)

The upstream README is preserved as [`README`](README). This file documents the local configuration and applied patches.

## Features

- Tokyo Night palette from `../themes/current.h`; font JetBrainsMono Nerd Font size 19, 0 px border, 80x24 default geometry.
- Background transparency with `alpha = 0.8`; requires a compositing manager such as the repo's [picom config](../picom/picom.conf).
- Scrollback buffer with reflow: `scrollback_lines = 1000`; `Shift+PageUp`/`Shift+PageDown` page through history, `Shift+Home`/`Shift+End` jump to start/end.
- HarfBuzz shaping with JetBrainsMono `calt`/`liga` ligatures ([`hb.c`](hb.c)); box-drawing/block glyphs via boxdraw (`boxdraw = 1`, bold `1`, braille `0`).
- Kitty graphics protocol support ([`graphics.c`](graphics.c)) and the [`icat-mini.sh`](icat-mini.sh) helper for displaying images in the terminal.
- Anysize alignment (50% horizontal/vertical), lesscases cursor shapes (`0` block, `1` underline, `2` bar, `3` snowman), blinking cursor fix and bold-is-not-bright.
- Word-delete mapping: `Ctrl+Backspace` sends `\033\177`; `Shift+Enter` sends a newline; `Ctrl+Shift+=`/`-`/`0` zoom in/out/reset.
- `TERMMOD` is `Ctrl+Shift`.

## Quickstart

Requires an X11 session, a C compiler, `make`, `pkg-config`, and development packages for Xlib, Xft, XRender, fontconfig, freetype2, HarfBuzz, imlib2 and zlib. The `install` target also needs `tic` (ncurses) for terminfo.

Runtime dependencies:

- Fonts: **JetBrainsMono Nerd Font**.
- A compositor (`picom`) for the alpha channel.
- `feh` only for the `Ctrl+Shift+Right click` image preview helper.

Build and install:

```sh
make
sudo make install
```

Expected: `st` is built at version 0.9.3 from the sources listed in [`Makefile`](Makefile), installed to `/usr/local/bin/st`, and `tic -sx st.info` installs the `st-256color` terminfo entry. Verify with:

```sh
infocmp st-256color >/dev/null && echo ok
```

Run a shell or a command:

```sh
st
st -e htop
```

If you install without `make install`, compile the terminfo entry manually with `tic -sx st.info`. The dwm keybindings launch `st` (`Super+Shift+Return`) and `tabbed -c -n st st -w` (`Super+Ctrl+Return`). The root [`../install.sh`](../install.sh) builds and installs st with the other suckless tools.

## Usage

| Shortcut | Action |
| --- | --- |
| `Ctrl+Shift+C` | Copy selection to clipboard |
| `Ctrl+Shift+V` | Paste clipboard |
| `Ctrl+Shift+Y`, `Shift+Insert` | Paste primary selection |
| `Middle click` | Paste primary selection |
| `Ctrl+Shift+=` / `Ctrl+Shift+-` | Zoom in / out |
| `Ctrl+Shift+0` | Reset zoom |
| `Shift+PageUp` / `Shift+PageDown` | Scrollback page up / down |
| `Shift+Home` / `Shift+End` | Scrollback start / end |
| `Ctrl+Backspace` / `Alt+Backspace` | Delete previous word |
| `Shift+Enter` | Insert newline instead of submitting |
| `Ctrl+Print` | Toggle printing to the `-o` file |
| `Shift+Print` / `Print` | Print full screen / selection |
| `Ctrl+Shift+Button3` | Preview image under cursor with `feh` |
| `Ctrl+Shift+Button2` | Show image info |
| `Ctrl+Shift+F1`, `F6`, `F7`, `F8` | Graphics debug / dump state / unload images / toggle images |

Display an image with the kitty graphics protocol helper:

```sh
./icat-mini.sh image.png
./icat-mini.sh --cols 40 --rows 20 image.png
```

See [`icat-mini.sh`](icat-mini.sh) `-h` output and [`st.1`](st.1) for all options.

## Configuration

`config.h` is the active configuration; `config.def.h` is the template copied to `config.h` only when it is missing. Rebuild after edits. Includes `../themes/current.h` (currently `tokyonight-purple-dark.h`). `config.mk` holds version `0.9.3`, paths, pkg-config flags and required libraries.

| Setting | Value | Description |
| --- | --- | --- |
| `font` | `JetBrainsMono Nerd Font:size=19` | Terminal font |
| `borderpx` | `0` | Window border in px |
| `alpha` | `0.8` | Background opacity (needs compositor) |
| `blinktimeout` | `800` | Cursor blink interval in ms |
| `cursorshape` | `0` | `0` block, `1` underline, `2` bar, `3` snowman |
| `scrollback_lines` | `1000` | Scrollback capacity in lines |
| `boxdraw` / `boxdraw_bold` / `boxdraw_braille` | `1` / `1` / `0` | Box-drawing glyph rendering |
| `anysize_halign` / `anysize_valign` | `50` / `50` | Content alignment percentages |
| `cols` / `rows` | `80` / `24` | Default window size |
| `tabspaces` | `8` | Tab width; keep in sync with `st.info` |
| `termname` | `st-256color` | Default `TERM` |
| `bellvolume` | `0` | Bell volume (-100..100, 0 disables) |
| `minlatency` / `maxlatency` | `2` / `33` | Draw latency range in ms |
| `MODKEY` / `TERMMOD` | `Mod1Mask` / `Ctrl+Shift` | Internal shortcut modifiers |

Graphics limits (`graphics_*`) are documented inline in `config.h`; the image cache uses `/tmp/st-images-XXXXXX` by default.

## Patches

- Official patches in [`patches/`](patches/): `alpha`, `anysize`, `bold-is-not-bright`, `boxdraw_v2`, `kitty-graphics` (Kitty graphics protocol) and `lesscases`.
- Local patches in [`patches-custom/`](patches-custom/): `st-scrollback-reflow-standalone-0.9.3.diff`, `st-hb-ligatures-features.diff`, `st-ligatures-boxdraw-20251007-0.9.3.diff`, `st-blinking-cursor-fix.diff`, `st-ctrl-word-delete-20261205.diff`, `st-border0-config.diff`, `st-config-custom.diff` and `st-theme-current-config.diff`.

## Contributing

Edit `config.h` (keep `config.def.h` in sync when changing template defaults), rebuild with `make`, and store source changes as diffs in `patches/` or `patches-custom/`. See the repo-wide [Contributing](../README.md#contributing) section and open changes against [funny-netizen/suckless](https://github.com/funny-netizen/suckless).

## License

MIT/X Consortium License — see [LICENSE](LICENSE). Repository-level licensing and attributions for shared scripts, themes and contributed patches are described in the [root README](../README.md#license).
