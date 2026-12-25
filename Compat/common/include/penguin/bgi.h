/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. The BGI/WinBGIm calls, common to every system: own
 * implementation, no WinBGIm or Borland code. Included by graphics.h, which adds
 * the window, the text, the image files and the dialogs of its system.
 * Differences with WinBGIm: Compat/GRAPHICS-H.md.
 *
 * Several source files of one program share the state below. The window belongs
 * to a second thread, so it stays alive while the program computes; it copies
 * the visible page to the screen about 60 times a second. The canvas keeps color
 * codes, not screen colors: 0 to 15 go through the palette when shown, as on a
 * real card, and COLOR(r, g, b) is shown as it is.
 */
#ifndef PENGUIN_COMMON_BGI_H
#define PENGUIN_COMMON_BGI_H
#pragma GCC system_header
#include <stdio.h>
#ifdef __cplusplus
#include <sstream>
#endif
#include "colors.h"

enum graphics_errors {
    grOk = 0, grNoInitGraph = -1, grNotDetected = -2, grFileNotFound = -3, grInvalidDriver = -4,
    grNoLoadMem = -5, grNoScanMem = -6, grNoFloodMem = -7, grFontNotFound = -8, grNoFontMem = -9,
    grInvalidMode = -10, grError = -11, grIOerror = -12, grInvalidFont = -13, grInvalidFontNum = -14,
    grInvalidDeviceNum = -15, grInvalidVersion = -18
};
enum graphics_drivers {
    DETECT, CGA, MCGA, EGA, EGA64, EGAMONO, IBM8514, HERCMONO, ATT400, VGA, PC3270
};
enum graphics_modes { VGALO = 0, VGAMED = 1, VGAHI = 2 };
enum line_styles { SOLID_LINE, DOTTED_LINE, CENTER_LINE, DASHED_LINE, USERBIT_LINE };
enum line_widths { NORM_WIDTH = 1, THICK_WIDTH = 3 };
enum fill_styles {
    EMPTY_FILL, SOLID_FILL, LINE_FILL, LTSLASH_FILL, SLASH_FILL, BKSLASH_FILL, LTBKSLASH_FILL,
    HATCH_FILL, XHATCH_FILL, INTERLEAVE_FILL, WIDE_DOT_FILL, CLOSE_DOT_FILL, USER_FILL
};
enum font_names {
    DEFAULT_FONT, TRIPLEX_FONT, SMALL_FONT, SANS_SERIF_FONT, GOTHIC_FONT, SCRIPT_FONT,
    SIMPLEX_FONT, TRIPLEX_SCR_FONT, COMPLEX_FONT, EUROPEAN_FONT, BOLD_FONT
};
enum text_directions { HORIZ_DIR, VERT_DIR };
enum text_just { LEFT_TEXT = 0, CENTER_TEXT = 1, RIGHT_TEXT = 2, BOTTOM_TEXT = 0, TOP_TEXT = 2 };
enum putimage_ops { COPY_PUT, XOR_PUT, OR_PUT, AND_PUT, NOT_PUT };
enum { USER_CHAR_SIZE = 0, MAXCOLORS = 15, NO_CLICK = -1 };
enum { CURRENT_WINDOW = -1, ALL_WINDOWS = -2, NO_CURRENT_WINDOW = -3 };

struct palettetype { unsigned char size; signed char colors[MAXCOLORS + 1]; };
struct linesettingstype { int linestyle; unsigned upattern; int thickness; };
struct textsettingstype { int font, direction, charsize, horiz, vert; };
struct fillsettingstype { int pattern, color; };
struct viewporttype { int left, top, right, bottom, clip; };
struct arccoordstype { int x, y, xstart, ystart, xend, yend; };

/* Colors above 15: red, green and blue from 0 to 255. */
#define COLOR(r, g, b) (0x03000000 | ((int)(r) & 255) | ((int)(g) & 255) << 8 | ((int)(b) & 255) << 16)
#define IS_RGB_COLOR(c) (((c) & 0x03000000) == 0x03000000)
#define IS_BGI_COLOR(c) ((c) >= 0 && (c) <= MAXCOLORS)
#define RED_VALUE(c) ((int)(converttorgb(c) & 255))
#define GREEN_VALUE(c) ((int)(converttorgb(c) >> 8 & 255))
#define BLUE_VALUE(c) ((int)(converttorgb(c) >> 16 & 255))
#define PENGUIN_BGI_PAGES 4
#define PENGUIN_BGI_WINDOWS 16
#define PENGUIN_BGI_CLICKS 64
#define PENGUIN_BGI_FONTS 8
#define PENGUIN_BGI_BUTTONS (WM_MOUSELAST - WM_MOUSEFIRST + 1)
#define PENGUIN_BGI_FACE 32 /* longest name of a font, with its final 0 */

typedef struct {
    penguin_bgi_system system; /* the window and whatever else each system needs */
    unsigned char *mask;  /* text is drawn here first, then copied as the current color */
    unsigned *pixels;        /* the active page: one color code per pixel */
    unsigned *pages[PENGUIN_BGI_PAGES];
    volatile int active, visible;
    int width, height, stride, left, top, exit_on_close, double_buffer;
    char title[128];
    volatile int dirty, manual, resized;
    unsigned palette[MAXCOLORS + 1];
    signed char palette_codes[MAXCOLORS + 1];
    unsigned color, background, fill_color;
    int fill_style, line_style, line_pattern, line_width, write_mode;
    unsigned char fill_pattern[8];
    int font, direction, char_size, justify_x, justify_y, mult_x, div_x, mult_y, div_y;
    int view_left, view_top, view_right, view_bottom, view_clip, x, y;
    int aspect_x, aspect_y, mode;
    struct arccoordstype arc;
    volatile int key_read, key_write;
    unsigned char keys[256];
    volatile int mouse_x, mouse_y;
    struct {
        void (*handler)(int, int);
        volatile int read, write;
        int queued;      /* keep every click, not just the last */
        struct { int x, y; } at[PENGUIN_BGI_CLICKS];
    } mouse[PENGUIN_BGI_BUTTONS];
} penguin_bgi_state;

typedef struct {
    penguin_bgi_state windows[PENGUIN_BGI_WINDOWS];
    volatile int current;
    int error;
    unsigned buffer_size;
    int (*save_profile)(void); /* closing the window ends the program without its exit functions */
    int font_count;
    char fonts[PENGUIN_BGI_FONTS][PENGUIN_BGI_FACE];
} penguin_bgi_all;

#ifdef PENGUIN_BGI_LIBRARY
extern penguin_bgi_all penguin_bgi_program;
#elif defined(__cplusplus)
extern "C" { __declspec(selectany) penguin_bgi_all penguin_bgi_program = {}; }
#else
__declspec(selectany) penguin_bgi_all penguin_bgi_program = {{{0}}};
#endif
/* The current window. The window threads use their own instead. */
#define penguin_bgi (penguin_bgi_program.windows[penguin_bgi_program.current])
#define penguin_bgi_error (penguin_bgi_program.error)

#ifdef __cplusplus
extern "C" {
#endif
/* ---- What each system provides ---- */

/* What settextstyle asks for. width 0: the natural one. */
typedef struct {
    int height, width, vertical, bold, italic, fixed, sans;
    const char *name;
} penguin_bgi_typeface;

PENGUIN_BGI_SYSTEM int penguin_bgi_open(penguin_bgi_state *state);  /* window and mask; 0 when it cannot */
PENGUIN_BGI_SYSTEM void penguin_bgi_shut(penguin_bgi_state *state); /* waits until nothing uses state */
PENGUIN_BGI_SYSTEM void penguin_bgi_show(penguin_bgi_state *state, int visible);
PENGUIN_BGI_SYSTEM void penguin_bgi_redraw(penguin_bgi_state *state, int left, int top, int right, int bottom);
PENGUIN_BGI_SYSTEM int penguin_bgi_outer(penguin_bgi_state *state, int horizontal);
PENGUIN_BGI_SYSTEM int penguin_bgi_screen(int horizontal);
PENGUIN_BGI_SYSTEM void penguin_bgi_key_signal(penguin_bgi_state *state);
PENGUIN_BGI_SYSTEM void penguin_bgi_key_wait(penguin_bgi_state *state);
PENGUIN_BGI_SYSTEM void penguin_bgi_sleep(int milliseconds);
/* The size of a text, 0 on error; then stamp draws it in the mask, or only forgets it. */
PENGUIN_BGI_SYSTEM int penguin_bgi_layout(penguin_bgi_state *state, const penguin_bgi_typeface *face, const char *text, int *width, int *height);
PENGUIN_BGI_SYSTEM void penguin_bgi_stamp(penguin_bgi_state *state, int x, int y, int draw);
/* Pixels here are 0xRRGGBB. load returns memory to free, or NULL. */
PENGUIN_BGI_SYSTEM unsigned *penguin_bgi_load(const char *file, int *width, int *height);
PENGUIN_BGI_SYSTEM int penguin_bgi_dialog(penguin_bgi_state *state, char *name, int save);
PENGUIN_BGI_SYSTEM void penguin_bgi_message(penguin_bgi_state *state, const char *text);
PENGUIN_BGI_SYSTEM int penguin_bgi_print(penguin_bgi_state *state, const unsigned *pixels, int width, int height, const char *title,
                                         double width_inches, double left_inches, double top_inches);

#ifdef __cplusplus
}
#endif

