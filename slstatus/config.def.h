/* See LICENSE file for copyright and license details. */
/* Derived from ~/dotfiles/dwm/.config/suckless/slstatus/config.h (reference only). */

#include "../themes/current.h"

/* interval between updates (in ms) */
const unsigned int interval = 1000;

/* text to show if no value can be retrieved */
static const char unknown_str[] = "n/a";

/* maximum output string length */
#define MAXLEN 2048

/* Colored, clickable statusbar: requires dwm status2d + statuscmd (installed).
 * Marker numbers 1..8 map to SIGRTMIN+1..8; actions live in scripts/statusclick. */
static const struct arg args[] = {
	/* function    format                                                    argument */
	{ cpu_perc,    "^c" C_PURPLE "^\003CPU %s%%\003 ", NULL },
	{ ram_perc,    "^c" C_BLUE "^\004MEM %s%%\004 ^c" C_COMMENT "^│ ", NULL },
	{ run_command, "%s", "exec \"${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/slstatus-monitor.sh\"" },
	{ run_command, "^c" C_YELLOW "^\001%s\001 ^c" C_COMMENT "^│ ",
		"exec \"${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/slstatus-volume.sh\"" },
	{ datetime,    "^c" C_FG_DIM "^\007📅 %s\007 ", "%a, %-d" },
	{ datetime,    "^c" C_FG "^\010🕐 %s\010 ^c" C_COMMENT "^│ ", "%-l:%M %p" },
	{ run_command, "\002%s\002",
		"exec \"${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/slstatus-network.sh\"" },
};

/* Plain fallback (activate if status2d/statuscmd are removed from dwm):
static const struct arg args[] = {
	{ cpu_perc,    "CPU %s%% ",          NULL },
	{ ram_perc,    "MEM %s%% │ ",        NULL },
	{ run_command, "VOL %s%% │ ",
		"pactl get-sink-volume @DEFAULT_SINK@ | grep -Po '[0-9]{1,3}(?=%)' | head -1" },
	{ datetime,    "📅 %s ",              "%a, %-d" },
	{ datetime,    "🕐 %s",               "%-l:%M %p" },
};
*/
