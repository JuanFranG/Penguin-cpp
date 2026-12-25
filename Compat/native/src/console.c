/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. conio.h over a macOS or Linux terminal. */
#ifdef __APPLE__
#define _DARWIN_C_SOURCE
#else
#define _GNU_SOURCE
#endif
#include "../include/penguin/console.h"
#include "../../common/include/penguin/text_screen.h"
#include <errno.h>
#include <poll.h>
#include <pthread.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <termios.h>
#include <time.h>
#include <unistd.h>

/* ---- The keyboard ----
 * A terminal delivers whole lines and echoes them; conio wants single keys.
 * The terminal changes only while a function here needs it, so cin and scanf
 * keep working. After kbhit it stays changed a little longer: a game that
 * polls must not see its keys echoed between two calls. */
static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static struct termios normal_mode;
static volatile sig_atomic_t raw, decorated;
static int waiting, watcher;
static struct timespec last_poll;

static void restore_terminal(void) /* also from signal handlers */
{
    static const char reset[] = "\033[0m\033[?25h\033[0 q";
    if (raw) { tcsetattr(STDIN_FILENO, TCSANOW, &normal_mode); raw = 0; }
    if (decorated) { decorated = 0; if (write(STDOUT_FILENO, reset, sizeof reset - 1) < 0) return; }
}
static void at_exit(void) { fflush(stdout); restore_terminal(); }
static void on_signal(int number)
{
    restore_terminal();
    signal(number, SIG_DFL);
    raise(number);
}
static void restore_when_done(void)
{
    static const int numbers[] = {SIGINT, SIGTERM, SIGHUP, SIGQUIT};
    static int installed;
    struct sigaction old, ours;
    unsigned i;
    if (installed) return;
    installed = 1;
    atexit(at_exit);
    memset(&ours, 0, sizeof ours);
    ours.sa_handler = on_signal;
    for (i = 0; i < sizeof numbers / sizeof *numbers; i++) /* a program's own handler stays */
        if (!sigaction(numbers[i], NULL, &old) && old.sa_handler == SIG_DFL) sigaction(numbers[i], &ours, NULL);
}
static int terminal_input(void) { return isatty(STDIN_FILENO); }
static void enter_raw(void) /* with the lock */
{
    struct termios mode;
    if (raw || tcgetattr(STDIN_FILENO, &normal_mode)) return;
    restore_when_done();
    mode = normal_mode;
    mode.c_lflag &= ~(tcflag_t)(ICANON | ECHO); /* Control-C still ends the program */
    mode.c_iflag &= ~(tcflag_t)(ICRNL | INLCR | IXON);
    mode.c_cc[VMIN] = 1;
    mode.c_cc[VTIME] = 0;
    raw = 1; /* before the change: a signal in between only restores what was there */
    if (tcsetattr(STDIN_FILENO, TCSANOW, &mode)) raw = 0;
}
static void leave_raw(void) { if (raw) { tcsetattr(STDIN_FILENO, TCSANOW, &normal_mode); raw = 0; } }
void penguin_console_release(void)
{
    fflush(stdout);
    pthread_mutex_lock(&lock);
    leave_raw();
    pthread_mutex_unlock(&lock);
}
static long since_poll(void) /* milliseconds */
{
    struct timespec now;
    clock_gettime(CLOCK_MONOTONIC, &now);
    return (now.tv_sec - last_poll.tv_sec) * 1000 + (now.tv_nsec - last_poll.tv_nsec) / 1000000;
}
static void *watch_polling(void *unused)
{
    const struct timespec pause = {0, 100000000};
    for (;;) {
        nanosleep(&pause, NULL);
        pthread_mutex_lock(&lock);
        if (raw && !waiting && since_poll() > 400) leave_raw();
        pthread_mutex_unlock(&lock);
    }
    return unused;
}

/* Bytes read ahead, then keys already decoded */
static unsigned char bytes[32];
static int byte_count, keys[64], key_count;