static __inline int penguin_bgi_set(volatile int *value, int next) { return __atomic_exchange_n(value, next, __ATOMIC_SEQ_CST); }
static __inline int penguin_bgi_scale(int value, int multiply, int divide)
{
    long long product = (long long)value * multiply;
    return (int)((product + (product < 0 ? -divide : divide) / 2) / divide);
}
static __inline void penguin_bgi_name(char *to, const char *from, int size)
{
    int i = 0;
    while (i < size - 1 && from[i]) { to[i] = from[i]; i++; }
    to[i] = 0;
}

/* ---- Colors ---- */

static __inline unsigned penguin_bgi_code(int color)
{
    return IS_RGB_COLOR(color) ? (unsigned)color & 0x03FFFFFF : (unsigned)color & 15;
}
static __inline unsigned penguin_bgi_default_color(int index)
{
    static const unsigned colors[16] = {
        0x000000, 0xAA0000, 0x00AA00, 0xAAAA00,
        0x0000AA, 0xAA00AA, 0x0055AA, 0xAAAAAA,
        0x555555, 0xFF5555, 0x55FF55, 0xFFFF55,
        0x5555FF, 0xFF55FF, 0x55FFFF, 0xFFFFFF
    };
    return colors[index & 15];
}
static __inline unsigned penguin_bgi_shown(const penguin_bgi_state *state, unsigned code)
{
    return code > MAXCOLORS ? code & 0xFFFFFF : state->pixels ? state->palette[code] : penguin_bgi_default_color((int)code);
}
/* The program's color as 0xBBGGRR, through the palette of the current window. */
static __inline int converttorgb(int color) { return (int)penguin_bgi_shown(&penguin_bgi, penguin_bgi_code(color)); }
/* Every RGB color can be shown. */
static __inline int getdisplaycolor(int color) { return (int)penguin_bgi_code(color); }

/* XOR_PUT and the others, on palette numbers or, when one is RGB, on RGB. */
static __inline unsigned penguin_bgi_combine(unsigned below, unsigned color, int operation)
{
    unsigned all = 15, flag = 0;
    if (operation == COPY_PUT) return color;
    if (below > MAXCOLORS || color > MAXCOLORS) {
        below = penguin_bgi_shown(&penguin_bgi, below); color = penguin_bgi_shown(&penguin_bgi, color);
        all = 0xFFFFFF; flag = 0x03000000;
    }
    switch (operation) {
    case XOR_PUT: return flag | (below ^ color);
    case OR_PUT: return flag | below | color;
    case AND_PUT: return flag | (below & color);
    default: return flag | (~color & all);
    }
}

/* ---- Keys and mouse, called by the window ---- */

static __inline void penguin_bgi_push(penguin_bgi_state *state, int key)
{
    int next = (state->key_write + 1) & 255;
    if (next == state->key_read) return; /* full: drop, as a keyboard buffer does */
    state->keys[state->key_write] = (unsigned char)key;
    penguin_bgi_set(&state->key_write, next);
    penguin_bgi_key_signal(state);
}

static __inline void penguin_bgi_mouse(penguin_bgi_state *state, unsigned message, int x, int y)
{
    int kind = (int)(message - WM_MOUSEFIRST);
    int next;
    state->mouse_x = x; state->mouse_y = y;
    if (state->mouse[kind].handler) state->mouse[kind].handler(x, y);
    if (!state->mouse[kind].queued) penguin_bgi_set(&state->mouse[kind].read, state->mouse[kind].write);
    next = (state->mouse[kind].write + 1) % PENGUIN_BGI_CLICKS;
    if (next == state->mouse[kind].read) return; /* full */
    state->mouse[kind].at[state->mouse[kind].write].x = x;
    state->mouse[kind].at[state->mouse[kind].write].y = y;
    penguin_bgi_set(&state->mouse[kind].write, next);
}

/* ---- Canvas helpers ---- */

static __inline int penguin_bgi_ready(void)
{
    if (penguin_bgi.pixels) return 1;
    penguin_bgi_error = grNoInitGraph;
    return 0;
}

/* BGI coordinates are 16 bit; this also keeps the arithmetic below in range. */
static __inline int penguin_bgi_limit(int value)
{
    return value < -32768 ? -32768 : value > 32767 ? 32767 : value;
}

/* Viewport coordinates to a canvas byte, or NULL when clipped. */
static __inline unsigned *penguin_bgi_at(int x, int y)
{
    x += penguin_bgi.view_left;
    y += penguin_bgi.view_top;
    if (x < 0 || y < 0 || x >= penguin_bgi.width || y >= penguin_bgi.height) return NULL;
    if (penguin_bgi.view_clip && (x < penguin_bgi.view_left || x > penguin_bgi.view_right ||
                                  y < penguin_bgi.view_top || y > penguin_bgi.view_bottom)) return NULL;
    return penguin_bgi.pixels + (size_t)y * penguin_bgi.stride + x;
}

static __inline void penguin_bgi_plot(int x, int y, unsigned color)
{
    unsigned *pixel = penguin_bgi_at(x, y);
    if (pixel) *pixel = color;
}
/* A pixel of a straight line: setwritemode applies only to these. */
static __inline void penguin_bgi_line_plot(int x, int y)
{
    unsigned *pixel = penguin_bgi_at(x, y);
    if (pixel) *pixel = penguin_bgi_combine(*pixel, penguin_bgi.color, penguin_bgi.write_mode);
}

static __inline unsigned penguin_bgi_fill_at(int x, int y)
{
    static const unsigned char patterns[12][8] = {
        {0, 0, 0, 0, 0, 0, 0, 0},                                 /* empty */
        {0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF},         /* solid */
        {0xFF, 0xFF, 0, 0, 0xFF, 0xFF, 0, 0},                     /* horizontal lines */
        {0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80},         /* / */
        {0x83, 0x07, 0x0E, 0x1C, 0x38, 0x70, 0xE0, 0xC1},         /* thick / */
        {0xC1, 0xE0, 0x70, 0x38, 0x1C, 0x0E, 0x07, 0x83},         /* thick \ */
        {0x80, 0x40, 0x20, 0x10, 0x08, 0x04, 0x02, 0x01},         /* \ */
        {0xFF, 0x88, 0x88, 0x88, 0xFF, 0x88, 0x88, 0x88},         /* hatch */
        {0x81, 0x42, 0x24, 0x18, 0x18, 0x24, 0x42, 0x81},         /* cross hatch */
        {0xCC, 0x33, 0xCC, 0x33, 0xCC, 0x33, 0xCC, 0x33},         /* interleave */
        {0x80, 0, 0x08, 0, 0x80, 0, 0x08, 0},                     /* wide dots */
        {0x88, 0, 0x22, 0, 0x88, 0, 0x22, 0}                      /* close dots */
    };
    const unsigned char *pattern = penguin_bgi.fill_style == USER_FILL ? penguin_bgi.fill_pattern : patterns[penguin_bgi.fill_style];
    return pattern[y & 7] >> (7 - (x & 7)) & 1 ? penguin_bgi.fill_color : penguin_bgi.background;
}

static __inline void penguin_bgi_changed(void) { penguin_bgi_set(&penguin_bgi.dirty, 1); }

/* last: 0 leaves the end to the next side, so XOR_PUT does not erase corners. */
static __inline void penguin_bgi_side(int x1, int y1, int x2, int y2, int last)
{
    static const unsigned patterns[4] = {0xFFFF, 0xCCCC, 0xFC78, 0xF8F8};
    unsigned pattern = penguin_bgi.line_style == USERBIT_LINE ? (unsigned)penguin_bgi.line_pattern : patterns[penguin_bgi.line_style];
    int dx, dy, sx, sy, error, twice, step = 0;
    x1 = penguin_bgi_limit(x1); y1 = penguin_bgi_limit(y1);
    x2 = penguin_bgi_limit(x2); y2 = penguin_bgi_limit(y2);
    dx = x2 > x1 ? x2 - x1 : x1 - x2; dy = y2 > y1 ? y2 - y1 : y1 - y2;
    sx = x1 < x2 ? 1 : -1; sy = y1 < y2 ? 1 : -1;
    error = dx - dy;
    for (;;) {
        if (!last && x1 == x2 && y1 == y2) break;
        if (pattern >> (15 - (step++ & 15)) & 1) {
            penguin_bgi_line_plot(x1, y1);
            if (penguin_bgi.line_width == THICK_WIDTH) {
                int across = dx >= dy; /* widen at right angles to the line */
                penguin_bgi_line_plot(x1 - !across, y1 - across);
                penguin_bgi_line_plot(x1 + !across, y1 + across);
            }
        }
        if (x1 == x2 && y1 == y2) break;
        twice = 2 * error;
        if (twice > -dy) { error -= dy; x1 += sx; }
        if (twice < dx) { error += dx; y1 += sy; }
    }
}
static __inline void penguin_bgi_line(int x1, int y1, int x2, int y2) { penguin_bgi_side(x1, y1, x2, y2, 1); }

