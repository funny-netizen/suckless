# dmenu

Personal [dmenu](https://tools.suckless.org/dmenu/) 5.4 configuration for the `suckless` X11 desktop: a dynamic menu with fuzzy matching, highlighted matches, a floating padded bar, item numbers and mouse support, styled with the shared Tokyo Night palette.

[![License: MIT/X](https://img.shields.io/badge/license-MIT%2FX-blue?style=flat-square)](LICENSE)
[![Version](https://img.shields.io/badge/version-5.4-blue?style=flat-square)](config.mk)
[![Part of suckless desktop](https://img.shields.io/badge/part%20of-suckless%20desktop-blue?style=flat-square)](../README.md)

The upstream README is preserved as [`README`](README). This file documents the local configuration and applied patches.

## Features

- Fuzzy matching enabled by default (`fuzzy = 1`); pass `-F` to disable it.
- Case-insensitive matching by default; pass `-s` for case-sensitive matching.
- Fuzzy-match highlighting uses dedicated normal/selected highlight colors from the theme.
- Floating bar layout with 15 px horizontal and vertical padding (`barpadh` / `barpadv`); border and extra height are 0 by default.
- Item counter in the top-right corner (e.g. `3/42`) from the `numbers` patch.
- Mouse support: scroll wheel navigates, left click selects items, middle click pastes the selection, right click exits.
- Shared Tokyo Night colors via `../themes/current.h`; fonts: JetBrainsMono Nerd Font, Noto Sans CJK JP and Noto Color Emoji at size 17.
- `dmenu_run` + `dmenu_path` provide a cached list of executables from `$PATH`; `stest` is built alongside dmenu.

## Quickstart

Requires an X11 session, a C compiler, `make`, and development headers for Xlib, Xft, fontconfig and Xinerama (`-lX11 -lXinerama -lXft -lfontconfig -lm`).

Runtime dependencies:

- Fonts: **JetBrainsMono Nerd Font**, **Noto Sans CJK JP** and **Noto Color Emoji**.
- No runtime configuration file is required; palette and layout are compile-time settings in `config.h`. The menu reads items from stdin and prints the selection to stdout.

Build and install:

```sh
make
sudo make install
```

Expected: `dmenu` and `stest` are built; installation places `dmenu`, `dmenu_path`, `dmenu_run` and `stest` in `/usr/local/bin` with man pages.

Run the application launcher:

```sh
dmenu_run
```

Or pipe a custom list:

```sh
printf 'one\ntwo\nthree\n' | dmenu -p 'pick: '
```

The dwm keybinding `Super+d` runs `dmenu_run -m 0` (see [`../scripts/keybinds`](../scripts/keybinds)). The repository root [`../install.sh`](../install.sh) builds and installs dmenu with the other suckless tools.

## Usage

Input filters the list as you type. The selected item is printed to stdout on Return.

| Key / input | Action |
| --- | --- |
| Type | Narrow the list (fuzzy unless `-F` is given) |
| `Up` / `Down`, `Page Up` / `Page Down`, `Home` / `End` | Navigate items |
| `Tab` | Copy the selected item into the input field |
| `Return` | Confirm selection, print it and exit |
| `Ctrl+Return` | Confirm selection, print it and continue |
| `Shift+Return` | Confirm the typed text, print it and exit |
| `Escape` | Exit without selecting |
| `Ctrl+Left` / `Ctrl+Right` | Move cursor by word |
| `Ctrl+w` / `Alt+b` / `Alt+f` | Delete word left / move by word |
| `Ctrl+y` / `Ctrl+Y` | Paste primary selection / clipboard |
| Mouse wheel / click | Navigate and select items |
| Middle click | Paste selection |
| Right click | Exit with status 1 |

Common options (see [`dmenu.1`](dmenu.1) for the full list):

| Flag | Description |
| --- | --- |
| `-b` | Show at the bottom of the screen |
| `-F` | Disable fuzzy matching |
| `-s` | Match case sensitively |
| `-l lines` | Vertical list with the given number of lines |
| `-m monitor` | Show on the given monitor index |
| `-p prompt` | Prompt text to the left of the input |
| `-fn font` | Override the font |
| `-nb` / `-nf` | Normal background / foreground color |
| `-sb` / `-sf` | Selected background / foreground color |
| `-bo` | Border color (floating bar patch) |
| `-nhb` / `-nhf` | Normal highlight background / foreground |
| `-shb` / `-shf` | Selected highlight background / foreground |
| `-w windowid` | Embed into an existing window |
| `-v` | Print version and exit |

## Configuration

`config.h` is the active configuration; `config.def.h` is the template copied to `config.h` only when it is missing. Command-line flags override these settings. `config.mk` holds version `5.4`, paths and libraries. Includes `../themes/current.h` (currently `tokyonight-purple-dark.h`).

| Setting | Default | Description |
| --- | --- | --- |
| `topbar` | `1` | Place at the top (`-b` flips it) |
| `fuzzy` | `1` | Fuzzy matching (`-F` disables) |
| `barpadh` / `barpadv` | `15` / `15` | Floating bar horizontal / vertical padding |
| `barheight` | `0` | Extra bar height |
| `barborder` | `0` | Border width |
| `fonts` | JetBrainsMono Nerd Font 17, Noto Sans CJK JP 17, Noto Color Emoji 17 | Font set |
| `prompt` | `NULL` | Default prompt |
| `lines` | `0` | Horizontal menu (`-l` switches to vertical) |
| `worddelimiters` | `" "` | Characters treated as word boundaries |
| `colors[]` | theme `C_*` colors | Normal, selected, highlighted, outline and border schemes |

Themes are shared through `../themes/current.h`; rebuild dmenu after changing the palette.

## Patches

- Official patches in [`patches/`](patches/): `caseinsensitive`, `floatingbar`, `fuzzyhighlight`, `fuzzymatch`, `mousesupport` and `numbers`.
- Local adaptations in [`patches-custom/`](patches-custom/): `dmenu-5.4-adapted.diff` (merged patch set) and `dmenu-config-custom.diff` (theme, fonts and floating bar configuration).

## Contributing

Edit `config.h` (keep `config.def.h` in sync for template defaults), rebuild with `make`, and store source changes as diffs in `patches/` or `patches-custom/`. See the repo-wide [Contributing](../README.md#contributing) section and open changes against [funny-netizen/suckless](https://github.com/funny-netizen/suckless).

## License

MIT/X Consortium License — see [LICENSE](LICENSE). Repository-level licensing and attributions for shared scripts and themes are described in the [root README](../README.md#license).