static int read_byte(int milliseconds) /* -1: nothing in that time, or the end */
{
    unsigned char c;
    struct pollfd input = {STDIN_FILENO, POLLIN, 0};
    ssize_t n;
    if (byte_count) {
        c = bytes[0];
        memmove(bytes, bytes + 1, (size_t)--byte_count);
        return c;
    }
    if (milliseconds >= 0 && poll(&input, 1, milliseconds) <= 0) return -1;
    do n = read(STDIN_FILENO, &c, 1); while (n < 0 && errno == EINTR);
    return n == 1 ? c : -1;
}
static void push_byte(int c)
{
    if (c < 0 || byte_count == (int)sizeof bytes) return;
    memmove(bytes + 1, bytes, (size_t)byte_count++);
    bytes[0] = (unsigned char)c;
}
static void add_key(int key) { if (key_count < 64) keys[key_count++] = key; }

/* A key after ESC, as the two codes that _getch gives on Windows */
static int special_key(int final, int number)
{
    static const struct { int final, number, prefix, code; } table[] = {
        {'A', 0, 224, 72}, {'B', 0, 224, 80}, {'C', 0, 224, 77}, {'D', 0, 224, 75}, {'H', 0, 224, 71}, {'F', 0, 224, 79},
        {'~', 1, 224, 71}, {'~', 7, 224, 71}, {'~', 4, 224, 79}, {'~', 8, 224, 79}, {'~', 2, 224, 82}, {'~', 3, 224, 83},
        {'~', 5, 224, 73}, {'~', 6, 224, 81}, {'P', 0, 0, 59}, {'Q', 0, 0, 60}, {'R', 0, 0, 61}, {'S', 0, 0, 62},
        {'~', 11, 0, 59}, {'~', 12, 0, 60}, {'~', 13, 0, 61}, {'~', 14, 0, 62}, {'~', 15, 0, 63}, {'~', 17, 0, 64},
        {'~', 18, 0, 65}, {'~', 19, 0, 66}, {'~', 20, 0, 67}, {'~', 21, 0, 68}, {'~', 23, 224, 133}, {'~', 24, 224, 134}};
    unsigned i;
    for (i = 0; i < sizeof table / sizeof *table; i++)
        if (table[i].final == final && (final != '~' || table[i].number == number)) {
            add_key(table[i].prefix);
            add_key(table[i].code);
            return 1;
        }
    return 0;
}
static int read_key(int milliseconds) /* decodes into keys; 0: nothing there */
{
    int c = read_byte(milliseconds), kind, number = 0, first = 1;
    if (c < 0) return 0;
    if (c == 127) c = '\b';
    if (c != 27) { add_key(c); return 1; }
    kind = read_byte(30); /* the Esc key comes alone */
    if (kind != '[' && kind != 'O') { push_byte(kind); add_key(27); return 1; }
    for (;;) {
        c = read_byte(30);
        if (c >= '0' && c <= '9') { if (first) number = number * 10 + c - '0'; }
        else if (c == ';') first = 0;
        else break;
    }
    return special_key(c, number) || read_key(milliseconds); /* unknown: as if not pressed */
}