/* Angles in degrees, counterclockwise from the right, as BGI defines them. */
static __inline void penguin_bgi_curve(int x, int y, int start, int end, int rx, int ry)
{
    const double degree = 3.14159265358979323846 / 180;
    int steps, i, thick = penguin_bgi.line_width == THICK_WIDTH;
    x = penguin_bgi_limit(x); y = penguin_bgi_limit(y);
    rx = penguin_bgi_limit(rx); ry = penguin_bgi_limit(ry);
    if (rx < 0 || ry < 0) { penguin_bgi_error = grError; return; }
    if (end - (long long)start >= 360 || end - (long long)start <= -360) { start = 0; end = 360; }
    start %= 360; end %= 360;
    if (end <= start) end += 360;
    steps = (rx > ry ? rx : ry) * 8 + 8;
    penguin_bgi.arc.x = x; penguin_bgi.arc.y = y;
    penguin_bgi.arc.xstart = x + (int)__builtin_floor(rx * __builtin_cos(start * degree) + .5);
    penguin_bgi.arc.ystart = y - (int)__builtin_floor(ry * __builtin_sin(start * degree) + .5);
    penguin_bgi.arc.xend = x + (int)__builtin_floor(rx * __builtin_cos(end * degree) + .5);
    penguin_bgi.arc.yend = y - (int)__builtin_floor(ry * __builtin_sin(end * degree) + .5);
    for (i = 0; i <= steps; i++) {
        double angle = (start + (double)(end - start) * i / steps) * degree;
        /* builtins: <math.h> would add global names such as y1 to the program */
        int px = x + (int)__builtin_floor(rx * __builtin_cos(angle) + .5);
        int py = y - (int)__builtin_floor(ry * __builtin_sin(angle) + .5);
        penguin_bgi_plot(px, py, penguin_bgi.color);
        if (thick) {
            penguin_bgi_plot(px - 1, py, penguin_bgi.color); penguin_bgi_plot(px + 1, py, penguin_bgi.color);
            penguin_bgi_plot(px, py - 1, penguin_bgi.color); penguin_bgi_plot(px, py + 1, penguin_bgi.color);
        }
    }
}

/* The font of settextstyle */
static __inline penguin_bgi_typeface penguin_bgi_face(void)
{
    /* Stroked fonts: size 4 is the design size, as in the BGI manual. */
    static const int stroked[11] = {32, 19, 21, 24, 32, 43, 53, 64, 80, 96, 128};
    penguin_bgi_typeface face;
    __builtin_memset(&face, 0, sizeof(face));
    face.bold = penguin_bgi.font == BOLD_FONT;
    face.vertical = penguin_bgi.direction == VERT_DIR;
    if (penguin_bgi.font == DEFAULT_FONT) {
        /* BGI uses 8x8 cells; 8x16 keeps its widths and stays readable. */
        int scale = penguin_bgi.char_size ? penguin_bgi.char_size : 1;
        face.height = 16 * scale; face.width = 8 * scale;
        face.fixed = 1;
        /* Penguin ships Liberation, so text looks the same on every system. */
        face.name = "Liberation Mono";
        return face;
    }
    face.sans = penguin_bgi.font == SANS_SERIF_FONT || penguin_bgi.font == SMALL_FONT ||
                penguin_bgi.font == SIMPLEX_FONT || penguin_bgi.font == BOLD_FONT;
    face.height = stroked[penguin_bgi.char_size];
    if (penguin_bgi.char_size == USER_CHAR_SIZE) face.height = penguin_bgi_scale(face.height, penguin_bgi.mult_y, penguin_bgi.div_y);
    if (penguin_bgi.font == SMALL_FONT) face.height = face.height / 2 > 10 ? face.height / 2 : 10;
    if (face.height < 1) face.height = 1;
    if (penguin_bgi.char_size == USER_CHAR_SIZE) face.width = -1; /* apart from the height: see penguin_bgi_user_width */
    face.italic = penguin_bgi.font == SCRIPT_FONT || penguin_bgi.font == TRIPLEX_SCR_FONT;
    face.name = penguin_bgi.font > BOLD_FONT ? penguin_bgi_program.fonts[penguin_bgi.font - BOLD_FONT - 1]
              : face.sans ? "Liberation Sans" : "Liberation Serif";
    return face;
}
/* setusercharsize: the average width to ask for, from the natural one */
static __inline int penguin_bgi_user_width(const penguin_bgi_state *state, int average)
{
    int width = penguin_bgi_scale(penguin_bgi_scale(average, state->div_y, state->mult_y), state->mult_x, state->div_x);
    return width > 0 ? width : 1;
}

static __inline void penguin_bgi_measure(const char *text, int *width, int *height)
{
    penguin_bgi_typeface face;
    *width = *height = 0;
    if (!penguin_bgi_ready() || !text) return;
    face = penguin_bgi_face();
    if (!penguin_bgi_layout(&penguin_bgi, &face, *text ? text : " ", width, height)) return;
    penguin_bgi_stamp(&penguin_bgi, 0, 0, 0);
    if (!*text) *width = 0;
}

static __inline void penguin_bgi_text(int x, int y, const char *text, int advance)
{
    penguin_bgi_typeface face;
    int width, height, across, down, row, column;
    if (!penguin_bgi_ready() || !text || !*text) return;
    face = penguin_bgi_face();
    if (!penguin_bgi_layout(&penguin_bgi, &face, text, &width, &height)) return;
    across = face.vertical ? height : width; down = face.vertical ? width : height;
    if (advance && !face.vertical && penguin_bgi.justify_x == LEFT_TEXT) penguin_bgi.x += width;
    x = penguin_bgi_limit(x); y = penguin_bgi_limit(y);
    if (penguin_bgi.justify_x == CENTER_TEXT) x -= across / 2; else if (penguin_bgi.justify_x == RIGHT_TEXT) x -= across;
    if (penguin_bgi.justify_y == CENTER_TEXT) y -= down / 2; else if (penguin_bgi.justify_y == BOTTOM_TEXT) y -= down;
    if (face.vertical) y += down; /* written upwards */
    penguin_bgi_stamp(&penguin_bgi, x + penguin_bgi.view_left, y + penguin_bgi.view_top, 1);
    for (row = 0; row < penguin_bgi.height; row++) {
        unsigned char *mask = penguin_bgi.mask + (size_t)row * penguin_bgi.stride;
        for (column = 0; column < penguin_bgi.width; column++)
            if (mask[column]) {
                mask[column] = 0;
                penguin_bgi_plot(column - penguin_bgi.view_left, row - penguin_bgi.view_top, penguin_bgi.color);
            }
    }
    penguin_bgi_changed();
}

/* ---- BGI calls ---- */

static __inline int graphresult(void)
{
    int result = penguin_bgi_error;
    penguin_bgi_error = grOk;
    return result;
}

static __inline char *grapherrormsg(int error)
{
    const char *text;
    switch (error) {
    case grOk: text = "No error"; break;
    case grNoInitGraph: text = "Graphics not initialized (use initgraph)"; break;
    case grNoLoadMem: text = "Not enough memory or no window available"; break;
    case grNoFloodMem: text = "Not enough memory for flood fill"; break;
    case grNoFontMem: text = "Not enough memory to load font"; break;
    case grInvalidMode: text = "Invalid graphics mode"; break;
    case grError: text = "Invalid value for a graphics function"; break;
    case grInvalidFontNum: text = "Invalid font number"; break;
    case grInvalidDriver: text = "Invalid device driver (DOS drivers are not needed here)"; break;
    case grInvalidFont: text = "Invalid font file (DOS fonts are not needed here)"; break;
    default: text = "Unknown graphics error";
    }
    return (char *)text; /* BGI's type; do not write to it */
}

