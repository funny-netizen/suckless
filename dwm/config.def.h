/* See LICENSE file for copyright and license details. */
#include <X11/XF86keysym.h>
#include "../themes/current.h"

/* appearance */
static const unsigned int borderpx  = 0;        /* border pixel of windows */
static const unsigned int snap      = 32;       /* snap pixel */

/* barpadding */
static const int vertpad = 15;   /* vertical padding of bar */
static const int sidepad = 15;   /* horizontal padding of bar */

/* vanitygaps configuration */
static const unsigned int gappih    = 15;       /* horiz inner gap between windows */
static const unsigned int gappiv    = 15;       /* vert inner gap between windows */
static const unsigned int gappoh    = 15;       /* horiz outer gap between windows and screen edge */
static const unsigned int gappov    = 15;       /* vert outer gap between windows and screen edge */
static       int smartgaps          = 0;        /* 1 means no outer gap when there is only one window */
/* vanitygaps configuration */

/* systray configuration */
static const unsigned int systraypinning = 0;   /* 0: tray ikut monitor aktif, N: pin ke monitor N */
static const unsigned int systrayonleft = 0;    /* 0: tray di kanan status, 1: di kiri */
static const unsigned int systrayspacing = 2;   /* jarak antar ikon */
static const int systraypinningfailfirst = 1;   /* 1: kalau gagal, pakai monitor pertama */
static const int showsystray = 1;               /* 0: sembunyikan tray */
static const unsigned int systraygap = 15;      /* jarak antara bar dan systray */
/* systray configuration */

/* appearance */
static const int showbar            = 1;        /* 0 means no bar */
static const int topbar             = 1;        /* 0 means bottom bar */
static const char *fonts[]          = {
    "JetBrainsMono Nerd Font:size=17",
    "Noto Sans CJK JP:size=17",
    "Noto Color Emoji:size=17"
};
// static const char dmenufont[]       = "JetBrainsMono Nerd Font:size=17";
// static const char col_gray1[]       = "#222222";
// static const char col_gray2[]       = "#444444";
// static const char col_gray3[]       = "#bbbbbb";
// static const char col_gray4[]       = "#eeeeee";
// static const char col_cyan[]        = "#005577";
// static const char *colors[][3]      = {
// 	/*               fg         bg         border   */
// 	[SchemeNorm] = { col_gray3, col_gray1, col_gray2 },
// 	[SchemeSel]  = { col_gray4, col_cyan,  col_cyan  },
// };

static const char *colors[][3]      = {
	/*               fg         bg         border   */
	[SchemeNorm] = { C_FG_DIM,  C_BG,      C_BORDER },
	[SchemeSel]  = { C_BLUE,    C_BORDER,  C_BLUE   }, /* tag terpilih: aksen tema */
};

/* tagging */
// static const char *tags[] = { "1", "2", "3", "4", "5", "6", "7", "8", "9" };
static const char *tags[] = { "一", "二", "三", "四", "五", "六", "七", "八", "九" };

