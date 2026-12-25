/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. system() for macOS and Linux programs that were
 * written for Windows: it answers pause, cls, color, title and chcp, alone or
 * joined with &, && and ||. Any other command goes to /bin/sh untouched.
 * Being in the program's own library, it is found before the system's. */
#ifdef __APPLE__
#define _DARWIN_C_SOURCE
#else
#define _GNU_SOURCE
#endif
#include "../include/penguin/console.h"
#include <ctype.h>
#include <errno.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <sys/wait.h>
#include <termios.h>
#include <unistd.h>

extern char **environ;

/* As the C library does: the parent ignores the keys that stop the command */
static int run_shell(const char *command)
{
    char *arguments[] = {(char *)"sh", (char *)"-c", (char *)command, NULL};
    struct sigaction ignore, old_int, old_quit;
    sigset_t child, old_mask, defaults;
    posix_spawnattr_t attributes;
    pid_t pid;
    int status = -1, error;
    memset(&ignore, 0, sizeof ignore);
    ignore.sa_handler = SIG_IGN;
    sigemptyset(&child);
    sigaddset(&child, SIGCHLD);
    sigemptyset(&defaults);
    sigaction(SIGINT, &ignore, &old_int);
    sigaction(SIGQUIT, &ignore, &old_quit);
    sigprocmask(SIG_BLOCK, &child, &old_mask);
    if (old_int.sa_handler != SIG_IGN) sigaddset(&defaults, SIGINT);
    if (old_quit.sa_handler != SIG_IGN) sigaddset(&defaults, SIGQUIT);
    posix_spawnattr_init(&attributes);
    posix_spawnattr_setsigmask(&attributes, &old_mask);
    posix_spawnattr_setsigdefault(&attributes, &defaults);
    posix_spawnattr_setflags(&attributes, POSIX_SPAWN_SETSIGMASK | POSIX_SPAWN_SETSIGDEF);
    error = posix_spawn(&pid, "/bin/sh", NULL, &attributes, arguments, environ);
    posix_spawnattr_destroy(&attributes);
    if (!error) while (waitpid(pid, &status, 0) < 0 && errno == EINTR) {}
    sigaction(SIGINT, &old_int, NULL);
    sigaction(SIGQUIT, &old_quit, NULL);
    sigprocmask(SIG_SETMASK, &old_mask, NULL);
    if (error) { errno = error; return -1; }
    return status;
}

/* The end of a command: &, && or || outside quotes, or the end of the text */
static const char *command_end(const char *text)
{
    const char *start = text;
    char quote = 0;
    for (; *text; text++) {
        if (quote) { if (*text == quote) quote = 0; }
        else if (*text == '"') quote = *text;
        else if (*text == '&' && (text == start || text[-1] != '>')) break; /* not the one in 2>&1 */
        else if (*text == '|' && text[1] == '|') break;
    }
    return text;
}
static const char *skip_space(const char *text) { while (*text == ' ' || *text == '\t' || *text == '@') text++; return text; }
static const char *const names[] = {"pause", "cls", "color", "title", "chcp"};
static int built_in(const char *text, const char *end) /* its place in names, or -1 */
{
    size_t length, i;
    text = skip_space(text);
    for (length = 0; text + length < end && isalpha((unsigned char)text[length]); length++) {}
    if (text + length < end && !strchr(" \t>", text[length])) return -1; /* pausex, title.txt */
    for (i = 0; i < sizeof names / sizeof *names; i++)
        if (strlen(names[i]) == length && !strncasecmp(names[i], text, length)) return (int)i;
    return -1;
}