static __inline void penguin_bgi_close(penguin_bgi_state *state)
{
    int i;
    penguin_bgi_shut(state);
    for (i = 0; i < PENGUIN_BGI_PAGES; i++) __builtin_free(state->pages[i]);
    __builtin_memset(state, 0, sizeof(*state));
}
static __inline int penguin_bgi_window_ok(int id)
{
    return id >= 0 && id < PENGUIN_BGI_WINDOWS && penguin_bgi_program.windows[id].pixels;
}
/* Without arguments, every window. */
#ifdef __cplusplus
static __inline void closegraph(int id = ALL_WINDOWS)
{
    if (id == CURRENT_WINDOW) id = penguin_bgi_program.current;
    if (id != ALL_WINDOWS) {
        if (penguin_bgi_window_ok(id)) penguin_bgi_close(&penguin_bgi_program.windows[id]); else penguin_bgi_error = grNoInitGraph;
        return;
    }
#else
static __inline void closegraph(void)
{
    int id;
#endif
    for (id = 0; id < PENGUIN_BGI_WINDOWS; id++) penguin_bgi_close(&penguin_bgi_program.windows[id]);
    penguin_bgi_program.current = 0;
}
static __inline int getcurrentwindow(void)
{
    return penguin_bgi.pixels ? penguin_bgi_program.current : NO_CURRENT_WINDOW;
}
static __inline void setcurrentwindow(int id)
{
    if (penguin_bgi_window_ok(id)) penguin_bgi_program.current = id; else penguin_bgi_error = grNoInitGraph;
}

static __inline void setviewport(int left, int top, int right, int bottom, int clip)
{
    if (!penguin_bgi_ready()) return;
    if (left < 0 || top < 0 || right < left || bottom < top || right >= penguin_bgi.width || bottom >= penguin_bgi.height) {
        penguin_bgi_error = grError;
        return;
    }
    penguin_bgi.view_left = left; penguin_bgi.view_top = top;
    penguin_bgi.view_right = right; penguin_bgi.view_bottom = bottom;
    penguin_bgi.view_clip = clip != 0;
    penguin_bgi.x = penguin_bgi.y = 0;
}

static __inline void cleardevice(void)
{
    if (!penguin_bgi_ready()) return;
    {
        size_t i, total = (size_t)penguin_bgi.stride * penguin_bgi.height;
        for (i = 0; i < total; i++) penguin_bgi.pixels[i] = penguin_bgi.background;
    }
    penguin_bgi.x = penguin_bgi.y = 0;
    penguin_bgi_changed();
}

/* Back to the settings of a new window; the drawing stays. */
static __inline void graphdefaults(void)
{
    int i;
    if (!penguin_bgi_ready()) return;
    for (i = 0; i <= MAXCOLORS; i++) { penguin_bgi.palette[i] = penguin_bgi_default_color(i); penguin_bgi.palette_codes[i] = (signed char)i; }
    penguin_bgi.color = penguin_bgi.fill_color = WHITE;
    penguin_bgi.background = BLACK;
    penguin_bgi.fill_style = SOLID_FILL;
    __builtin_memset(penguin_bgi.fill_pattern, 0xFF, 8);
    penguin_bgi.line_style = SOLID_LINE; penguin_bgi.line_pattern = 0xFFFF;
    penguin_bgi.line_width = NORM_WIDTH;
    penguin_bgi.write_mode = COPY_PUT;
    penguin_bgi.font = DEFAULT_FONT; penguin_bgi.direction = HORIZ_DIR; penguin_bgi.char_size = 1;
    penguin_bgi.justify_x = LEFT_TEXT; penguin_bgi.justify_y = TOP_TEXT;
    penguin_bgi.mult_x = penguin_bgi.div_x = penguin_bgi.mult_y = penguin_bgi.div_y = 1;
    penguin_bgi.aspect_x = penguin_bgi.aspect_y = 10000;
    setviewport(0, 0, penguin_bgi.width - 1, penguin_bgi.height - 1, 1);
}

#ifdef PENGUIN_PROFILE /* compiled to be profiled */
#ifdef __cplusplus
extern "C"
#endif
int penguin_profile_write(void);
#endif

/* Each call opens one more window and makes it the current one. Returns its
 * number for setcurrentwindow, or -1. double_buffer: draw on a hidden page and
 * show it with swapbuffers. */
#ifdef __cplusplus
static __inline int initwindow(int width, int height, const char *title = "Penguin graphics", int left = 0, int top = 0,
                               bool double_buffer = false, bool exit_on_close = true)
#else
static __inline int initwindow(int width, int height, const char *title)
#endif
{
    int i, id = 0, pages = 1;
#ifndef __cplusplus
    const int left = 0, top = 0, double_buffer = 0, exit_on_close = 1;
#endif
    while (id < PENGUIN_BGI_WINDOWS && penguin_bgi_program.windows[id].pixels) id++;
    if (width < 1 || height < 1 || width > 8192 || height > 8192 || id == PENGUIN_BGI_WINDOWS) { penguin_bgi_error = grError; return -1; }
#ifdef PENGUIN_PROFILE
    penguin_bgi_program.save_profile = penguin_profile_write;
#endif
    penguin_bgi_program.current = id;
    penguin_bgi.width = width; penguin_bgi.height = height;
    penguin_bgi.stride = (width + 3) & ~3;
    penguin_bgi.left = left; penguin_bgi.top = top;
    penguin_bgi.exit_on_close = exit_on_close;
    penguin_bgi.double_buffer = double_buffer;
    penguin_bgi.mode = VGAHI;
    penguin_bgi_name(penguin_bgi.title, title ? title : "Penguin graphics", sizeof(penguin_bgi.title));
    for (i = 0; i < PENGUIN_BGI_PAGES; i++) {
        penguin_bgi.pages[i] = (unsigned *)__builtin_calloc((size_t)penguin_bgi.stride * height, sizeof(unsigned));
        pages = pages && penguin_bgi.pages[i];
    }
    if (pages) {
        penguin_bgi.active = double_buffer ? 1 : 0;
        penguin_bgi.pixels = penguin_bgi.pages[penguin_bgi.active];
        graphdefaults();
        pages = penguin_bgi_open(&penguin_bgi);
        penguin_bgi.dirty = 1;
    }
    if (!pages) {
        penguin_bgi_close(&penguin_bgi);
        penguin_bgi_program.current = 0;
        penguin_bgi_error = grNoLoadMem;
        return -1;
    }
    return id;
}

static __inline void detectgraph(int *driver, int *mode)
{
    if (driver) *driver = VGA;
    if (mode) *mode = VGAHI;
}

/* The path to the .BGI files is not needed. Drivers other than VGA get 640x480.
 * Unlike initwindow, it replaces whatever was open. */
static __inline void initgraph(int *driver, int *mode, const char *path)
{
    static const int heights[3] = {200, 350, 480};
    int height = 480;
    (void)path;
    if (driver && *driver == VGA && mode) {
        if (*mode < VGALO || *mode > VGAHI) { penguin_bgi_error = *driver = grInvalidMode; return; }
        height = heights[*mode];
    } else detectgraph(driver, mode);
    closegraph();
#ifdef __cplusplus
    if (initwindow(640, height) < 0) { if (driver) *driver = penguin_bgi_error; }
#else
    if (initwindow(640, height, NULL) < 0) { if (driver) *driver = penguin_bgi_error; }
#endif
    else if (mode) penguin_bgi.mode = *mode;
}

/* Back to the console; the drawing is kept but hidden. */
static __inline void restorecrtmode(void)
{
    if (penguin_bgi_ready()) penguin_bgi_show(&penguin_bgi, 0);
}

static __inline int getmaxx(void) { return penguin_bgi_ready() ? penguin_bgi.width - 1 : 0; }
static __inline int getmaxy(void) { return penguin_bgi_ready() ? penguin_bgi.height - 1 : 0; }
static __inline int getmaxcolor(void) { return 15; }

/* 0 to 15 (like a 4-bit card, only the low four bits count) or COLOR(r, g, b). */
static __inline void setcolor(int color) { if (penguin_bgi_ready()) penguin_bgi.color = penguin_bgi_code(color); }

/* Applies to the next cleardevice/clearviewport, not to what is already drawn. */
static __inline void setbkcolor(int color) { if (penguin_bgi_ready()) penguin_bgi.background = penguin_bgi_code(color); }

static __inline void setfillstyle(int style, int color)
{
    if (!penguin_bgi_ready()) return;
    if (style < EMPTY_FILL || style > USER_FILL) { penguin_bgi_error = grError; return; }
    penguin_bgi.fill_style = style;
    penguin_bgi.fill_color = penguin_bgi_code(color);
}

static __inline void setlinestyle(int style, unsigned pattern, int thickness)
{
    if (!penguin_bgi_ready()) return;
    if (style < SOLID_LINE || style > USERBIT_LINE || thickness < 0) { penguin_bgi_error = grError; return; }
    penguin_bgi.line_style = style;
    penguin_bgi.line_pattern = (int)(pattern & 0xFFFF);
    penguin_bgi.line_width = thickness > 1 ? THICK_WIDTH : NORM_WIDTH;
}

static __inline void settextstyle(int font, int direction, int char_size)
{
    if (!penguin_bgi_ready()) return;
    if (font < DEFAULT_FONT || font > BOLD_FONT + penguin_bgi_program.font_count) { penguin_bgi_error = grInvalidFontNum; return; }
    if (char_size < 0) { penguin_bgi_error = grError; return; }
    penguin_bgi.font = font;
    penguin_bgi.direction = direction == VERT_DIR ? VERT_DIR : HORIZ_DIR;
    penguin_bgi.char_size = char_size > 10 ? 10 : char_size;
}

static __inline void settextjustify(int horizontal, int vertical)
{
    if (!penguin_bgi_ready()) return;
    if (horizontal < 0 || horizontal > 2 || vertical < 0 || vertical > 2) { penguin_bgi_error = grError; return; }
    penguin_bgi.justify_x = horizontal;
    penguin_bgi.justify_y = vertical;
}

static __inline void clearviewport(void)
{
    int x, y;
    if (!penguin_bgi_ready()) return;
    for (y = penguin_bgi.view_top; y <= penguin_bgi.view_bottom; y++)
        for (x = penguin_bgi.view_left; x <= penguin_bgi.view_right; x++)
            penguin_bgi.pixels[(size_t)y * penguin_bgi.stride + x] = penguin_bgi.background;
    penguin_bgi.x = penguin_bgi.y = 0;
    penguin_bgi_changed();
}

static __inline void putpixel(int x, int y, int color)
{
    if (!penguin_bgi_ready()) return;
    penguin_bgi_plot(penguin_bgi_limit(x), penguin_bgi_limit(y), penguin_bgi_code(color));
    penguin_bgi_changed();
}

static __inline unsigned getpixel(int x, int y)
{
    unsigned *pixel = penguin_bgi_ready() ? penguin_bgi_at(penguin_bgi_limit(x), penguin_bgi_limit(y)) : NULL;
    return pixel ? *pixel : 0;
}

static __inline void moveto(int x, int y)
{
    if (!penguin_bgi_ready()) return;
    penguin_bgi.x = penguin_bgi_limit(x); penguin_bgi.y = penguin_bgi_limit(y);
}

static __inline void line(int x1, int y1, int x2, int y2)
{
    if (!penguin_bgi_ready()) return;
    penguin_bgi_line(x1, y1, x2, y2);
    penguin_bgi_changed();
}

static __inline void lineto(int x, int y)
{
    line(penguin_bgi.x, penguin_bgi.y, x, y);
    moveto(x, y);
}

static __inline void rectangle(int left, int top, int right, int bottom)
{
    if (!penguin_bgi_ready()) return;
    if (left == right || top == bottom) penguin_bgi_line(left, top, right, bottom);
    else {
        penguin_bgi_side(left, top, right, top, 0);
        penguin_bgi_side(right, top, right, bottom, 0);
        penguin_bgi_side(right, bottom, left, bottom, 0);
        penguin_bgi_side(left, bottom, left, top, 0);
    }
    penguin_bgi_changed();
}

static __inline void drawpoly(int count, const int *points)
{
    int i;
    if (!penguin_bgi_ready()) return;
    if (count < 1 || !points) { penguin_bgi_error = grError; return; }
    for (i = 0; i + 1 < count; i++) /* a closed shape ends where it began */
        penguin_bgi_side(points[2 * i], points[2 * i + 1], points[2 * i + 2], points[2 * i + 3],
                         i + 2 == count && (points[0] != points[2 * count - 2] || points[1] != points[2 * count - 1]));
    penguin_bgi_changed();
}

static __inline void bar(int left, int top, int right, int bottom)
{
    int x, y, swap;
    if (!penguin_bgi_ready()) return;
    left = penguin_bgi_limit(left); right = penguin_bgi_limit(right);
    top = penguin_bgi_limit(top); bottom = penguin_bgi_limit(bottom);
    if (left > right) { swap = left; left = right; right = swap; }
    if (top > bottom) { swap = top; top = bottom; bottom = swap; }
    /* Only the visible part: programs may pass huge bars. */
    if (left < -penguin_bgi.view_left) left = -penguin_bgi.view_left;
    if (top < -penguin_bgi.view_top) top = -penguin_bgi.view_top;
    if (right > penguin_bgi.width) right = penguin_bgi.width;
    if (bottom > penguin_bgi.height) bottom = penguin_bgi.height;
    for (y = top; y <= bottom; y++)
        for (x = left; x <= right; x++) penguin_bgi_plot(x, y, penguin_bgi_fill_at(x, y));
    penguin_bgi_changed();
}

static __inline void ellipse(int x, int y, int start, int end, int rx, int ry)
{
    if (!penguin_bgi_ready()) return;
    penguin_bgi_curve(x, y, start, end, rx, ry);
    penguin_bgi_changed();
}

/* setaspectratio: how much wider than tall a pixel is */
static __inline int penguin_bgi_vertical(int radius)
{
    return penguin_bgi.aspect_y ? penguin_bgi_scale(radius, penguin_bgi.aspect_x, penguin_bgi.aspect_y) : radius;
}
static __inline void arc(int x, int y, int start, int end, int radius) { ellipse(x, y, start, end, radius, penguin_bgi_vertical(radius)); }
static __inline void circle(int x, int y, int radius) { ellipse(x, y, 0, 360, radius, penguin_bgi_vertical(radius)); }

static __inline void fillellipse(int x, int y, int rx, int ry)
{
    int row, column, half;
    if (!penguin_bgi_ready()) return;
    x = penguin_bgi_limit(x); y = penguin_bgi_limit(y);
    rx = penguin_bgi_limit(rx); ry = penguin_bgi_limit(ry);
    if (rx < 0 || ry < 0) { penguin_bgi_error = grError; return; }
    for (row = -ry; row <= ry; row++) {
        double part = ry ? (double)row / ry : 0;
        half = (int)(rx * __builtin_sqrt(1 - part * part) + .5);
        for (column = x - half; column <= x + half; column++)
            penguin_bgi_plot(column, y + row, penguin_bgi_fill_at(column, y + row));
    }
    penguin_bgi_curve(x, y, 0, 360, rx, ry);
    penguin_bgi_changed();
}

/* Fills everything reachable without crossing the border color. */
static __inline void floodfill(int x, int y, int border_color)
{
    unsigned border = penguin_bgi_code(border_color), *start;
    size_t total, count = 0, position;
    unsigned char *seen;
    unsigned *stack;
    if (!penguin_bgi_ready()) return;
    start = penguin_bgi_at(penguin_bgi_limit(x), penguin_bgi_limit(y));
    if (!start || *start == border) return;
    total = (size_t)penguin_bgi.stride * penguin_bgi.height;
    seen = (unsigned char *)__builtin_calloc(1, total);
    stack = (unsigned *)__builtin_malloc(total * sizeof(unsigned)); /* each pixel enters once */
    if (seen && stack) {
        position = (size_t)(start - penguin_bgi.pixels);
        seen[position] = 1;
        stack[count++] = (unsigned)position;
        while (count) {
            static const int step[4][2] = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
            int i, cx, cy;
            position = stack[--count];
            cx = (int)(position % penguin_bgi.stride) - penguin_bgi.view_left;
            cy = (int)(position / penguin_bgi.stride) - penguin_bgi.view_top;
            penguin_bgi.pixels[position] = penguin_bgi_fill_at(cx, cy);
            for (i = 0; i < 4; i++) {
                unsigned *next = penguin_bgi_at(cx + step[i][0], cy + step[i][1]);
                if (!next || *next == border || seen[next - penguin_bgi.pixels]) continue;
                seen[next - penguin_bgi.pixels] = 1;
                stack[count++] = (unsigned)(next - penguin_bgi.pixels);
            }
        }
    } else penguin_bgi_error = grNoFloodMem;
    __builtin_free(seen);
    __builtin_free(stack);
    penguin_bgi_changed();
}

/* Image buffer: width and height as int, then one color code per pixel. */
static __inline unsigned imagesize(int left, int top, int right, int bottom)
{
    long long width = (right > left ? (long long)right - left : (long long)left - right) + 1;
    long long height = (bottom > top ? (long long)bottom - top : (long long)top - bottom) + 1;
    if (width > 8192 || height > 8192) { penguin_bgi_error = grError; return 0; }
    return (unsigned)(2 * sizeof(int) + width * height * sizeof(unsigned));
}

static __inline void getimage(int left, int top, int right, int bottom, void *image)
{
    int size[2], x, y, swap;
    unsigned *out = (unsigned *)((unsigned char *)image + sizeof(size));
    if (!penguin_bgi_ready()) return;
    if (!image || !imagesize(left, top, right, bottom)) { penguin_bgi_error = grError; return; }
    if (left > right) { swap = left; left = right; right = swap; }
    if (top > bottom) { swap = top; top = bottom; bottom = swap; }
    size[0] = right - left + 1; size[1] = bottom - top + 1;
    __builtin_memcpy(image, size, sizeof(size));
    for (y = 0; y < size[1]; y++)
        for (x = 0; x < size[0]; x++) *out++ = getpixel(left + x, top + y);
}

static __inline void putimage(int left, int top, const void *image, int operation)
{
    int size[2], x, y;
    const unsigned *in = (const unsigned *)((const unsigned char *)image + sizeof(size));
    if (!penguin_bgi_ready()) return;
    if (!image || operation < COPY_PUT || operation > NOT_PUT) { penguin_bgi_error = grError; return; }
    __builtin_memcpy(size, image, sizeof(size));
    if (size[0] < 1 || size[1] < 1 || size[0] > 8192 || size[1] > 8192) { penguin_bgi_error = grError; return; }
    left = penguin_bgi_limit(left); top = penguin_bgi_limit(top);
    for (y = 0; y < size[1]; y++)
        for (x = 0; x < size[0]; x++, in++) {
            unsigned *pixel = penguin_bgi_at(left + x, top + y);
            if (pixel) *pixel = penguin_bgi_combine(*pixel, penguin_bgi_code((int)*in), operation);
        }
    penguin_bgi_changed();
}

static __inline void outtextxy(int x, int y, const char *text) { penguin_bgi_text(x, y, text, 0); }
static __inline void outtext(const char *text) { penguin_bgi_text(penguin_bgi.x, penguin_bgi.y, text, 1); }

static __inline int textheight(const char *text) { int width, height; penguin_bgi_measure(text, &width, &height); return height; }
static __inline int textwidth(const char *text) { int width, height; penguin_bgi_measure(text, &width, &height); return width; }

/* ---- More shapes ---- */

static __inline void moverel(int dx, int dy) { moveto(penguin_bgi.x + penguin_bgi_limit(dx), penguin_bgi.y + penguin_bgi_limit(dy)); }
static __inline void linerel(int dx, int dy) { lineto(penguin_bgi.x + penguin_bgi_limit(dx), penguin_bgi.y + penguin_bgi_limit(dy)); }

/* A bar with depth, drawn up and to the right; top closes it. */
static __inline void bar3d(int left, int top, int right, int bottom, int depth, int top_flag)
{
    int up = depth * 3 / 4;
    if (!penguin_bgi_ready()) return;
    bar(left, top, right, bottom);
    rectangle(left, top, right, bottom);
    if (!depth) return;
    penguin_bgi_line(right, bottom, right + depth, bottom - up);
    penguin_bgi_line(right + depth, bottom - up, right + depth, top - up);
    if (top_flag) {
        penguin_bgi_line(right + depth, top - up, left + depth, top - up);
        penguin_bgi_line(left + depth, top - up, left, top);
        penguin_bgi_line(right, top, right + depth, top - up);
    }
    penguin_bgi_changed();
}

/* Even-odd fill, row by row through the middle of each pixel, then the outline. */
static __inline void fillpoly(int count, const int *points)
{
    int i, j, x, y, first, last, crossings, *at;
    if (!penguin_bgi_ready()) return;
    if (count < 2 || !points) { penguin_bgi_error = grError; return; }
    at = (int *)__builtin_malloc((size_t)count * sizeof(int));
    if (!at) { penguin_bgi_error = grNoScanMem; return; }
    first = penguin_bgi.height; last = -penguin_bgi.view_top;
    for (i = 0; i < count; i++) {
        if (points[2 * i + 1] < first) first = points[2 * i + 1];
        if (points[2 * i + 1] > last) last = points[2 * i + 1];
    }
    if (first < -penguin_bgi.view_top) first = -penguin_bgi.view_top;
    if (last > penguin_bgi.height) last = penguin_bgi.height;
    for (y = first; y <= last; y++) {
        crossings = 0;
        for (i = 0; i < count; i++) {
            double x1 = points[2 * i], y1 = points[2 * i + 1], x2, y2;
            j = i + 1 < count ? i + 1 : 0;
            x2 = points[2 * j]; y2 = points[2 * j + 1];
            if ((y1 <= y && y2 > y) || (y2 <= y && y1 > y))
                at[crossings++] = penguin_bgi_limit((int)__builtin_floor(x1 + (y - y1) * (x2 - x1) / (y2 - y1) + .5));
        }
        for (i = 1; i < crossings; i++) { /* few per row */
            int value = at[i];
            for (j = i; j > 0 && at[j - 1] > value; j--) at[j] = at[j - 1];
            at[j] = value;
        }
        for (i = 0; i + 1 < crossings; i += 2)
            for (x = at[i]; x <= at[i + 1]; x++) penguin_bgi_plot(x, y, penguin_bgi_fill_at(x, y));
    }
    __builtin_free(at);
    for (i = 0; i < count; i++) {
        j = i + 1 < count ? i + 1 : 0;
        penguin_bgi_side(points[2 * i], points[2 * i + 1], points[2 * j], points[2 * j + 1], 0);
    }
    penguin_bgi_changed();
}

/* A slice of an ellipse, filled and outlined. */
static __inline void sector(int x, int y, int start, int end, int rx, int ry)
{
    const double degree = 3.14159265358979323846 / 180;
    int row, column, whole = end - (long long)start >= 360 || end - (long long)start <= -360;
    if (!penguin_bgi_ready()) return;
    x = penguin_bgi_limit(x); y = penguin_bgi_limit(y);
    rx = penguin_bgi_limit(rx); ry = penguin_bgi_limit(ry);
    if (rx < 0 || ry < 0) { penguin_bgi_error = grError; return; }
    if (whole) { fillellipse(x, y, rx, ry); return; }
    start = (start % 360 + 360) % 360; end = (end % 360 + 360) % 360;
    if (end <= start) end += 360;
    for (row = -ry; row <= ry; row++)
        for (column = -rx; column <= rx; column++) {
            double across = rx ? (double)column / rx : 0, down = ry ? (double)row / ry : 0, angle;
            if (across * across + down * down > 1) continue;
            angle = __builtin_atan2(-down, across) / degree; /* the angle BGI uses for ellipses */
            while (angle < start) angle += 360;
            if (angle <= end) penguin_bgi_plot(x + column, y + row, penguin_bgi_fill_at(x + column, y + row));
        }
    penguin_bgi_curve(x, y, start, end, rx, ry);
    penguin_bgi_line(x, y, penguin_bgi.arc.xstart, penguin_bgi.arc.ystart);
    penguin_bgi_line(x, y, penguin_bgi.arc.xend, penguin_bgi.arc.yend);
    penguin_bgi_changed();
}
static __inline void pieslice(int x, int y, int start, int end, int radius) { sector(x, y, start, end, radius, penguin_bgi_vertical(radius)); }

/* ---- Pages and double buffering ---- */

static __inline void setactivepage(int page)
{
    if (!penguin_bgi_ready()) return;
    if (page < 0 || page >= PENGUIN_BGI_PAGES) { penguin_bgi_error = grError; return; }
    penguin_bgi.active = page;
    penguin_bgi.pixels = penguin_bgi.pages[page];
}
static __inline void setvisualpage(int page)
{
    if (!penguin_bgi_ready()) return;
    if (page < 0 || page >= PENGUIN_BGI_PAGES) { penguin_bgi_error = grError; return; }
    penguin_bgi.visible = page;
    penguin_bgi_changed();
}
static __inline int getactivepage(void) { return penguin_bgi_ready() ? penguin_bgi.active : 0; }
static __inline int getvisualpage(void) { return penguin_bgi_ready() ? penguin_bgi.visible : 0; }
/* Shows what was drawn and goes on drawing in the page that was visible. */
static __inline void swapbuffers(void)
{
    int shown = getvisualpage();
    setvisualpage(getactivepage());
    setactivepage(shown);
}
/* The window follows the drawing by itself; setrefreshingbgi(0) waits for these. */
static __inline void refreshbgi(int left, int top, int right, int bottom)
{
    if (penguin_bgi_ready()) penguin_bgi_redraw(&penguin_bgi, left + penguin_bgi.view_left, top + penguin_bgi.view_top,
                                                right + penguin_bgi.view_left + 1, bottom + penguin_bgi.view_top + 1);
}
static __inline void refreshallbgi(void)
{
    if (penguin_bgi_ready()) penguin_bgi_redraw(&penguin_bgi, 0, 0, penguin_bgi.width, penguin_bgi.height);
}
static __inline int getrefreshingbgi(void) { return penguin_bgi_ready() && !penguin_bgi.manual; }
static __inline void setrefreshingbgi(int automatic)
{
    if (!penguin_bgi_ready()) return;
    if (!automatic && penguin_bgi_set(&penguin_bgi.dirty, 0)) refreshallbgi(); /* what was drawn before must show */
    penguin_bgi_set(&penguin_bgi.manual, !automatic);
}

/* ---- Mouse: kind is WM_LBUTTONDOWN, WM_MOUSEMOVE... ---- */

static __inline int penguin_bgi_kind(int kind)
{
    if (!penguin_bgi_ready()) return -1;
    if (kind < WM_MOUSEFIRST || kind > WM_MOUSELAST) { penguin_bgi_error = grError; return -1; }
    return kind - WM_MOUSEFIRST;
}
static __inline int mousex(void) { return penguin_bgi_ready() ? penguin_bgi.mouse_x - penguin_bgi.view_left : 0; }
static __inline int mousey(void) { return penguin_bgi_ready() ? penguin_bgi.mouse_y - penguin_bgi.view_top : 0; }
static __inline int ismouseclick(int kind)
{
    int i = penguin_bgi_kind(kind);
    return i >= 0 && penguin_bgi.mouse[i].read != penguin_bgi.mouse[i].write;
}
/* The oldest event of that kind, removed; NO_CLICK when there is none. */
static __inline void penguin_bgi_click(int kind, int *x, int *y)
{
    int i = penguin_bgi_kind(kind);
    if (x) *x = NO_CLICK;
    if (y) *y = NO_CLICK;
    if (i < 0 || penguin_bgi.mouse[i].read == penguin_bgi.mouse[i].write) return;
    if (x) *x = (int)penguin_bgi.mouse[i].at[penguin_bgi.mouse[i].read].x - penguin_bgi.view_left;
    if (y) *y = (int)penguin_bgi.mouse[i].at[penguin_bgi.mouse[i].read].y - penguin_bgi.view_top;
    penguin_bgi_set(&penguin_bgi.mouse[i].read, (penguin_bgi.mouse[i].read + 1) % PENGUIN_BGI_CLICKS);
}
#ifdef __cplusplus
static __inline void getmouseclick(int kind, int &x, int &y) { penguin_bgi_click(kind, &x, &y); }
#else
static __inline void getmouseclick(int kind, int *x, int *y) { penguin_bgi_click(kind, x, y); }
#endif
static __inline void clearmouseclick(int kind)
{
    int i = penguin_bgi_kind(kind);
    if (i >= 0) penguin_bgi_set(&penguin_bgi.mouse[i].read, penguin_bgi.mouse[i].write);
}
/* The function runs in the window's thread, at any point of the program. */
static __inline void registermousehandler(int kind, void handler(int, int))
{
    int i = penguin_bgi_kind(kind);
    if (i >= 0) penguin_bgi.mouse[i].handler = handler;
}
#ifdef __cplusplus
static __inline void setmousequeuestatus(int kind, bool status = true)
#else
static __inline void setmousequeuestatus(int kind, int status)
#endif
{
    int i = penguin_bgi_kind(kind);
    if (i >= 0) penguin_bgi.mouse[i].queued = status;
}

/* ---- Asking for the current settings ---- */

static __inline int getcolor(void) { return penguin_bgi_ready() ? (int)penguin_bgi.color : 0; }
static __inline int getbkcolor(void) { return penguin_bgi_ready() ? (int)penguin_bgi.background : 0; }
static __inline int getx(void) { return penguin_bgi_ready() ? penguin_bgi.x : 0; }
static __inline int gety(void) { return penguin_bgi_ready() ? penguin_bgi.y : 0; }
static __inline void getviewsettings(struct viewporttype *view)
{
    if (!penguin_bgi_ready() || !view) return;
    view->left = penguin_bgi.view_left; view->top = penguin_bgi.view_top;
    view->right = penguin_bgi.view_right; view->bottom = penguin_bgi.view_bottom; view->clip = penguin_bgi.view_clip;
}
static __inline void getaspectratio(int *x, int *y)
{
    if (!penguin_bgi_ready()) return;
    if (x) *x = penguin_bgi.aspect_x;
    if (y) *y = penguin_bgi.aspect_y;
}
static __inline void setaspectratio(int x, int y)
{
    if (!penguin_bgi_ready()) return;
    if (x < 1 || y < 1) { penguin_bgi_error = grError; return; }
    penguin_bgi.aspect_x = x; penguin_bgi.aspect_y = y;
}
static __inline void getarccoords(struct arccoordstype *arc) { if (penguin_bgi_ready() && arc) *arc = penguin_bgi.arc; }
static __inline void getlinesettings(struct linesettingstype *line)
{
    if (!penguin_bgi_ready() || !line) return;
    line->linestyle = penguin_bgi.line_style; line->upattern = (unsigned)penguin_bgi.line_pattern;
    line->thickness = penguin_bgi.line_width;
}
static __inline void gettextsettings(struct textsettingstype *text)
{
    if (!penguin_bgi_ready() || !text) return;
    text->font = penguin_bgi.font; text->direction = penguin_bgi.direction; text->charsize = penguin_bgi.char_size;
    text->horiz = penguin_bgi.justify_x; text->vert = penguin_bgi.justify_y;
}
static __inline void getfillsettings(struct fillsettingstype *fill)
{
    if (!penguin_bgi_ready() || !fill) return;
    fill->pattern = penguin_bgi.fill_style; fill->color = (int)penguin_bgi.fill_color;
}
static __inline void getfillpattern(char *pattern) { if (penguin_bgi_ready() && pattern) __builtin_memcpy(pattern, penguin_bgi.fill_pattern, 8); }
static __inline void setfillpattern(const char *pattern, int color)
{
    if (!penguin_bgi_ready()) return;
    if (!pattern) { penguin_bgi_error = grError; return; }
    __builtin_memcpy(penguin_bgi.fill_pattern, pattern, 8);
    penguin_bgi.fill_style = USER_FILL;
    penguin_bgi.fill_color = penguin_bgi_code(color);
}
/* COPY_PUT or XOR_PUT, for straight lines, rectangles and polygons. */
static __inline void setwritemode(int mode)
{
    if (!penguin_bgi_ready()) return;
    if (mode < COPY_PUT || mode > NOT_PUT) { penguin_bgi_error = grError; return; }
    penguin_bgi.write_mode = mode;
}

/* ---- Palette: changes at once what is already drawn with colors 0 to 15 ---- */

static __inline struct palettetype *getdefaultpalette(void)
{
    static struct palettetype palette;
    int i;
    palette.size = MAXCOLORS + 1;
    for (i = 0; i <= MAXCOLORS; i++) palette.colors[i] = (signed char)i;
    return &palette;
}
static __inline int getpalettesize(void) { return MAXCOLORS + 1; }
static __inline void getpalette(struct palettetype *palette)
{
    if (!penguin_bgi_ready() || !palette) return;
    palette->size = MAXCOLORS + 1;
    __builtin_memcpy(palette->colors, penguin_bgi.palette_codes, sizeof(palette->colors));
}
static __inline void setpalette(int number, int color)
{
    if (!penguin_bgi_ready()) return;
    if (!IS_BGI_COLOR(number)) { penguin_bgi_error = grError; return; }
    penguin_bgi.palette[number] = IS_RGB_COLOR(color) ? (unsigned)color & 0xFFFFFF : penguin_bgi_default_color(color);
    penguin_bgi.palette_codes[number] = (signed char)(IS_RGB_COLOR(color) ? number : color & 15);
    penguin_bgi_changed();
}
static __inline void setallpalette(const struct palettetype *palette)
{
    int i;
    if (!penguin_bgi_ready()) return;
    if (!palette || palette->size > MAXCOLORS + 1) { penguin_bgi_error = grError; return; }
    for (i = 0; i < palette->size; i++) if (palette->colors[i] >= 0) setpalette(i, palette->colors[i]); /* -1: unchanged */
}
static __inline void setrgbpalette(int number, int red, int green, int blue) { setpalette(number, COLOR(red, green, blue)); }

/* ---- Text sizes and fonts ---- */

static __inline void setusercharsize(int mult_x, int div_x, int mult_y, int div_y)
{
    if (!penguin_bgi_ready()) return;
    if (mult_x < 1 || div_x < 1 || mult_y < 1 || div_y < 1) { penguin_bgi_error = grError; return; }
    penguin_bgi.mult_x = mult_x; penguin_bgi.div_x = div_x;
    penguin_bgi.mult_y = mult_y; penguin_bgi.div_y = div_y;
    penguin_bgi.char_size = USER_CHAR_SIZE;
}
/* The name of a system font; returns the number for settextstyle. */
static __inline int installuserfont(const char *name)
{
    if (!name || !*name || penguin_bgi_program.font_count == PENGUIN_BGI_FONTS) { penguin_bgi_error = grError; return grError; }
    penguin_bgi_name(penguin_bgi_program.fonts[penguin_bgi_program.font_count], name, PENGUIN_BGI_FACE);
    return BOLD_FONT + ++penguin_bgi_program.font_count;
}
/* DOS drivers and fonts linked into the program cannot run here: these return
 * an error, and the compiler tells whoever calls them. Only ASCII in the text,
 * so that any terminal shows it. */
#define PENGUIN_BGI_DOS_ONLY __attribute__((deprecated( \
    "solo servia en DOS y aqui devuelve un error. Borra esta llamada: Penguin ya incluye el modo grafico y las letras " \
    "(DOS only, returns an error here. Remove this call: Penguin already includes the graphics mode and fonts)")))