int penguin_getch(void)
{
    int key;
    fflush(stdout);
    if (!key_count && !terminal_input()) return getchar(); /* the same buffer as cin */
    pthread_mutex_lock(&lock);
    if (!key_count) {
        enter_raw();
        waiting = 1;
        pthread_mutex_unlock(&lock);
        key = read_key(-1);
        pthread_mutex_lock(&lock);
        waiting = 0;
        if (!key) { leave_raw(); pthread_mutex_unlock(&lock); return EOF; }
    }
    key = keys[0];
    memmove(keys, keys + 1, (size_t)--key_count * sizeof *keys);
    if (!watcher || since_poll() > 400) leave_raw();
    pthread_mutex_unlock(&lock);
    return key;
}
int penguin_kbhit(void)
{
    struct pollfd input = {STDIN_FILENO, POLLIN, 0};
    pthread_t thread;
    int found;
    fflush(stdout);
    if (key_count) return 1;
    if (!terminal_input()) return poll(&input, 1, 0) > 0;
    pthread_mutex_lock(&lock);
    clock_gettime(CLOCK_MONOTONIC, &last_poll);
    enter_raw();
    if (!watcher) {
        watcher = !pthread_create(&thread, NULL, watch_polling, NULL);
        if (watcher) pthread_detach(thread);
    }
    found = read_key(0);
    if (!watcher) leave_raw();
    pthread_mutex_unlock(&lock);
    return found;
}
int penguin_ungetch(int key)
{
    if (key == EOF || key_count == 64) return EOF;
    memmove(keys + 1, keys, (size_t)key_count++ * sizeof *keys);
    keys[0] = key;
    return key;
}
int penguin_getche(void)
{
    int key = penguin_getch();
    if (key > 0 && key != 224 && terminal_input()) penguin_putch(key == '\r' ? '\n' : key);
    return key;
}
static int read_line(char *text, int size, int echo)
{
    int length = 0, key;
    while ((key = penguin_getch()) != EOF && key != '\r' && key != '\n') {
        if (key == 0 || key == 224) { penguin_getch(); continue; }
        if (key == '\b') {
            if (length) {
                do length--; while (length && (text[length] & 0xc0) == 0x80); /* a whole UTF-8 character */
                if (echo) penguin_cputs("\b \b");
            }
        } else if (key >= ' ' && length < size - 1) {
            text[length++] = (char)key;
            if (echo) penguin_putch(key);
        }
    }
    text[length] = 0;
    return length;
}
char *penguin_cgets(char *buffer) /* [0]: size, [1]: length read, then the text */
{
    buffer[1] = (char)read_line(buffer + 2, (unsigned char)buffer[0], 1);
    return buffer + 2;
}
char *penguin_getpass(const char *prompt)
{
    static char text[128];
    penguin_cputs(prompt);
    read_line(text, sizeof text, 0);
    penguin_putch('\n');
    return text;
}

/* ---- The screen ----
 * A copy of what these functions wrote, for gettext and the like and to redraw
 * a window() narrower than the screen. The cursor is only known after one of
 * them has placed it: cout may have moved it since. */
struct cell { unsigned text; unsigned char attribute; };
static struct cell *screen_cells;
static int columns, rows, attribute = 7, text_mode = 3;
static int left = 1, top = 1, right, bottom, cursor_x, cursor_y; /* the cursor, on the whole screen; 0: unknown */