static const Rule rules[] = {
	/* xprop(1):
	 *	WM_CLASS(STRING) = instance, class
	 *	WM_NAME(STRING) = title
	 *
	 * Mirrors ~/.config/i3/rules.conf. dwm matches class/instance/title
	 * with case-sensitive strstr(), so where i3 used (?i) both spellings
	 * are listed. i3 workspace 10 has no matching dwm tag: OBS goes to
	 * tag 9 (1 << 8) as requested. applyrules() already switches view to
	 * the assigned tag, covering i3's "for_window ... focus". i3's
	 * "move position center" and GtkFileChooserDialog resize have no
	 * dwm rule equivalent.
	 */
	/* class          instance    title       tags mask     isfloating   monitor  rightgap topgap (0 = centered) */
	/* floating windows */
	{ "Yad",          NULL,       NULL,       0,            1,           -1 },
	{ "mpv",          NULL,       NULL,       0,            1,           -1 },
	{ "Viewnior",     NULL,       NULL,       0,            1,           -1 },
	{ "feh",          NULL,       NULL,       0,            1,           -1 },
	{ "Xarchiver",    NULL,       NULL,       0,            1,           -1 },
	{ "Prism",        NULL,       NULL,       0,            1,           -1 },
	{ "galculator",   NULL,       NULL,       0,            1,           -1 },
	{ "Galculator",   NULL,       NULL,       0,            1,           -1 },
	{ "pavucontrol",  NULL,       NULL,       0,            1,           -1 },
	{ "network-info", NULL,       NULL,       0,            1,           -1, 15, 15 }, /* terminal info network dari klik statusbar: pojok kanan atas */
	{ NULL,           "network-info", NULL,   0,            1,           -1, 15, 15 },
	{ "htop",         NULL,       NULL,       0,            1,           -1 }, /* monitor dari klik CPU/MEM statusbar (st) */
	{ "nvtop",        NULL,       NULL,       0,            1,           -1 }, /* monitor dari klik GPU/VRAM statusbar (st) */
	{ "calendar",     NULL,       NULL,       0,            1,           -1, 15, 15 }, /* cal dari klik tanggal statusbar: pojok kanan atas */
	{ NULL,           "calendar", NULL,       0,            1,           -1, 15, 15 },
	{ "qt5ct",        NULL,       NULL,       0,            1,           -1 },
	{ "qt6ct",        NULL,       NULL,       0,            1,           -1 },
	{ "Kvantum Manager", NULL,    NULL,       0,            1,           -1 },
	{ "Lxtask",       NULL,       NULL,       0,            1,           -1 },
	{ "Arandr",       NULL,       NULL,       0,            1,           -1 },
	{ "Lxappearance", NULL,       NULL,       0,            1,           -1 },
	{ "Nwg-look",     NULL,       NULL,       0,            1,           -1 },
	{ "GParted",      NULL,       NULL,       0,            1,           -1 },
	{ "Timeshift-gtk", NULL,      NULL,       0,            1,           -1 },
	{ "keepassxc",    NULL,       NULL,       0,            1,           -1 },
	{ "Simple-scan",  NULL,       NULL,       0,            1,           -1 },
	{ "Xfburn",       NULL,       NULL,       0,            1,           -1 },
	{ "alsamixer",    NULL,       NULL,       0,            1,           -1 },
	{ "System-config-printer.py", NULL, NULL, 0,            1,           -1 },

	/* tag assignments (1..9) */
	{ "kitty",        NULL,       NULL,       1 << 0,       0,           -1 },
	{ "st-256color",  NULL,       NULL,       1 << 0,       0,           -1 },
	{ "firefox",      NULL,       NULL,       1 << 1,       0,           -1 },
	{ "Firefox",      NULL,       NULL,       1 << 1,       0,           -1 },
	{ "firedragon",   NULL,       NULL,       1 << 1,       0,           -1 },
	{ "Firedragon",   NULL,       NULL,       1 << 1,       0,           -1 },
	{ "helium",       NULL,       NULL,       1 << 1,       0,           -1 },
	{ "Helium",       NULL,       NULL,       1 << 1,       0,           -1 },
	{ "librewolf",    NULL,       NULL,       1 << 1,       0,           -1 },
	{ "LibreWolf",    NULL,       NULL,       1 << 1,       0,           -1 },
	{ "Thunar",       NULL,       NULL,       1 << 2,       0,           -1 },
	{ "thunderbird",  NULL,       NULL,       1 << 3,       0,           -1 },
	{ "Thunderbird",  NULL,       NULL,       1 << 3,       0,           -1 },
	{ "geany",        NULL,       NULL,       1 << 3,       0,           -1 },
	{ "Geany",        NULL,       NULL,       1 << 3,       0,           -1 },
	{ "onlyoffice",   NULL,       NULL,       1 << 3,       0,           -1 },
	{ "Onlyoffice",   NULL,       NULL,       1 << 3,       0,           -1 },
	{ "ai.storyteller.wordcraft", NULL, NULL, 1 << 3,       0,           -1 },
	{ "TelegramDesktop", NULL,    NULL,       1 << 4,       0,           -1 },
	{ "spartanport",  NULL,       NULL,       1 << 5,       0,           -1 },
	{ "bbport_launcher.py", NULL, NULL,       1 << 5,       0,           -1 },
	{ "Cemu",         NULL,       NULL,       1 << 5,       0,           -1 },
	{ "Ryujinx",      NULL,       NULL,       1 << 5,       0,           -1 },
	{ "steam",        NULL,       NULL,       1 << 6,       0,           -1 },
	{ "Steam",        NULL,       NULL,       1 << 6,       0,           -1 },
	{ "epicgameslauncher", NULL,  NULL,       1 << 6,       0,           -1 },
	{ "EpicGamesLauncher", NULL,  NULL,       1 << 6,       0,           -1 },
	{ "net.lutris.Lutris", NULL,  NULL,       1 << 6,       0,           -1 },
	{ "heroic",       NULL,       NULL,       1 << 6,       0,           -1 },
	{ "Heroic",       NULL,       NULL,       1 << 6,       0,           -1 },
	{ "SubtitleEdit", NULL,       NULL,       1 << 7,       0,           -1 },
	{ "md.obsidian.Obsidian", NULL, NULL,     1 << 8,       0,           -1 },
	{ "lm studio",    NULL,       NULL,       1 << 8,       0,           -1 },
	{ "LM Studio",    NULL,       NULL,       1 << 8,       0,           -1 },
	{ "ai.elementlabs.bionic", NULL, NULL,    1 << 8,       0,           -1 },
	{ "Strata-desktop", NULL,     NULL,       1 << 8,       0,           -1 },
	{ "ai.opencode.desktop", NULL, NULL,      1 << 8,       0,           -1 },
	/* OBS: tag 9. Title guard keeps the short class "obs" from
	 * matching unrelated windows such as Obsidian. */
	{ "obs",          NULL,       "OBS",      1 << 8,       0,           -1 },
};