PENGUIN_BGI_DOS_ONLY static __inline int registerbgidriver(void (*driver)(void)) { (void)driver; return penguin_bgi_error = grInvalidDriver; }
PENGUIN_BGI_DOS_ONLY static __inline int registerbgifont(void (*font)(void)) { (void)font; return penguin_bgi_error = grInvalidFont; }
PENGUIN_BGI_DOS_ONLY static __inline int installuserdriver(const char *name, int (*detect)(void)) { (void)name; (void)detect; return penguin_bgi_error = grInvalidDriver; }
/* The names old programs pass to them; without these, only an "undeclared" error would show. */
static __inline void EGAVGA_driver(void) {}
static __inline void CGA_driver(void) {}
static __inline void triplex_font(void) {}
static __inline void small_font(void) {}
static __inline void sansserif_font(void) {}
static __inline void gothic_font(void) {}
/* No fill needs this buffer; the previous size is returned, as in BGI. */
static __inline unsigned setgraphbufsize(unsigned size)
{
    unsigned previous = penguin_bgi_program.buffer_size ? penguin_bgi_program.buffer_size : 4096;
    penguin_bgi_program.buffer_size = size;
    return previous;
}

/* ---- Modes ---- */

static __inline char *getdrivername(void) { return (char *)"EGAVGA"; }
static __inline int getmaxmode(void) { return VGAHI; }
static __inline int getgraphmode(void) { return penguin_bgi_ready() ? penguin_bgi.mode : grNoInitGraph; }
static __inline char *getmodename(int mode)
{
    static const char *const names[3] = {"640 x 200 VGA", "640 x 350 VGA", "640 x 480 VGA"};
    if (mode < VGALO || mode > VGAHI) { penguin_bgi_error = grInvalidMode; return NULL; }
    return (char *)names[mode];
}
static __inline void getmoderange(int driver, int *low, int *high)
{
    static const signed char ranges[11][2] = {{0, 2}, {0, 4}, {0, 5}, {0, 1}, {0, 1}, {3, 3}, {0, 1}, {0, 0}, {0, 5}, {0, 2}, {0, 0}};
    int known = driver >= DETECT && driver <= PC3270;
    if (!known) penguin_bgi_error = grInvalidDriver;
    if (low) *low = known ? ranges[driver][0] : -1;
    if (high) *high = known ? ranges[driver][1] : -1;
}
/* Back from restorecrtmode, or another size: clears the drawing and the settings. */
static __inline void setgraphmode(int mode)
{
    int driver = VGA;
    if (!penguin_bgi_ready()) return;
    if (mode < VGALO || mode > VGAHI) { penguin_bgi_error = grInvalidMode; return; }
    if (mode != penguin_bgi.mode) { initgraph(&driver, &mode, NULL); return; }
    graphdefaults();
    cleardevice();
    penguin_bgi_show(&penguin_bgi, 1);
}

