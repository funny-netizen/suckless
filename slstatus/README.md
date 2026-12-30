# slstatus

Personal [slstatus](https://tools.suckless.org/slstatus/) 1.1 configuration for the `suckless` X11 desktop: a status monitor that feeds dwm's bar with CPU, memory, GPU/VRAM, volume, date, clock and network sections, using status2d colors and clickable statuscmd markers.

[![License: ISC](https://img.shields.io/badge/license-ISC-blue?style=flat-square)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.1-blue?style=flat-square)](config.mk)
[![Part of suckless desktop](https://img.shields.io/badge/part%20of-suckless%20desktop-blue?style=flat-square)](../README.md)

The upstream README is preserved as [`README`](README). This file documents the local configuration, scripts and patches.

## Features

- Modules in the default bar: CPU %, MEM %, GPU/VRAM, volume, date, clock and network icon; updates every 1000 ms.
- status2d color markup (`^c#RRGGBB^...^c`) and statuscmd section markers (`\001`..`\010`) for dwm's clickable status bar.
- Click actions are runtime data: [`../scripts/statusclick`](../scripts/statusclick) maps `section|button|command` and is read on each click, so click behavior can change without recompiling.
- Signal handling for statuscmd: dwm sends `SIGRTMIN+N` with the mouse button as `si_value`; `slstatus` runs the matching command in a background shell.
- `SIGCHLD` is reset to default so `run_command` (`popen`) works when launched by dwm, which ignores `SIGCHLD`.
- Battery, thermal, disk, WiFi and other upstream components remain available in `components/` for use in `config.h`.
- Shared Tokyo Night colors via `../themes/current.h`.

## Quickstart

Requires an X11 session, a C compiler, `make` and Xlib headers (`-lX11`, paths in [`config.mk`](config.mk)).

Runtime requirements for the default configuration:

- dwm with the `status2d` and `statuscmd` patches (this repo).
- The repository available at `~/.config/suckless` (or `$XDG_CONFIG_HOME/suckless`, created by `../install.sh`), which provides `scripts/statusclick` and the helper scripts.
- `pactl` (libpulse) for volume, `ip` (iproute2) and `awk` for network, `cal` for the calendar popup, `watch` for the clock popup.
- `nvidia-smi` for GPU/VRAM (optional; section is skipped when unavailable).
- `st` (or `kitty` fallback) for floating popups; `pavucontrol-qt` or `pavucontrol`, `htop`, `nvtop` and `notify-send` for click actions.

Build and install:

```sh
make
sudo make install
```

Expected: `slstatus` is built at version 1.1 and installed to `/usr/local/bin/slstatus` with `slstatus.1`.

Run once to stdout for a quick check:

```sh
slstatus -s -1
```

Expected: one status line printed to stdout containing the configured sections. Under dwm, `slstatus` is started by [`../scripts/autostart.sh`](../scripts/autostart.sh); the root [`../install.sh`](../install.sh) builds and installs it with the other suckless tools.

## Usage

`slstatus` writes the status string to the root window's `WM_NAME` by default (`dwm` reads it), or to stdout with `-s`.

| Flag | Description |
| --- | --- |
| `-s` | Write to stdout instead of `WM_NAME` |
| `-1` | Write once and exit (combine with `-s` for a quick check) |
| `-v` | Print version to stderr and exit |

`SIGUSR1` triggers an instant redraw; `SIGINT` and `SIGTERM` stop the process.

### Default sections and clicks

Section numbers match `\001`..`\010` markers in [`config.h`](config.h) and entries in [`../scripts/statusclick`](../scripts/statusclick):

| Section | Display | Module | Left click |
| --- | --- | --- | --- |
| 1 | Volume icon / percentage | [`../scripts/slstatus-volume.sh`](../scripts/slstatus-volume.sh) | Open `pavucontrol-qt` (fallback `pavucontrol`) |
| 2 | Network icon | [`../scripts/slstatus-network.sh`](../scripts/slstatus-network.sh) | Open NetworkManager GUI, or floating `st` network summary |
| 3-4 | CPU % / MEM % | native `cpu_perc`, `ram_perc` | Open `htop` in a floating `st` window |
| 5-6 | GPU % / VRAM % | [`../scripts/slstatus-monitor.sh`](../scripts/slstatus-monitor.sh) | Open `nvtop` in a floating `st` window |
| 7 | Date (`📅 %a, %-d`) | native `datetime` | Open a `cal` popup in a floating `st` window |
| 8 | Clock (`🕐 %-l:%M %p`) | native `datetime` | Open a live clock popup in a floating `st` window |

Click actions file format:

```text
# section|button|shell command
1|1|"${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/slstatus-volume.sh" click
```

`button` is `1` = left, `2` = middle, `3` = right. Omit a line to disable that click; if the file is absent, clicks are ignored.

The popup scripts support dry-run environment variables that print the command they would run: `PAVUCONTROL_CLICK_DRY_RUN=1`, `NETWORK_CLICK_DRY_RUN=1`, `MONITOR_CLICK_DRY_RUN=1`, `CAL_CLICK_DRY_RUN=1` and `CLOCK_CLICK_DRY_RUN=1`.

## Configuration

`config.h` is the active configuration; `config.def.h` is the template copied to `config.h` only when it is missing. Rebuild after editing. Includes `../themes/current.h` (currently `tokyonight-purple-dark.h`). `config.mk` holds version `1.1`, paths and compiler flags.

| Setting | Value | Description |
| --- | --- | --- |
| `interval` | `1000` | Refresh interval in ms |
| `unknown_str` | `"n/a"` | Text shown when a module fails |
| `MAXLEN` | `2048` | Maximum status string length |
| `args[]` | 7 entries | Module function, format string and argument |

The active `args[]` entries, in order: `cpu_perc`, `ram_perc`, `run_command` (monitor script), `run_command` (volume script), `datetime` (date), `datetime` (clock), `run_command` (network script). A commented plain-text fallback is included in `config.h` for use without status2d/statuscmd.

Reload without recompiling:

- `config.h` changes require `make` and a restart of `slstatus`.
- Click actions in `../scripts/statusclick` and the helper scripts can be edited and used immediately.

## Patches

All local changes are in [`patches-custom/`](patches-custom/): `slstatus-statuscmd-6.8.diff`, `slstatus-statusclick-script-6.8.diff`, `slstatus-clock-click-6.8.diff`, `slstatus-sigchld-6.8.diff`, `slstatus-xdg-config-path-6.8.diff`, `slstatus-theme-current-config.diff` and `slstatus-config-reference.diff`.

## Contributing

Edit `config.h` (keep `config.def.h` in sync when changing defaults), rebuild with `make`, and store source changes as diffs in `patches-custom/`. See the repo-wide [Contributing](../README.md#contributing) section and open changes against [funny-netizen/suckless](https://github.com/funny-netizen/suckless).

## License

ISC License — see [LICENSE](LICENSE). Repository-level licensing and attributions for shared scripts and themes are described in the [root README](../README.md#license).
