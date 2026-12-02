/* See LICENSE file for copyright and license details. */
/* Default settings; can be overriden by command line. */
#include "../themes/current.h"

static int topbar = 1;                      /* -b  option; if 0, dmenu appears at bottom     */
static int fuzzy  = 1;                      /* -F  option; if 0, dmenu doesn't use fuzzy matching */

/* floatingbar patch configuration */
static unsigned int barpadh = 15;           /* Horizontal padding () */
static unsigned int barpadv = 15;           /* Vertical padding () */
static unsigned int barheight = 0;          /* Tinggi tambahan untuk bar */
static unsigned int barborder = 0;          /* border */

/* -fn option overrides fonts[0]; default X11 font or font set */
static const char *fonts[] = {
	"JetBrainsMono Nerd Font:size=17",
	"Noto Sans CJK JP:size=17",
	"Noto Color Emoji:size=17"
};
static const char *prompt      = NULL;      /* -p  option; prompt to the left of input field */
// static const char *colors[SchemeLast][2] = {
// 	/*     fg         bg       */
// 	[SchemeNorm] = { "#bbbbbb", "#222222" },
// 	[SchemeSel] = { "#eeeeee", "#005577" },
// 	[SchemeSelHighlight] = { "#ffc978", "#005577" },
// 	[SchemeNormHighlight] = { "#ffc978", "#222222" },
// 	[SchemeOut] = { "#000000", "#00ffff" },
// 	[SchemeBorder] = { "#005577", "#005577" },
// };

static const char *colors[SchemeLast][2] = {
	/*                      fg         bg       */
	[SchemeNorm]          = { C_FG_DIM,  C_BG     },
	[SchemeSel]           = { C_FG,      C_BORDER },
	[SchemeNormHighlight] = { C_ORANGE,  C_BG     },
	[SchemeSelHighlight]  = { C_ORANGE,  C_BORDER },
	[SchemeOut]           = { C_BG,      C_TEAL   },
	[SchemeBorder]        = { C_BLUE,    C_BLUE   },
};

/* -l option; if nonzero, dmenu uses vertical list with given number of lines */
static unsigned int lines      = 0;

/*
 * Characters not considered part of a word while deleting words
 * for example: " /?\"&[]"
 */
static const char worddelimiters[] = " ";