/* ---- Window information ---- */

static __inline int getwindowwidth(void) { return penguin_bgi_ready() ? penguin_bgi_outer(&penguin_bgi, 1) : 0; }   /* with its borders */
static __inline int getwindowheight(void) { return penguin_bgi_ready() ? penguin_bgi_outer(&penguin_bgi, 0) : 0; }
static __inline int getmaxwidth(void) { return penguin_bgi_screen(1); } /* largest that fits the screen */
static __inline int getmaxheight(void) { return penguin_bgi_screen(0); }
/* The drawing keeps its size when the user resizes the window. */
static __inline int isresizeevent(void) { return penguin_bgi_ready() && penguin_bgi.resized; }
static __inline void clearresizeevent(void) { if (penguin_bgi_ready()) penguin_bgi_set(&penguin_bgi.resized, 0); }
#ifdef __cplusplus
static __inline void showerrorbox(const char *message = NULL)
#else
static __inline void showerrorbox(const char *message)
#endif
{
    penguin_bgi_message(&penguin_bgi, message ? message : grapherrormsg(penguin_bgi_error));
}

/* ---- Image files and printer ---- */

/* A corner of the drawing as 0xRRGGBB, for files and the printer. NULL when it does not fit. */
static __inline unsigned *penguin_bgi_copy(int *left, int *top, int *right, int *bottom, int active, int *wide, int *high)
{
    const unsigned *page;
    unsigned *copy, *out;
    int x, y, width, height;
    if (!penguin_bgi_ready()) return NULL;
    page = penguin_bgi.pages[active ? penguin_bgi.active : penguin_bgi.visible];
    *left += penguin_bgi.view_left; *top += penguin_bgi.view_top;
    if (*left < 0) *left = 0;
    if (*top < 0) *top = 0;
    if (*right > penguin_bgi.width - 1 - penguin_bgi.view_left) *right = penguin_bgi.width - 1; else *right += penguin_bgi.view_left;
    if (*bottom > penguin_bgi.height - 1 - penguin_bgi.view_top) *bottom = penguin_bgi.height - 1; else *bottom += penguin_bgi.view_top;
    width = *right - *left + 1; height = *bottom - *top + 1;
    if (width < 1 || height < 1) { penguin_bgi_error = grError; return NULL; }
    copy = out = (unsigned *)__builtin_malloc((size_t)width * height * sizeof(unsigned));
    if (!copy) { penguin_bgi_error = grNoLoadMem; return NULL; }
    for (y = *top; y <= *bottom; y++)
        for (x = *left; x <= *right; x++) {
            unsigned c = penguin_bgi_shown(&penguin_bgi, page[(size_t)y * penguin_bgi.stride + x]);
            *out++ = (c & 255) << 16 | (c & 0xFF00) | (c >> 16 & 255);
        }
    *wide = width; *high = height;
    return copy;
}
/* Asks for a file name when the program gives none. */
static __inline int penguin_bgi_ask(const char *given, char *name, int save)
{
    if (!given) return penguin_bgi_dialog(&penguin_bgi, name, save);
    penguin_bgi_name(name, given, PENGUIN_BGI_PATH);
    return *name != 0;
}
/* Always a BMP file, whatever its extension. */
#ifdef __cplusplus
static __inline void writeimagefile(const char *file = NULL, int left = 0, int top = 0, int right = 0x7FFFFFFF, int bottom = 0x7FFFFFFF,
                                    bool active = true, void *unused = NULL)
