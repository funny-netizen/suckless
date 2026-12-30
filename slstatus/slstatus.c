/* See LICENSE file for copyright and license details. */
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <X11/Xlib.h>

#include "arg.h"
#include "slstatus.h"
#include "util.h"

struct arg {
	const char *(*func)(const char *);
	const char *fmt;
	const char *args;
};

#define STATUSCLICK_SECTIONS 8

char buf[1024];
static volatile sig_atomic_t done;
static volatile sig_atomic_t clicked;
static volatile sig_atomic_t clickbutton;
static volatile sig_atomic_t clicksection;
static Display *dpy;

#include "config.h"

static void
terminate(const int signo)
{
	if (signo != SIGUSR1)
		done = 1;
}

/* statuscmd: dwm sends SIGRTMIN+section via sigqueue() with the mouse button
 * in si_value.sival_int when a clickable status section is clicked.
 * Sections 1..8 correspond to \001..\010 markers in config.h. */
static void
statusclick(int signum, siginfo_t *si, void *ucontext)
{
	(void)ucontext;
	if (si->si_code != SI_QUEUE)
		return;
	clickbutton = si->si_value.sival_int;
	clicksection = signum - SIGRTMIN;
	clicked = 1;
}

static void
spawnstatuscmd(const char *cmd)
{
	char *buf;
	size_t n;

	if (!cmd || !*cmd)
		return;
	n = strlen(cmd) + sizeof("() >/dev/null 2>&1 &");
	if (!(buf = malloc(n)))
		return;
	snprintf(buf, n, "(%s) >/dev/null 2>&1 &", cmd);
	system(buf);
	free(buf);
}

static int
configscriptpath(char *path, size_t size, const char *name)
{
	const char *xdg, *home;

	if ((xdg = getenv("XDG_CONFIG_HOME")) != NULL && *xdg != '\0')
		return snprintf(path, size, "%s/suckless/scripts/%s", xdg, name) < (int)size;
	if ((home = getenv("HOME")) == NULL)
		return 0;
	return snprintf(path, size, "%s/.config/suckless/scripts/%s", home, name) < (int)size;
}

/* Click actions are read at click time from
 * ${XDG_CONFIG_HOME:-$HOME/.config}/suckless/scripts/statusclick so they can be
 * edited without recompiling. If the file is absent, clicks are ignored. */
static void
runstatusclick(int section, int button)
{
	char path[512], line[1024], cmd[900];
	int sec, btn;
	FILE *f;
	size_t n;

	if (section < 1 || section > STATUSCLICK_SECTIONS || button < 1)
		return;

	if (!configscriptpath(path, sizeof path, "statusclick") || !(f = fopen(path, "r")))
		return;

	while (fgets(line, sizeof line, f)) {
		if (line[0] == '#' || line[0] == '\n' || line[0] == '\r')
			continue;
		if (sscanf(line, "%d|%d|%899[^\n]", &sec, &btn, cmd) == 3
		&& sec == section && btn == button) {
			n = strlen(cmd);
			while (n > 0 && (cmd[n - 1] == '\r' || cmd[n - 1] == '\n'))
				cmd[--n] = '\0';
			spawnstatuscmd(cmd);
			break;
		}
	}
	fclose(f);
}

static void
difftimespec(struct timespec *res, struct timespec *a, struct timespec *b)
{
	res->tv_sec = a->tv_sec - b->tv_sec - (a->tv_nsec < b->tv_nsec);
	res->tv_nsec = a->tv_nsec - b->tv_nsec +
	               (a->tv_nsec < b->tv_nsec) * 1E9;
}

static void
usage(void)
{
	die("usage: %s [-v] [-s] [-1]", argv0);
}

int
main(int argc, char *argv[])
{
	struct sigaction act;
	struct timespec start, current, diff, intspec, wait;
	size_t i, len;
	int sflag, ret, button, section;
	char status[MAXLEN];
	const char *res;

	sflag = 0;
	ARGBEGIN {
	case 'v':
		die("slstatus-"VERSION);
		break;
	case '1':
		done = 1;
		/* FALLTHROUGH */
	case 's':
		sflag = 1;
		break;
	default:
		usage();
	} ARGEND

	if (argc)
		usage();

	/* dwm ignores SIGCHLD and slstatus inherits that across exec; reset it
	 * so popen()/pclose() (run_command) and system() can reap children. */
	signal(SIGCHLD, SIG_DFL);

	memset(&act, 0, sizeof(act));
	act.sa_handler = terminate;
	sigaction(SIGINT,  &act, NULL);
	sigaction(SIGTERM, &act, NULL);
	act.sa_flags |= SA_RESTART;
	sigaction(SIGUSR1, &act, NULL);
	memset(&act, 0, sizeof(act));
	act.sa_sigaction = statusclick;
	act.sa_flags = SA_SIGINFO | SA_RESTART;
	for (i = 1; i <= STATUSCLICK_SECTIONS; i++)
		sigaction(SIGRTMIN + i, &act, NULL);

	if (!sflag && !(dpy = XOpenDisplay(NULL)))
		die("XOpenDisplay: Failed to open display");

	do {
		if (clicked) {
			button = clickbutton;
			section = clicksection;
			clicked = 0;
			runstatusclick(section, button);
		}

		if (clock_gettime(CLOCK_MONOTONIC, &start) < 0)
			die("clock_gettime:");

		status[0] = '\0';
		for (i = len = 0; i < LEN(args); i++) {
			if (!(res = args[i].func(args[i].args)))
				res = unknown_str;

			if ((ret = esnprintf(status + len, sizeof(status) - len,
			                     args[i].fmt, res)) < 0)
				break;

			len += ret;
		}

		if (sflag) {
			puts(status);
			fflush(stdout);
			if (ferror(stdout))
				die("puts:");
		} else {
			if (XStoreName(dpy, DefaultRootWindow(dpy), status) < 0)
				die("XStoreName: Allocation failed");
			XFlush(dpy);
		}

		if (!done) {
			if (clock_gettime(CLOCK_MONOTONIC, &current) < 0)
				die("clock_gettime:");
			difftimespec(&diff, &current, &start);

			intspec.tv_sec = interval / 1000;
			intspec.tv_nsec = (interval % 1000) * 1E6;
			difftimespec(&wait, &intspec, &diff);

			if (wait.tv_sec >= 0 &&
			    nanosleep(&wait, NULL) < 0 &&
			    errno != EINTR)
					die("nanosleep:");
		}
	} while (!done);

	if (!sflag) {
		XStoreName(dpy, DefaultRootWindow(dpy), NULL);
		if (XCloseDisplay(dpy) < 0)
			die("XCloseDisplay: Failed to close display");
	}

	return 0;
}