static void pause_program(int quiet)
{
    const char *language = getenv("LC_ALL");
    int key;
    if (!language || !*language) language = getenv("LC_MESSAGES");
    if (!language || !*language) language = getenv("LANG");
    if (!quiet) fputs(language && !strncmp(language, "es", 2) ? "Presione una tecla para continuar . . . " : "Press any key to continue . . . ", stdout);
    fflush(stdout);
    if (isatty(STDIN_FILENO)) tcflush(STDIN_FILENO, TCIFLUSH); /* cmd forgets the keys typed before, too */
    key = penguin_getch();
    if (key == 0 || key == 224) penguin_getch(); /* an arrow or function key is two codes */
    penguin_console_release();
    if (!quiet) putchar('\n');
    fflush(stdout);
}
static int change_color(const char *text) /* "0A": background, then text; one digit: text */
{
    int first = -1, second = -1;
    if (isxdigit((unsigned char)*text)) { char digit[2] = {*text++, 0}; first = (int)strtol(digit, NULL, 16); }
    if (isxdigit((unsigned char)*text)) { char digit[2] = {*text++, 0}; second = (int)strtol(digit, NULL, 16); }
    if (*skip_space(text) && *text != '>') return 1;
    if (first < 0) { first = 0; second = 7; }
    if (second < 0) { second = first; first = 0; }
    if (first == second) return 1;
    penguin_textattr(first << 4 | second);
    if (isatty(STDOUT_FILENO)) fputs("\033[J", stdout); /* cmd repaints the screen; here, what is below the cursor */
    fflush(stdout);
    return 0;
}
static int run_built_in(int name, const char *start, const char *end)
{
    char *text = strndup(start, (size_t)(end - start)), *redirection, *argument;
    int result = 0, quiet;
    if (!text) return -1;
    argument = (char *)skip_space(skip_space(text) + strlen(names[name]));
    if ((redirection = name == 3 ? NULL : strchr(argument, '>')) != NULL && redirection > argument && redirection[-1] == '1') redirection--;
    quiet = redirection != NULL;
    if (redirection) *redirection = 0;
    argument[strcspn(argument, "\r\n")] = 0;
    while (*argument && argument[strlen(argument) - 1] == ' ') argument[strlen(argument) - 1] = 0;
    switch (name) {
    case 0: pause_program(quiet); break;
    case 1: penguin_cls(); break;
    case 2: result = change_color(argument); break;
    case 3: if (isatty(STDOUT_FILENO)) printf("\033]0;%s\a", argument); fflush(stdout); break;
    case 4: if (!quiet) { puts("Active code page: 65001"); fflush(stdout); } break; /* always UTF-8 here */
    }
    free(text);
    return result << 8; /* as an exit code from waitpid */
}
static int run_part(const char *start, const char *end) /* another command among those: nul is /dev/null */
{
    size_t length = (size_t)(end - start);
    char *command = (char *)malloc(length * 4 + 1), *out = command;
    const char *in = start;
    int status;
    if (!command) return -1;
    while (in < end) {
        *out++ = *in++;
        if (in[-1] != '>') continue;
        while (in < end && *in == ' ') *out++ = *in++;
        if (end - in >= 3 && !strncasecmp(in, "nul", 3) && (in + 3 == end || strchr(" \t&)", in[3]))) {
            memcpy(out, "/dev/null", 9);
            out += 9;
            in += 3;
        }
    }
    *out = 0;
    status = run_shell(command);
    free(command);
    return status;
}

int system(const char *command)
{
    const char *start, *end;
    int found = 0, status = 0, run = 1;
    if (!command) return 1;
    penguin_console_release(); /* also writes what cout left pending */
    for (start = command;; start = end + (end[1] == *end ? 2 : 1)) {
        end = command_end(start);
        if (built_in(start, end) >= 0) found = 1;
        if (!*end) break;
    }
    if (!found) return run_shell(command);
    for (start = command;; ) {
        int name;
        end = command_end(start);
        name = built_in(start, end);
        if (run && *skip_space(start) && skip_space(start) < end)
            status = name >= 0 ? run_built_in(name, start, end) : run_part(start, end);
        if (!*end) return status;
        if (end[1] == *end) { run = (*end == '&') == !status; start = end + 2; }
        else { run = 1; start = end + 1; }
    }
}