#else
static __inline void writeimagefile(const char *file, int left, int top, int right, int bottom, int active, void *unused)
#endif
{
    int width, height, i, j;
    unsigned *copy, header[13] = {0};
    char name[PENGUIN_BGI_PATH];
    (void)unused;
    copy = penguin_bgi_copy(&left, &top, &right, &bottom, active, &width, &height);
    if (!copy) return;
    if (penguin_bgi_ask(file, name, 1)) {
        FILE *out = fopen(name, "wb");
        size_t pixels = (size_t)width * height;
        header[0] = 54 + (unsigned)(pixels * 4); header[2] = 54; header[3] = 40;
        header[4] = (unsigned)width; header[5] = (unsigned)-height; header[6] = 1 | 32 << 16;
        i = out && fwrite("BM", 1, 2, out) == 2 && fwrite(header, 4, 13, out) == 13 && fwrite(copy, 4, pixels, out) == pixels;
        j = out ? fclose(out) : 1;
        if (!i || j) penguin_bgi_error = grIOerror;
    }
    __builtin_free(copy);
}
/* BMP, GIF, JPEG or PNG, stretched to the rectangle. Without right and bottom,
 * at its own size. */
#ifdef __cplusplus
static __inline void readimagefile(const char *file = NULL, int left = 0, int top = 0, int right = 0x7FFFFFFF, int bottom = 0x7FFFFFFF)
#else
static __inline void readimagefile(const char *file, int left, int top, int right, int bottom)
#endif
{
    char name[PENGUIN_BGI_PATH];
    int x, y, width, height, wide, high;
    unsigned *image;
    if (!penguin_bgi_ready() || !penguin_bgi_ask(file, name, 0)) return;
    image = penguin_bgi_load(name, &width, &height);
    if (!image) { penguin_bgi_error = grFileNotFound; return; }
    wide = right == 0x7FFFFFFF ? width : penguin_bgi_limit(right) - penguin_bgi_limit(left) + 1;
    high = bottom == 0x7FFFFFFF ? height : penguin_bgi_limit(bottom) - penguin_bgi_limit(top) + 1;
    if (wide < 1 || high < 1 || wide > 16384 || high > 16384) penguin_bgi_error = grError;
    else for (y = 0; y < high; y++)
        for (x = 0; x < wide; x++) {
            unsigned c = image[(size_t)((long long)y * height / high) * width + (size_t)((long long)x * width / wide)];
            penguin_bgi_plot(penguin_bgi_limit(left) + x, penguin_bgi_limit(top) + y,
                             0x03000000 | (c >> 16 & 255) | (c & 0xFF00) | (c & 255) << 16);
        }
    __builtin_free(image);
    penguin_bgi_changed();
}
/* Asks for a printer; sizes in inches. */
#ifdef __cplusplus
static __inline void printimage(const char *title = NULL, double width_inches = 7, double border_left_inches = .75, double border_top_inches = .75,
                                int left = 0, int top = 0, int right = 0x7FFFFFFF, int bottom = 0x7FFFFFFF, bool active = true, void *unused = NULL)