/* Position and color, only for a terminal: a file gets just the text */
static void control(const char *format, ...)
{
    va_list args;
    if (!isatty(STDOUT_FILENO)) return;
    va_start(args, format);
    vprintf(format, args);
    va_end(args);
}
static struct cell *cell_at(int x, int y) { return screen_cells + (y - 1) * columns + x - 1; }
static void measure(void)
{
    struct winsize size;
    struct cell *cells;
    int x, y, new_columns = 80, new_rows = 25, whole = left == 1 && top == 1 && right == columns && bottom == rows;
    if (!ioctl(STDOUT_FILENO, TIOCGWINSZ, &size) && size.ws_col && size.ws_row) { new_columns = size.ws_col; new_rows = size.ws_row; }
    if (new_columns == columns && new_rows == rows) return;
    cells = (struct cell *)malloc((size_t)new_columns * (size_t)new_rows * sizeof *cells);
    if (!cells) { fputs("conio: not enough memory\n", stderr); exit(1); }
    for (y = 1; y <= new_rows; y++)
        for (x = 1; x <= new_columns; x++) {
            struct cell empty = {' ', 7};
            cells[(y - 1) * new_columns + x - 1] = x <= columns && y <= rows ? *cell_at(x, y) : empty;
        }
    free(screen_cells);
    screen_cells = cells;
    columns = new_columns;
    rows = new_rows;
    if (whole || right > columns || bottom > rows) { left = top = 1; right = columns; bottom = rows; }
}
static int whole_width(void) { return left == 1 && right == columns; }
static int whole_screen(void) { return whole_width() && top == 1 && bottom == rows; }
static int color_code(int color) /* DOS counts blue, green, red; ANSI red, green, blue */
{
    static const int order[] = {0, 4, 2, 6, 1, 5, 3, 7};
    return (color & 8 ? 90 : 30) + order[color & 7];
}
static void send_attribute(int value)
{
    decorated = isatty(STDOUT_FILENO);
    restore_when_done();
    control("\033[0;%d;%dm", color_code(value & 15), color_code(value >> 4) + 10);
}
static void place(int x, int y) { control("\033[%d;%dH", y, x); cursor_x = x; cursor_y = y; }
static void send_text(unsigned c)
{
    if (c < 0x80) putchar((int)c);
    else if (c < 0x800) printf("%c%c", (int)(0xc0 | c >> 6), (int)(0x80 | (c & 63)));
    else if (c < 0x10000) printf("%c%c%c", (int)(0xe0 | c >> 12), (int)(0x80 | (c >> 6 & 63)), (int)(0x80 | (c & 63)));
    else printf("%c%c%c%c", (int)(0xf0 | c >> 18), (int)(0x80 | (c >> 12 & 63)), (int)(0x80 | (c >> 6 & 63)), (int)(0x80 | (c & 63)));
}
/* From the copy to the terminal; the cursor and the color end as they were */
static void redraw(int x1, int y1, int x2, int y2)
{
    int x, y, current = -1, old_x = cursor_x, old_y = cursor_y;
    for (y = y1; y <= y2; y++) {
        place(x1, y);
        for (x = x1; x <= x2; x++) {
            struct cell *cell = cell_at(x, y);
            if (cell->attribute != current) send_attribute(current = cell->attribute);
            send_text(cell->text);
        }
    }
    send_attribute(attribute);
    if (old_x) place(old_x, old_y);
}
static void blank(int x1, int y1, int x2, int y2)
{
    int x, y;
    for (y = y1; y <= y2; y++)
        for (x = x1; x <= x2; x++) { cell_at(x, y)->text = ' '; cell_at(x, y)->attribute = (unsigned char)attribute; }
}
/* Moves the lines y1..y2 of the window by one, up or down */
static void shift_lines(int y1, int y2, int down)
{
    int y;
    size_t width = (size_t)(right - left + 1) * sizeof(struct cell);
    if (down) for (y = y2; y > y1; y--) memmove(cell_at(left, y), cell_at(left, y - 1), width);
    else for (y = y1; y < y2; y++) memmove(cell_at(left, y), cell_at(left, y + 1), width);
    blank(left, down ? y1 : y2, right, down ? y1 : y2);
    if (whole_width()) { /* the terminal moves what cout wrote, too */
        int x = cursor_x, old_y = cursor_y;
        control("\033[%d;%dr\033[%d;1H\033[%s\033[r", y1, y2, y1, down ? "L" : "M");
        if (x) place(x, old_y);
    } else redraw(left, y1, right, y2);
}