/* layout(s) */
static const float mfact     = 0.55; /* factor of master area size [0.05..0.95] */
static const int nmaster     = 1;    /* number of clients in master area */
static const int resizehints = 1;    /* 1 means respect size hints in tiled resizals */
static const int lockfullscreen = 1; /* 1 will force focus on the fullscreen window */
static const int refreshrate = 120;  /* refresh rate (per second) for client move/resize */

#define FORCE_VSPLIT 1  /* nrowgrid layout: force two clients to always split vertically */
#include "vanitygaps.c"

static const Layout layouts[] = {
	/* symbol     arrange function */
	{ "",        tile },      /* tiling layout - default */
	{ "󰑥",        dwindle },   /* grid-like tiling */
	{ "󰑧",        spiral },    /* fibonacci spiral layout */
	{ "󰖲",        NULL },      /* floating mode */
	{ "󰖯",        monocle },   /* single window */
};

/* cycle layout */
static void
cyclelayout(const Arg *arg)
{
	int i = selmon->lt[selmon->sellt] - layouts;
	i = (i + arg->i + LENGTH(layouts)) % LENGTH(layouts);
	setlayout(&((Arg){ .v = &layouts[i] }));
}

/* tag selected window and follow it to the target tag */
static void
tagview(const Arg *arg)
{
	tag(arg);
	view(arg);
}