#else
static __inline void printimage(const char *title, double width_inches, double border_left_inches, double border_top_inches,
                                int left, int top, int right, int bottom, int active, void *unused)
#endif
{
    int width, height;
    unsigned *copy = penguin_bgi_copy(&left, &top, &right, &bottom, active, &width, &height);
    (void)unused;
    if (!copy) return;
    if (!penguin_bgi_print(&penguin_bgi, copy, width, height, title ? title : penguin_bgi.title, width_inches, border_left_inches, border_top_inches))
        penguin_bgi_error = grIOerror;
    __builtin_free(copy);
}

/* ---- bgiout: << like cout, then outstream or outstreamxy draws it ---- */

#ifdef __cplusplus
extern "C++" {
inline std::ostringstream &penguin_bgi_stream() { static std::ostringstream stream; return stream; }
static std::ostringstream &bgiout = penguin_bgi_stream();
inline void outstreamxy(int x, int y, std::ostringstream &out = penguin_bgi_stream())
{
    std::string text = out.str(), line;
    std::istringstream lines(text);
    int height = textheight("X");
    while (std::getline(lines, line)) { outtextxy(x, y, line.c_str()); y += height; }
    out.str(""); out.clear();
}
inline void outstream(std::ostringstream &out = penguin_bgi_stream())
{
    std::string text = out.str();
    std::string::size_type start = 0, end;
    int left = getx();
    while ((end = text.find('\n', start)) != std::string::npos) {
        outtext(text.substr(start, end - start).c_str());
        moveto(left, gety() + textheight("X"));
        start = end + 1;
    }
    outtext(text.substr(start).c_str());
    out.str(""); out.clear();
}
}
#endif

static __inline void delay(int milliseconds) { if (milliseconds > 0) penguin_bgi_sleep(milliseconds); }

/* With a window open, keys come from it; otherwise from the console. */
static __inline int penguin_bgi_kbhit(void)
{
    return penguin_bgi.pixels ? penguin_bgi.key_read != penguin_bgi.key_write : _kbhit();
}

static __inline int penguin_bgi_getch(void)
{
    int key;
    if (!penguin_bgi.pixels) return _getch();
    while (penguin_bgi.key_read == penguin_bgi.key_write) penguin_bgi_key_wait(&penguin_bgi);
    key = penguin_bgi.keys[penguin_bgi.key_read];
    penguin_bgi_set(&penguin_bgi.key_read, (penguin_bgi.key_read + 1) & 255);
    return key;
}
/* Macros, because <conio.h> already declares both names. */
#undef getch
#undef kbhit
#define getch() penguin_bgi_getch()
#define kbhit() penguin_bgi_kbhit()
#endif