/* Writes one character of the text, which may take several bytes */
static void put_text(unsigned c)
{
    int inside = !whole_screen();
    if (inside && !cursor_x) place(left, top);
    if (!cursor_x) { send_text(c); return; } /* wherever cout left the cursor */
    if (c == '\n' || c == '\r' || c == '\b' || c == '\a') {
        if (!inside) putchar((int)c);
        else if (c == '\a') putchar('\a');
        if (c == '\r' || c == '\n') cursor_x = left;
        if (c == '\b' && cursor_x > left) cursor_x--;
        if (c == '\n') cursor_y++;
    } else if (c == '\t') {
        do put_text(' '); while ((cursor_x - left) % 8);
        return;
    } else {
        struct cell *cell = cell_at(cursor_x, cursor_y);
        cell->text = c;
        cell->attribute = (unsigned char)attribute;
        send_text(c);
        cursor_x++;
    }
    if (cursor_x > right) { cursor_x = left; cursor_y++; } /* the terminal wraps by itself */
    if (cursor_y > bottom) {
        cursor_y = bottom;
        if (inside) shift_lines(top, bottom, 0);
        else { memmove(screen_cells, screen_cells + columns, (size_t)columns * (size_t)(rows - 1) * sizeof *screen_cells); blank(1, rows, columns, rows); }
    }
    if (inside) place(cursor_x, cursor_y);
}
static void put_bytes(const char *text, size_t length)
{
    static unsigned value;
    static int missing; /* a character may arrive in several calls to putch */
    measure();
    while (length--) {
        unsigned c = (unsigned char)*text++;
        if (missing && (c & 0xc0) == 0x80) {
            value = value << 6 | (c & 63);
            if (!--missing) put_text(value);
        } else if (c >= 0xf0 && c < 0xf8) { value = c & 7; missing = 3; }
        else if (c >= 0xe0 && c < 0xf0) { value = c & 15; missing = 2; }
        else if (c >= 0xc0 && c < 0xe0) { value = c & 31; missing = 1; }
        else { missing = 0; put_text(c < 0x80 ? c : 0xfffd); }
    }
    fflush(stdout);
}
int penguin_putch(int character) { char c = (char)character; put_bytes(&c, 1); return character; }
int penguin_cputs(const char *text) { put_bytes(text, strlen(text)); return 0; }
int penguin_vcprintf(const char *format, va_list args)
{
    char small[512], *text = small;
    va_list again;
    int length;
    va_copy(again, args);
    length = vsnprintf(small, sizeof small, format, args);
    if (length >= (int)sizeof small && (text = (char *)malloc((size_t)length + 1)) != NULL)
        vsnprintf(text, (size_t)length + 1, format, again);
    va_end(again);
    if (length < 0 || !text) return -1;
    put_bytes(text, (size_t)length);
    if (text != small) free(text);
    return length;
}