/* key definitions */
#define MODKEY Mod4Mask
#define TAGKEYS(KEY,TAG) \
	{ MODKEY,                       KEY,      view,           {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask,           KEY,      toggleview,     {.ui = 1 << TAG} }, \
	{ MODKEY|ShiftMask,             KEY,      tagview,        {.ui = 1 << TAG} }, \
	{ MODKEY|ControlMask|ShiftMask, KEY,      toggletag,      {.ui = 1 << TAG} },

/* helper for spawning shell commands in the pre dwm-5.0 fashion */
#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }

#define STATUSBAR "slstatus"

/* commands */
static char dmenumon[8]; /* component of dmenucmd, manipulated in spawn() */
// static const char *dmenucmd[] = { "dmenu_run", "-m", dmenumon, "-fn", dmenufont, "-nb", col_gray1, "-nf", col_gray3, "-sb", col_cyan, "-sf", col_gray4, NULL };
static const char *dmenucmd[] = { "dmenu_run", "-m", dmenumon, NULL };
/* kitty memakai ~/.config/suckless/kitty/kitty.conf (path di-resolve saat runtime) */
static const char *termcmd[]  = { "/bin/sh", "-c",
	"exec kitty --config \"${XDG_CONFIG_HOME:-$HOME/.config}/suckless/kitty/kitty.conf\"", NULL };
static const char *stcmd[]    = { "st", NULL };
/* tabbed-st memakai path yang di-resolve saat runtime (seperti termcmd) */
static const char *tabbedcmd[] = { "/bin/sh", "-c",
	"exec \"${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/tabbed-st.sh\"", NULL };
static const char *filecmd[]  = { "Thunar", NULL };

static const Key keys[] = {
	/* modifier                     key        function        argument */
	{ MODKEY,                       XK_d,      spawn,          {.v = dmenucmd } },
	{ MODKEY,                       XK_Return, spawn,          {.v = termcmd } },
	{ MODKEY|ShiftMask,             XK_Return, spawn,          {.v = stcmd } },
	{ MODKEY|ControlMask,           XK_Return, spawn,          {.v = tabbedcmd } },
	{ MODKEY,                       XK_e,      spawn,          {.v = filecmd } },
	{ MODKEY,                       XK_b,      togglebar,      {0} },

	{ MODKEY,                       XK_Left,   focusdir,       {.i = 0 } }, // kiri
	{ MODKEY,                       XK_Right,  focusdir,       {.i = 1 } }, // kanan
	{ MODKEY,                       XK_Up,     focusdir,       {.i = 2 } }, // atas
	{ MODKEY,                       XK_Down,   focusdir,       {.i = 3 } }, // bawah

	{ MODKEY|ShiftMask,             XK_Left,   movedir,        {.i = 0 } }, // push kiri
	{ MODKEY|ShiftMask,             XK_Right,  movedir,        {.i = 1 } }, // push kanan
	{ MODKEY|ShiftMask,             XK_Up,     movedir,        {.i = 2 } }, // push atas
	{ MODKEY|ShiftMask,             XK_Down,   movedir,        {.i = 3 } }, // push bawah

	{ MODKEY|Mod1Mask,              XK_Left,   setmfact,       {.f = -0.05} },
	{ MODKEY|Mod1Mask,              XK_Right,  setmfact,       {.f = +0.05} },
	{ MODKEY|Mod1Mask,              XK_Up,     setcfact,       {.f = +0.10} },
	{ MODKEY|Mod1Mask,              XK_Down,   setcfact,       {.f = -0.10} },

	{ MODKEY,                       XK_i,      incnmaster,     {.i = +1 } },
	{ MODKEY,                       XK_o,      incnmaster,     {.i = -1 } },
	{ MODKEY,                       XK_h,      setmfact,       {.f = -0.05} },
	{ MODKEY,                       XK_l,      setmfact,       {.f = +0.05} },
	{ MODKEY,                       XK_z,      zoom,           {0} },
	{ MODKEY,                       XK_Tab,    view,           {0} },
	{ MODKEY,                       XK_q,      killclient,     {0} },
	{ MODKEY|Mod1Mask,              XK_l,      cyclelayout,    {.i = +1 } },    /* cycle layout */
// 	{ MODKEY,                       XK_t,      setlayout,      {.v = &layouts[0]} },
// 	{ MODKEY,                       XK_f,      setlayout,      {.v = &layouts[1]} },
// 	{ MODKEY,                       XK_m,      setlayout,      {.v = &layouts[2]} },
// 	{ MODKEY|ShiftMask,             XK_space,  setlayout,      {0} },
	{ MODKEY,                       XK_space,  togglefloating, {0} },
	{ MODKEY,                       XK_0,      view,           {.ui = ~0 } },
	{ MODKEY|ShiftMask,             XK_0,      tag,            {.ui = ~0 } },
	{ MODKEY,                       XK_comma,  focusmon,       {.i = -1 } },
	{ MODKEY,                       XK_period, focusmon,       {.i = +1 } },
	{ MODKEY|ShiftMask,             XK_comma,  tagmon,         {.i = -1 } },
	{ MODKEY|ShiftMask,             XK_period, tagmon,         {.i = +1 } },

	{ 0, XF86XK_AudioRaiseVolume,   spawn,     SHCMD("exec \"${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/volume.sh\" up")   },
	{ 0, XF86XK_AudioLowerVolume,   spawn,     SHCMD("exec \"${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/volume.sh\" down") },
	{ 0, XF86XK_AudioMute,          spawn,     SHCMD("exec \"${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/volume.sh\" mute") },
	{ 0, XK_Print,                  spawn,     SHCMD("flameshot gui --path ~/Pictures/Screenshots/") },
	{ MODKEY,                       XK_Print,  spawn,    SHCMD("flameshot gui") },

// 	{ MODKEY|ShiftMask,             XK_h,      setcfact,       {.f = +0.25} },
// 	{ MODKEY|ShiftMask,             XK_l,      setcfact,       {.f = -0.25} },
// 	{ MODKEY|ShiftMask,             XK_o,      setcfact,       {.f =  0.00} },
// 	{ MODKEY|Mod1Mask,              XK_h,      incrgaps,       {.i = +1 } },
// 	{ MODKEY|Mod1Mask,              XK_l,      incrgaps,       {.i = -1 } },
// 	{ MODKEY|Mod1Mask,              XK_0,      togglegaps,     {0} },
// 	{ MODKEY|Mod1Mask|ShiftMask,    XK_0,      defaultgaps,    {0} },

	TAGKEYS(                        XK_1,                      0)
	TAGKEYS(                        XK_2,                      1)
	TAGKEYS(                        XK_3,                      2)
	TAGKEYS(                        XK_4,                      3)
	TAGKEYS(                        XK_5,                      4)
	TAGKEYS(                        XK_6,                      5)
	TAGKEYS(                        XK_7,                      6)
	TAGKEYS(                        XK_8,                      7)
	TAGKEYS(                        XK_9,                      8)
	{ MODKEY|ShiftMask,             XK_q,      quit,           {0} },
};

/* button definitions */
/* click can be ClkTagBar, ClkLtSymbol, ClkStatusText, ClkWinTitle, ClkClientWin, or ClkRootWin */
static const Button buttons[] = {
	/* click                event mask      button          function        argument */
	{ ClkLtSymbol,          0,              Button1,        setlayout,      {0} },
	{ ClkLtSymbol,          0,              Button3,        setlayout,      {.v = &layouts[0]} },
	{ ClkWinTitle,          0,              Button2,        zoom,           {0} },
	{ ClkStatusText,        0,              Button1,        sigstatusbar,   {.i = 1} },
	{ ClkClientWin,         MODKEY,         Button1,        movemouse,      {0} },
	{ ClkClientWin,         MODKEY,         Button2,        togglefloating, {0} },
	{ ClkClientWin,         MODKEY,         Button3,        resizemouse,    {0} },
	{ ClkTagBar,            0,              Button1,        view,           {0} },
	{ ClkTagBar,            0,              Button3,        toggleview,     {0} },
	{ ClkTagBar,            MODKEY,         Button1,        tag,            {0} },
	{ ClkTagBar,            MODKEY,         Button3,        toggletag,      {0} },
};