/* Where the terminal says the cursor is: cout may have moved it */
static void ask_cursor(void)
{
    char reply[24];
    int n = 0, c, x = 0, y = 0;
    if (!terminal_input() || !isatty(STDOUT_FILENO)) return;
    pthread_mutex_lock(&lock);
    enter_raw();
    control("\033[6n");
    fflush(stdout);
    while ((c = read_byte(500)) >= 0) { /* keys typed meanwhile come first: keep them */
        if (c == 27) {
            int next = read_byte(50);
            if (next == '[') {
                n = 0;
                while (n < 23 && (c = read_byte(50)) >= 0) { reply[n++] = (char)c; if ((c < '0' || c > '9') && c != ';') break; }
                reply[n] = 0;
                if (n && reply[n - 1] == 'R' && sscanf(reply, "%d;%d", &y, &x) == 2) break;
                if (!n || !special_key(reply[n - 1], atoi(reply))) x = y = 0;
                continue;
            }
            push_byte(next);
        }
        add_key(c == 127 ? '\b' : c);
    }
    if (!watcher || since_poll() > 400) leave_raw();
    pthread_mutex_unlock(&lock);
    if (x > 0 && y > 0 && x <= columns && y <= rows) { cursor_x = x; cursor_y = y; }
}
void penguin_gotoxy(int column, int row)
{
    measure();
    if (column < 1 || row < 1 || column > right - left + 1 || row > bottom - top + 1) return;
    place(left + column - 1, top + row - 1);
    fflush(stdout);
}
int penguin_wherex(void) { fflush(stdout); measure(); ask_cursor(); return cursor_x ? cursor_x - left + 1 : 0; }
int penguin_wherey(void) { fflush(stdout); measure(); ask_cursor(); return cursor_y ? cursor_y - top + 1 : 0; }
void penguin_clrscr(void)
{
    measure();
    blank(left, top, right, bottom);
    if (whole_screen()) control("\033[2J");
    else { cursor_x = 0; redraw(left, top, right, bottom); }
    place(left, top);
    fflush(stdout);
}
void penguin_cls(void) /* the whole screen and its history, as cmd does */
{
    measure();
    blank(1, 1, columns, rows);
    control("\033[2J\033[3J");
    place(1, 1);
    fflush(stdout);
}
void penguin_window(int l, int t, int r, int b)
{
    measure();
    if (l < 1 || t < 1 || r > columns || b > rows || l > r || t > b) return;
    left = l; top = t; right = r; bottom = b;
    place(left, top);
    fflush(stdout);
}
void penguin_clreol(void)
{
    penguin_wherex();
    if (!cursor_x) return;
    blank(cursor_x, cursor_y, right, cursor_y);
    if (right == columns) control("\033[K"); else redraw(cursor_x, cursor_y, right, cursor_y);
    fflush(stdout);
}
void penguin_insline(void) { penguin_wherex(); if (cursor_x) shift_lines(cursor_y, bottom, 1); fflush(stdout); }
void penguin_delline(void) { penguin_wherex(); if (cursor_x) shift_lines(cursor_y, bottom, 0); fflush(stdout); }
int penguin_attribute(void) { return attribute; }
void penguin_textattr(int value) { attribute = value & 255; send_attribute(attribute); fflush(stdout); }
void penguin_setcursortype(int type)
{
    decorated = isatty(STDOUT_FILENO);
    restore_when_done();
    control(type == 0 ? "\033[?25l" : type == 1 ? "\033[?25h\033[2 q" : "\033[?25h\033[0 q");
    fflush(stdout);
}
void penguin_textmode(int mode) /* the size is the terminal's: it only starts again */
{
    if (mode != -1) text_mode = mode;
    measure();
    left = top = 1; right = columns; bottom = rows;
    penguin_textattr(7);
    penguin_clrscr();
}
static int outside(int l, int t, int r, int b)
{
    measure();
    return l < 1 || t < 1 || r > columns || b > rows || l > r || t > b;
}
/* Two bytes for each cell: the character, in Latin-1 when it has one, and its attribute */
int penguin_gettext(int l, int t, int r, int b, void *cells)
{
    unsigned char *out = (unsigned char *)cells;
    int x, y;
    if (outside(l, t, r, b)) return 0;
    for (y = t; y <= b; y++)
        for (x = l; x <= r; x++) {
            unsigned c = cell_at(x, y)->text;
            *out++ = (unsigned char)(c < 0x100 ? c : '?');
            *out++ = cell_at(x, y)->attribute;
        }
    return 1;
}
int penguin_puttext(int l, int t, int r, int b, const void *cells)
{
    const unsigned char *in = (const unsigned char *)cells;
    int x, y;
    if (outside(l, t, r, b)) return 0;
    for (y = t; y <= b; y++)
        for (x = l; x <= r; x++) {
            cell_at(x, y)->text = *in < ' ' || (*in >= 0x7f && *in < 0xa0) ? '?' : *in;
            cell_at(x, y)->attribute = in[1];
            in += 2;
        }
    ask_cursor();
    redraw(l, t, r, b);
    fflush(stdout);
    return 1;
}
int penguin_movetext(int l, int t, int r, int b, int new_left, int new_top) /* a copy, as in Borland */
{
    int i, height = b - t + 1, width = r - l + 1;
    if (outside(l, t, r, b) || outside(new_left, new_top, new_left + width - 1, new_top + height - 1)) return 0;
    for (i = 0; i < height; i++) {
        int row = new_top > t ? height - 1 - i : i; /* the two areas may overlap */
        memmove(cell_at(new_left, new_top + row), cell_at(l, t + row), (size_t)width * sizeof(struct cell));
    }
    ask_cursor();
    redraw(new_left, new_top, new_left + width - 1, new_top + height - 1);
    fflush(stdout);
    return 1;
}
static unsigned char small(int value) { return (unsigned char)(value > 255 ? 255 : value); }
void penguin_gettextinfo(struct text_info *info)
{
    int x = penguin_wherex();
    info->winleft = small(left); info->wintop = small(top); info->winright = small(right); info->winbottom = small(bottom);
    info->attribute = (unsigned char)attribute; info->normattr = 7; info->currmode = (unsigned char)text_mode;
    info->screenheight = small(rows); info->screenwidth = small(columns);
    info->curx = small(x); info->cury = small(x ? cursor_y - top + 1 : 0);
}
