/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. Own implementation of the BGI/WinBGIm calls for the
 * Windows target; no WinBGIm or Borland code. Differences: Compat/GRAPHICS-H.md.
 *
 * Header only, so no libbgi to link. Several source files of one program share
 * the state below. A second thread owns each window, so it stays alive while the
 * program computes; it copies the visible page to the screen about 60 times a
 * second. The canvas keeps color codes, not screen colors: 0 to 15 go through the
 * palette when shown, as on a real card, and COLOR(r, g, b) is shown as it is.
 */
#ifndef PENGUIN_WINDOWS_GRAPHICS_H
#define PENGUIN_WINDOWS_GRAPHICS_H
#pragma GCC system_header
#include <conio.h> /* before the getch/kbhit names below replace its own */
/* Only what is needed: leave windows.h and winsock2.h available afterwards. */
#include <windef.h>
#include <winbase.h>
#include <wingdi.h>
#include <winuser.h>
#include <winnls.h>
#include <commdlg.h> /* structures only: the library is loaded when a dialog is asked for */
#include <stdio.h>
#ifdef __cplusplus
#include <sstream>
#endif
#include "../../common/include/penguin/colors.h"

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

typedef struct {
    HWND window;
    HANDLE thread, ready, key_ready;
    DWORD thread_id;
    HDC dc;               /* text is drawn here first, then copied as the current color */
    HBITMAP bitmap;
    HGDIOBJ old_bitmap;
    BYTE *mask;           /* pixels of that bitmap */
    DWORD *pixels;        /* the active page: one color code per pixel */
    DWORD *pages[PENGUIN_BGI_PAGES];
    volatile int active, visible;
    int width, height, stride, left, top, exit_on_close, double_buffer;
    char title[128];
    volatile LONG dirty, manual, resized;
    COLORREF palette[MAXCOLORS + 1];
    signed char palette_codes[MAXCOLORS + 1];
    DWORD color, background, fill_color;
    int fill_style, line_style, line_pattern, line_width, write_mode;
    BYTE fill_pattern[8];
    int font, direction, char_size, justify_x, justify_y, mult_x, div_x, mult_y, div_y;
    int view_left, view_top, view_right, view_bottom, view_clip, x, y;
    int aspect_x, aspect_y, mode;
    struct arccoordstype arc;
    volatile LONG key_read, key_write;
    unsigned char keys[256];
    volatile int mouse_x, mouse_y;
    struct {
        void (*handler)(int, int);
        volatile LONG read, write;
        LONG queued;      /* keep every click, not just the last */
        POINT at[PENGUIN_BGI_CLICKS];
    } mouse[PENGUIN_BGI_BUTTONS];
} penguin_bgi_state;

typedef struct {
    penguin_bgi_state windows[PENGUIN_BGI_WINDOWS];
    volatile int current;
    int error;
    unsigned buffer_size;
    int font_count;
    char fonts[PENGUIN_BGI_FONTS][LF_FACESIZE];
} penguin_bgi_all;

#ifdef __cplusplus
extern "C" { __declspec(selectany) penguin_bgi_all penguin_bgi_program = {}; }
#else
__declspec(selectany) penguin_bgi_all penguin_bgi_program = {{{0}}};
#endif
/* The current window. The window threads use their own instead. */
#define penguin_bgi (penguin_bgi_program.windows[penguin_bgi_program.current])
#define penguin_bgi_error (penguin_bgi_program.error)

/* ---- Colors ---- */

static __inline DWORD penguin_bgi_code(int color)
{
    return IS_RGB_COLOR(color) ? (DWORD)color & 0x03FFFFFF : (DWORD)color & 15;
}
static __inline COLORREF penguin_bgi_default_color(int index)
{
    static const COLORREF colors[16] = {
        RGB(0, 0, 0), RGB(0, 0, 170), RGB(0, 170, 0), RGB(0, 170, 170),
        RGB(170, 0, 0), RGB(170, 0, 170), RGB(170, 85, 0), RGB(170, 170, 170),
        RGB(85, 85, 85), RGB(85, 85, 255), RGB(85, 255, 85), RGB(85, 255, 255),
        RGB(255, 85, 85), RGB(255, 85, 255), RGB(255, 255, 85), RGB(255, 255, 255)
    };
    return colors[index & 15];
}
static __inline COLORREF penguin_bgi_shown(const penguin_bgi_state *state, DWORD code)
{
    return code > MAXCOLORS ? code & 0xFFFFFF : state->pixels ? state->palette[code] : penguin_bgi_default_color((int)code);
}
/* The program's color as 0xBBGGRR, through the palette of the current window. */
static __inline int converttorgb(int color) { return (int)penguin_bgi_shown(&penguin_bgi, penguin_bgi_code(color)); }
/* Every RGB color can be shown. */
static __inline int getdisplaycolor(int color) { return (int)penguin_bgi_code(color); }

/* XOR_PUT and the others, on palette numbers or, when one is RGB, on RGB. */
static __inline DWORD penguin_bgi_combine(DWORD below, DWORD color, int operation)
{
    DWORD all = 15, flag = 0;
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

/* ---- Window thread ---- */

static __inline void penguin_bgi_header(BITMAPINFOHEADER *header, int width, int height, int bits)
{
    ZeroMemory(header, sizeof(*header));
    header->biSize = sizeof(*header);
    header->biWidth = width;
    header->biHeight = -height;
    header->biPlanes = 1;
    header->biBitCount = (WORD)bits;
}

static __inline void penguin_bgi_push(penguin_bgi_state *state, int key)
{
    LONG next = (state->key_write + 1) & 255;
    if (next == state->key_read) return; /* full: drop, as a keyboard buffer does */
    state->keys[state->key_write] = (unsigned char)key;
    InterlockedExchange(&state->key_write, next);
    SetEvent(state->key_ready);
}

static __inline void penguin_bgi_mouse(penguin_bgi_state *state, UINT message, LPARAM l)
{
    int kind = (int)(message - WM_MOUSEFIRST), x = (short)LOWORD(l), y = (short)HIWORD(l);
    LONG next;
    if (message == WM_MOUSEWHEEL || message == WM_MOUSEHWHEEL) { x = state->mouse_x; y = state->mouse_y; } /* these give screen coordinates */
    state->mouse_x = x; state->mouse_y = y;
    if (state->mouse[kind].handler) state->mouse[kind].handler(x, y);
    if (!state->mouse[kind].queued) InterlockedExchange(&state->mouse[kind].read, state->mouse[kind].write);
    next = (state->mouse[kind].write + 1) % PENGUIN_BGI_CLICKS;
    if (next == state->mouse[kind].read) return; /* full */
    state->mouse[kind].at[state->mouse[kind].write].x = x;
    state->mouse[kind].at[state->mouse[kind].write].y = y;
    InterlockedExchange(&state->mouse[kind].write, next);
}

static __inline LRESULT CALLBACK penguin_bgi_procedure(HWND window, UINT message, WPARAM w, LPARAM l)
{
    penguin_bgi_state *state = (penguin_bgi_state *)GetWindowLongPtrA(window, GWLP_USERDATA);
    if (message == WM_NCCREATE) {
        state = (penguin_bgi_state *)((CREATESTRUCTA *)l)->lpCreateParams;
        SetWindowLongPtrA(window, GWLP_USERDATA, (LONG_PTR)state);
    }
    if (!state) return DefWindowProcA(window, message, w, l);
    if (message >= WM_MOUSEFIRST && message <= WM_MOUSELAST) penguin_bgi_mouse(state, message, l);
    switch (message) {
    case WM_TIMER:
        if (!state->manual && InterlockedExchange(&state->dirty, 0)) InvalidateRect(window, NULL, FALSE);
        return 0;
    case WM_ERASEBKGND:
        return 1;
    case WM_PAINT: {
        /* Rows are converted in bands, so no full-size buffer is needed. */
        static const int rows = 16;
        DWORD line[16 * 512];
        BITMAPINFO info;
        PAINTSTRUCT paint;
        RECT client;
        HDC dc = BeginPaint(window, &paint);
        const DWORD *page = state->pages[state->visible];
        int x, y, i, j, width, height;
        for (y = 0; page && y < state->height; y += rows)
            for (x = 0; x < state->width; x += 512) {
                width = state->width - x < 512 ? state->width - x : 512;
                height = state->height - y < rows ? state->height - y : rows;
                for (j = 0; j < height; j++)
                    for (i = 0; i < width; i++) {
                        COLORREF c = penguin_bgi_shown(state, page[(size_t)(y + j) * state->stride + x + i]);
                        line[j * width + i] = (c & 255) << 16 | (c & 0xFF00) | (c >> 16 & 255);
                    }
                penguin_bgi_header(&info.bmiHeader, width, height, 32);
                SetDIBitsToDevice(dc, x, y, (DWORD)width, (DWORD)height, 0, 0, 0, (UINT)height, line, &info, DIB_RGB_COLORS);
            }
        /* A window made larger than the drawing */
        GetClientRect(window, &client);
        PatBlt(dc, state->width, 0, client.right - state->width, client.bottom, BLACKNESS);
        PatBlt(dc, 0, state->height, client.right, client.bottom - state->height, BLACKNESS);
        EndPaint(window, &paint);
        return 0;
    }
    case WM_SIZE:
        if (w != SIZE_MINIMIZED && state->ready && (LOWORD(l) != state->width || HIWORD(l) != state->height))
            InterlockedExchange(&state->resized, 1);
        break;
    case WM_CHAR:
        penguin_bgi_push(state, (int)w);
        return 0;
    case WM_KEYDOWN: { /* like DOS: a 0, then the scan code */
        int code = 0;
        switch (w) {
        case VK_HOME: code = 71; break;
        case VK_UP: code = 72; break;
        case VK_PRIOR: code = 73; break;
        case VK_LEFT: code = 75; break;
        case VK_RIGHT: code = 77; break;
        case VK_END: code = 79; break;
        case VK_DOWN: code = 80; break;
        case VK_NEXT: code = 81; break;
        case VK_INSERT: code = 82; break;
        case VK_DELETE: code = 83; break;
        default: if (w >= VK_F1 && w <= VK_F10) code = 59 + (int)(w - VK_F1);
        }
        if (!code) break;
        penguin_bgi_push(state, 0);
        penguin_bgi_push(state, code);
        return 0;
    }
    case WM_CLOSE:
        if (!state->exit_on_close) return 0;
        /* Not exit(): the program's thread may be inside the C library. */
        fflush(stdout);
        ExitProcess(0);
    case WM_APP: /* closegraph */
        DestroyWindow(window);
        return 0;
    case WM_DESTROY:
        PostQuitMessage(0);
        return 0;
    }
    return DefWindowProcA(window, message, w, l);
}

static __inline DWORD WINAPI penguin_bgi_thread(LPVOID own)
{
    const DWORD style = WS_OVERLAPPEDWINDOW;
    penguin_bgi_state *state = (penguin_bgi_state *)own;
    RECT area;
    MSG message;
    WNDCLASSA type;
    ZeroMemory(&type, sizeof(type));
    type.lpfnWndProc = penguin_bgi_procedure;
    type.hInstance = GetModuleHandleA(NULL);
    type.hCursor = LoadCursorA(NULL, (LPCSTR)IDC_ARROW);
    type.lpszClassName = "PenguinBGI";
    RegisterClassA(&type); /* already registered after closegraph: harmless */
    SetRect(&area, 0, 0, state->width, state->height);
    AdjustWindowRect(&area, style, FALSE);
    state->window = CreateWindowExA(0, "PenguinBGI", state->title, style, state->left, state->top,
        area.right - area.left, area.bottom - area.top, NULL, NULL, type.hInstance, state);
    if (state->window) {
        SetTimer(state->window, 1, 15, NULL);
        ShowWindow(state->window, SW_SHOWNORMAL);
        SetForegroundWindow(state->window);
    }
    SetEvent(state->ready);
    if (state->window)
        while (GetMessageA(&message, NULL, 0, 0) > 0) {
            TranslateMessage(&message);
            DispatchMessageA(&message);
        }
    return 0;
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
static __inline DWORD *penguin_bgi_at(int x, int y)
{
    x += penguin_bgi.view_left;
    y += penguin_bgi.view_top;
    if (x < 0 || y < 0 || x >= penguin_bgi.width || y >= penguin_bgi.height) return NULL;
    if (penguin_bgi.view_clip && (x < penguin_bgi.view_left || x > penguin_bgi.view_right ||
                                  y < penguin_bgi.view_top || y > penguin_bgi.view_bottom)) return NULL;
    return penguin_bgi.pixels + (size_t)y * penguin_bgi.stride + x;
}

static __inline void penguin_bgi_plot(int x, int y, DWORD color)
{
    DWORD *pixel = penguin_bgi_at(x, y);
    if (pixel) *pixel = color;
}
/* A pixel of a straight line: setwritemode applies only to these. */
static __inline void penguin_bgi_line_plot(int x, int y)
{
    DWORD *pixel = penguin_bgi_at(x, y);
    if (pixel) *pixel = penguin_bgi_combine(*pixel, penguin_bgi.color, penguin_bgi.write_mode);
}

static __inline DWORD penguin_bgi_fill_at(int x, int y)
{
    static const BYTE patterns[12][8] = {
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
    const BYTE *pattern = penguin_bgi.fill_style == USER_FILL ? penguin_bgi.fill_pattern : patterns[penguin_bgi.fill_style];
    return pattern[y & 7] >> (7 - (x & 7)) & 1 ? penguin_bgi.fill_color : penguin_bgi.background;
}

static __inline void penguin_bgi_changed(void) { InterlockedExchange(&penguin_bgi.dirty, 1); }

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

/* Sources are normally UTF-8; older files keep working as Windows-1252. */
static __inline int penguin_bgi_wide(const char *text, WCHAR *wide, int size)
{
    int length = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, text, -1, wide, size);
    if (!length) length = MultiByteToWideChar(1252, 0, text, -1, wide, size);
    if (!length) penguin_bgi_error = grError;
    return length ? length - 1 : 0;
}

/* The font of settextstyle, selected into the text bitmap. Returns the previous one. */
static __inline HGDIOBJ penguin_bgi_font(void)
{
    /* Stroked fonts: size 4 is the design size, as in the BGI manual. */
    static const int stroked[11] = {32, 19, 21, 24, 32, 43, 53, 64, 80, 96, 128};
    LOGFONTA font;
    HFONT handle;
    HGDIOBJ previous;
    int vertical = penguin_bgi.direction == VERT_DIR, scaled = penguin_bgi.char_size == USER_CHAR_SIZE;
    ZeroMemory(&font, sizeof(font));
    font.lfCharSet = DEFAULT_CHARSET;
    font.lfQuality = NONANTIALIASED_QUALITY; /* a pixel belongs to the text or not */
    font.lfWeight = penguin_bgi.font == BOLD_FONT ? FW_BOLD : FW_NORMAL;
    font.lfEscapement = font.lfOrientation = vertical ? 900 : 0;
    if (penguin_bgi.font == DEFAULT_FONT) {
        /* BGI uses 8x8 cells; 8x16 keeps its widths and stays readable. */
        int scale = penguin_bgi.char_size ? penguin_bgi.char_size : 1;
        font.lfHeight = 16 * scale; font.lfWidth = 8 * scale;
        font.lfPitchAndFamily = FIXED_PITCH | FF_MODERN;
        /* Penguin ships Liberation, so text looks the same on macOS and Linux.
         * Elsewhere Windows picks a similar font from the pitch and family. */
        lstrcpyA(font.lfFaceName, "Liberation Mono");
        scaled = 0;
    } else {
        int sans = penguin_bgi.font == SANS_SERIF_FONT || penguin_bgi.font == SMALL_FONT ||
                   penguin_bgi.font == SIMPLEX_FONT || penguin_bgi.font == BOLD_FONT;
        font.lfHeight = stroked[penguin_bgi.char_size];
        if (scaled) font.lfHeight = MulDiv(font.lfHeight, penguin_bgi.mult_y, penguin_bgi.div_y);
        if (penguin_bgi.font == SMALL_FONT) font.lfHeight = font.lfHeight / 2 > 10 ? font.lfHeight / 2 : 10;
        if (font.lfHeight < 1) font.lfHeight = 1;
        font.lfItalic = penguin_bgi.font == SCRIPT_FONT || penguin_bgi.font == TRIPLEX_SCR_FONT;
        font.lfPitchAndFamily = (BYTE)(VARIABLE_PITCH | (sans ? FF_SWISS : FF_ROMAN));
        lstrcpyA(font.lfFaceName, penguin_bgi.font > BOLD_FONT ? penguin_bgi_program.fonts[penguin_bgi.font - BOLD_FONT - 1]
                                  : sans ? "Liberation Sans" : "Liberation Serif");
    }
    handle = CreateFontIndirectA(&font);
    if (!handle) { penguin_bgi_error = grNoFontMem; return NULL; }
    previous = SelectObject(penguin_bgi.dc, handle);
    if (scaled) { /* setusercharsize: the width changes apart from the height */
        TEXTMETRICA metrics;
        if (GetTextMetricsA(penguin_bgi.dc, &metrics)) {
            int width = MulDiv(MulDiv(metrics.tmAveCharWidth, penguin_bgi.div_y, penguin_bgi.mult_y), penguin_bgi.mult_x, penguin_bgi.div_x);
            font.lfWidth = width > 0 ? width : 1;
            SelectObject(penguin_bgi.dc, previous);
            DeleteObject(handle);
            handle = CreateFontIndirectA(&font);
            if (!handle) { penguin_bgi_error = grNoFontMem; return NULL; }
            previous = SelectObject(penguin_bgi.dc, handle);
        }
    }
    return previous;
}

static __inline SIZE penguin_bgi_measure(const char *text)
{
    WCHAR wide[1024];
    SIZE size = {0, 0};
    HGDIOBJ previous;
    int length;
    if (!penguin_bgi_ready() || !text) return size;
    length = penguin_bgi_wide(*text ? text : " ", wide, 1024);
    previous = penguin_bgi_font();
    if (!previous) return size;
    GetTextExtentPoint32W(penguin_bgi.dc, wide, length, &size);
    DeleteObject(SelectObject(penguin_bgi.dc, previous));
    if (!*text) size.cx = 0;
    return size;
}

static __inline void penguin_bgi_text(int x, int y, const char *text, int advance)
{
    WCHAR wide[1024];
    HGDIOBJ previous;
    SIZE size;
    int length, across, down, row, column, vertical = penguin_bgi.direction == VERT_DIR;
    if (!penguin_bgi_ready() || !text) return;
    length = penguin_bgi_wide(text, wide, 1024);
    if (!length) return;
    previous = penguin_bgi_font();
    if (!previous) return;
    GetTextExtentPoint32W(penguin_bgi.dc, wide, length, &size);
    across = vertical ? size.cy : size.cx; down = vertical ? size.cx : size.cy;
    if (advance && !vertical && penguin_bgi.justify_x == LEFT_TEXT) penguin_bgi.x += size.cx;
    x = penguin_bgi_limit(x); y = penguin_bgi_limit(y);
    if (penguin_bgi.justify_x == CENTER_TEXT) x -= across / 2; else if (penguin_bgi.justify_x == RIGHT_TEXT) x -= across;
    if (penguin_bgi.justify_y == CENTER_TEXT) y -= down / 2; else if (penguin_bgi.justify_y == BOTTOM_TEXT) y -= down;
    if (vertical) y += down; /* written upwards */
    SetBkMode(penguin_bgi.dc, TRANSPARENT);
    SetTextColor(penguin_bgi.dc, RGB(255, 255, 255));
    TextOutW(penguin_bgi.dc, x + penguin_bgi.view_left, y + penguin_bgi.view_top, wide, length);
    GdiFlush(); /* before reading the bitmap */
    DeleteObject(SelectObject(penguin_bgi.dc, previous));
    for (row = 0; row < penguin_bgi.height; row++) {
        BYTE *mask = penguin_bgi.mask + (size_t)row * penguin_bgi.stride;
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
    HANDLE heap = GetProcessHeap();
    int i;
    if (state->window) PostMessageA(state->window, WM_APP, 0, 0);
    if (state->thread) {
        /* A mouse handler runs in the window's own thread: it cannot wait for itself. */
        if (state->thread_id != GetCurrentThreadId()) WaitForSingleObject(state->thread, INFINITE);
        CloseHandle(state->thread);
    }
    if (state->dc) {
        if (state->old_bitmap) SelectObject(state->dc, state->old_bitmap);
        DeleteDC(state->dc);
    }
    if (state->bitmap) DeleteObject(state->bitmap);
    if (state->ready) CloseHandle(state->ready);
    if (state->key_ready) CloseHandle(state->key_ready);
    for (i = 0; i < PENGUIN_BGI_PAGES; i++) if (state->pages[i]) HeapFree(heap, 0, state->pages[i]);
    ZeroMemory(state, sizeof(*state));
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
    FillMemory(penguin_bgi.fill_pattern, 8, 0xFF);
    penguin_bgi.line_style = SOLID_LINE; penguin_bgi.line_pattern = 0xFFFF;
    penguin_bgi.line_width = NORM_WIDTH;
    penguin_bgi.write_mode = COPY_PUT;
    penguin_bgi.font = DEFAULT_FONT; penguin_bgi.direction = HORIZ_DIR; penguin_bgi.char_size = 1;
    penguin_bgi.justify_x = LEFT_TEXT; penguin_bgi.justify_y = TOP_TEXT;
    penguin_bgi.mult_x = penguin_bgi.div_x = penguin_bgi.mult_y = penguin_bgi.div_y = 1;
    penguin_bgi.aspect_x = penguin_bgi.aspect_y = 10000;
    setviewport(0, 0, penguin_bgi.width - 1, penguin_bgi.height - 1, 1);
}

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
    struct { BITMAPINFOHEADER header; RGBQUAD colors[2]; } info;
    void *mask = NULL;
    HANDLE heap = GetProcessHeap();
    int i, id = 0, pages = 1;
#ifndef __cplusplus
    const int left = 0, top = 0, double_buffer = 0, exit_on_close = 1;
#endif
    while (id < PENGUIN_BGI_WINDOWS && penguin_bgi_program.windows[id].pixels) id++;
    if (width < 1 || height < 1 || width > 8192 || height > 8192 || id == PENGUIN_BGI_WINDOWS) { penguin_bgi_error = grError; return -1; }
    penguin_bgi_program.current = id;
    penguin_bgi.width = width; penguin_bgi.height = height;
    penguin_bgi.stride = (width + 3) & ~3;
    penguin_bgi.left = left; penguin_bgi.top = top;
    penguin_bgi.exit_on_close = exit_on_close;
    penguin_bgi.double_buffer = double_buffer;
    penguin_bgi.mode = VGAHI;
    lstrcpynA(penguin_bgi.title, title ? title : "Penguin graphics", sizeof(penguin_bgi.title));
    penguin_bgi_header(&info.header, width, height, 8);
    info.header.biClrUsed = 2;
    ZeroMemory(info.colors, sizeof(info.colors));
    info.colors[1].rgbRed = info.colors[1].rgbGreen = info.colors[1].rgbBlue = 255;
    penguin_bgi.dc = CreateCompatibleDC(NULL);
    penguin_bgi.bitmap = CreateDIBSection(NULL, (BITMAPINFO *)&info, DIB_RGB_COLORS, &mask, NULL, 0);
    penguin_bgi.ready = CreateEventA(NULL, FALSE, FALSE, NULL);
    penguin_bgi.key_ready = CreateEventA(NULL, FALSE, FALSE, NULL);
    for (i = 0; i < PENGUIN_BGI_PAGES; i++) {
        penguin_bgi.pages[i] = (DWORD *)HeapAlloc(heap, HEAP_ZERO_MEMORY, (size_t)penguin_bgi.stride * height * sizeof(DWORD));
        pages = pages && penguin_bgi.pages[i];
    }
    if (pages && penguin_bgi.dc && penguin_bgi.bitmap && mask && penguin_bgi.ready && penguin_bgi.key_ready) {
        penguin_bgi.old_bitmap = SelectObject(penguin_bgi.dc, penguin_bgi.bitmap);
        penguin_bgi.mask = (BYTE *)mask;
        penguin_bgi.active = double_buffer ? 1 : 0;
        penguin_bgi.pixels = penguin_bgi.pages[penguin_bgi.active];
        graphdefaults();
        penguin_bgi.thread = CreateThread(NULL, 0, penguin_bgi_thread, &penguin_bgi, 0, &penguin_bgi.thread_id);
        if (penguin_bgi.thread) WaitForSingleObject(penguin_bgi.ready, INFINITE);
        penguin_bgi.dirty = 1;
    }
    if (!penguin_bgi.window) {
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
    if (penguin_bgi_ready()) ShowWindow(penguin_bgi.window, SW_HIDE);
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
    DWORD *pixel = penguin_bgi_ready() ? penguin_bgi_at(penguin_bgi_limit(x), penguin_bgi_limit(y)) : NULL;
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
    return penguin_bgi.aspect_y ? MulDiv(radius, penguin_bgi.aspect_x, penguin_bgi.aspect_y) : radius;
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
    DWORD border = penguin_bgi_code(border_color), *start;
    size_t total, count = 0, position;
    BYTE *seen;
    unsigned *stack;
    HANDLE heap = GetProcessHeap();
    if (!penguin_bgi_ready()) return;
    start = penguin_bgi_at(penguin_bgi_limit(x), penguin_bgi_limit(y));
    if (!start || *start == border) return;
    total = (size_t)penguin_bgi.stride * penguin_bgi.height;
    seen = (BYTE *)HeapAlloc(heap, HEAP_ZERO_MEMORY, total);
    stack = (unsigned *)HeapAlloc(heap, 0, total * sizeof(unsigned)); /* each pixel enters once */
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
                DWORD *next = penguin_bgi_at(cx + step[i][0], cy + step[i][1]);
                if (!next || *next == border || seen[next - penguin_bgi.pixels]) continue;
                seen[next - penguin_bgi.pixels] = 1;
                stack[count++] = (unsigned)(next - penguin_bgi.pixels);
            }
        }
    } else penguin_bgi_error = grNoFloodMem;
    if (seen) HeapFree(heap, 0, seen);
    if (stack) HeapFree(heap, 0, stack);
    penguin_bgi_changed();
}

/* Image buffer: width and height as int, then one color code per pixel. */
static __inline unsigned imagesize(int left, int top, int right, int bottom)
{
    long long width = (right > left ? (long long)right - left : (long long)left - right) + 1;
    long long height = (bottom > top ? (long long)bottom - top : (long long)top - bottom) + 1;
    if (width > 8192 || height > 8192) { penguin_bgi_error = grError; return 0; }
    return (unsigned)(2 * sizeof(int) + width * height * sizeof(DWORD));
}

static __inline void getimage(int left, int top, int right, int bottom, void *image)
{
    int size[2], x, y, swap;
    DWORD *out = (DWORD *)((BYTE *)image + sizeof(size));
    if (!penguin_bgi_ready()) return;
    if (!image || !imagesize(left, top, right, bottom)) { penguin_bgi_error = grError; return; }
    if (left > right) { swap = left; left = right; right = swap; }
    if (top > bottom) { swap = top; top = bottom; bottom = swap; }
    size[0] = right - left + 1; size[1] = bottom - top + 1;
    CopyMemory(image, size, sizeof(size));
    for (y = 0; y < size[1]; y++)
        for (x = 0; x < size[0]; x++) *out++ = getpixel(left + x, top + y);
}

static __inline void putimage(int left, int top, const void *image, int operation)
{
    int size[2], x, y;
    const DWORD *in = (const DWORD *)((const BYTE *)image + sizeof(size));
    if (!penguin_bgi_ready()) return;
    if (!image || operation < COPY_PUT || operation > NOT_PUT) { penguin_bgi_error = grError; return; }
    CopyMemory(size, image, sizeof(size));
    if (size[0] < 1 || size[1] < 1 || size[0] > 8192 || size[1] > 8192) { penguin_bgi_error = grError; return; }
    left = penguin_bgi_limit(left); top = penguin_bgi_limit(top);
    for (y = 0; y < size[1]; y++)
        for (x = 0; x < size[0]; x++, in++) {
            DWORD *pixel = penguin_bgi_at(left + x, top + y);
            if (pixel) *pixel = penguin_bgi_combine(*pixel, penguin_bgi_code((int)*in), operation);
        }
    penguin_bgi_changed();
}

static __inline void outtextxy(int x, int y, const char *text) { penguin_bgi_text(x, y, text, 0); }
static __inline void outtext(const char *text) { penguin_bgi_text(penguin_bgi.x, penguin_bgi.y, text, 1); }

static __inline int textheight(const char *text) { return (int)penguin_bgi_measure(text).cy; }
static __inline int textwidth(const char *text) { return (int)penguin_bgi_measure(text).cx; }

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
    HANDLE heap = GetProcessHeap();
    if (!penguin_bgi_ready()) return;
    if (count < 2 || !points) { penguin_bgi_error = grError; return; }
    at = (int *)HeapAlloc(heap, 0, (size_t)count * sizeof(int));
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
    HeapFree(heap, 0, at);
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
    RECT area;
    if (!penguin_bgi_ready()) return;
    SetRect(&area, left + penguin_bgi.view_left, top + penguin_bgi.view_top, right + penguin_bgi.view_left + 1, bottom + penguin_bgi.view_top + 1);
    RedrawWindow(penguin_bgi.window, &area, NULL, RDW_INVALIDATE | RDW_UPDATENOW);
}
static __inline void refreshallbgi(void)
{
    if (penguin_bgi_ready()) RedrawWindow(penguin_bgi.window, NULL, NULL, RDW_INVALIDATE | RDW_UPDATENOW);
}
static __inline int getrefreshingbgi(void) { return penguin_bgi_ready() && !penguin_bgi.manual; }
static __inline void setrefreshingbgi(int automatic)
{
    if (!penguin_bgi_ready()) return;
    if (!automatic && InterlockedExchange(&penguin_bgi.dirty, 0)) refreshallbgi(); /* what was drawn before must show */
    InterlockedExchange(&penguin_bgi.manual, !automatic);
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
    InterlockedExchange(&penguin_bgi.mouse[i].read, (penguin_bgi.mouse[i].read + 1) % PENGUIN_BGI_CLICKS);
}
#ifdef __cplusplus
static __inline void getmouseclick(int kind, int &x, int &y) { penguin_bgi_click(kind, &x, &y); }
#else
static __inline void getmouseclick(int kind, int *x, int *y) { penguin_bgi_click(kind, x, y); }
#endif
static __inline void clearmouseclick(int kind)
{
    int i = penguin_bgi_kind(kind);
    if (i >= 0) InterlockedExchange(&penguin_bgi.mouse[i].read, penguin_bgi.mouse[i].write);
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
static __inline void getfillpattern(char *pattern) { if (penguin_bgi_ready() && pattern) CopyMemory(pattern, penguin_bgi.fill_pattern, 8); }
static __inline void setfillpattern(const char *pattern, int color)
{
    if (!penguin_bgi_ready()) return;
    if (!pattern) { penguin_bgi_error = grError; return; }
    CopyMemory(penguin_bgi.fill_pattern, pattern, 8);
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
    CopyMemory(palette->colors, penguin_bgi.palette_codes, sizeof(palette->colors));
}
static __inline void setpalette(int number, int color)
{
    if (!penguin_bgi_ready()) return;
    if (!IS_BGI_COLOR(number)) { penguin_bgi_error = grError; return; }
    penguin_bgi.palette[number] = IS_RGB_COLOR(color) ? (COLORREF)color & 0xFFFFFF : penguin_bgi_default_color(color);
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
    lstrcpynA(penguin_bgi_program.fonts[penguin_bgi_program.font_count], name, LF_FACESIZE);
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
    ShowWindow(penguin_bgi.window, SW_SHOW);
}

/* ---- Window information ---- */

static __inline int penguin_bgi_outer(int horizontal)
{
    RECT area = {0, 0, 0, 0};
    if (penguin_bgi_ready()) GetWindowRect(penguin_bgi.window, &area);
    return (int)(horizontal ? area.right - area.left : area.bottom - area.top);
}
static __inline int getwindowwidth(void) { return penguin_bgi_outer(1); }   /* with its borders */
static __inline int getwindowheight(void) { return penguin_bgi_outer(0); }
static __inline int getmaxwidth(void) { return GetSystemMetrics(SM_CXFULLSCREEN); } /* largest that fits the screen */
static __inline int getmaxheight(void) { return GetSystemMetrics(SM_CYFULLSCREEN); }
/* The drawing keeps its size when the user resizes the window. */
static __inline int isresizeevent(void) { return penguin_bgi_ready() && penguin_bgi.resized; }
static __inline void clearresizeevent(void) { if (penguin_bgi_ready()) InterlockedExchange(&penguin_bgi.resized, 0); }
#ifdef __cplusplus
static __inline void showerrorbox(const char *message = NULL)
#else
static __inline void showerrorbox(const char *message)
#endif
{
    MessageBoxA(penguin_bgi.window, message ? message : grapherrormsg(penguin_bgi_error), "BGI Error", MB_OK | MB_ICONERROR);
}

/* ---- Image files and printer ---- */

/* A corner of the drawing as 32-bit pixels, for files and the printer. NULL when it does not fit. */
static __inline DWORD *penguin_bgi_copy(int *left, int *top, int *right, int *bottom, int active, BITMAPINFO *info)
{
    const DWORD *page;
    DWORD *copy, *out;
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
    copy = out = (DWORD *)HeapAlloc(GetProcessHeap(), 0, (size_t)width * height * sizeof(DWORD));
    if (!copy) { penguin_bgi_error = grNoLoadMem; return NULL; }
    for (y = *top; y <= *bottom; y++)
        for (x = *left; x <= *right; x++) {
            COLORREF c = penguin_bgi_shown(&penguin_bgi, page[(size_t)y * penguin_bgi.stride + x]);
            *out++ = (c & 255) << 16 | (c & 0xFF00) | (c >> 16 & 255);
        }
    penguin_bgi_header(&info->bmiHeader, width, height, 32);
    return copy;
}
/* Asks for a file name when the program gives none. */
static __inline int penguin_bgi_ask(const char *given, char *name, int save)
{
    OPENFILENAMEA dialog;
    HMODULE library;
    BOOL(WINAPI *ask)(OPENFILENAMEA *) = NULL;
    BOOL done;
    if (given) { lstrcpynA(name, given, MAX_PATH); return *name != 0; }
    library = LoadLibraryA("comdlg32.dll");
    if (library) *(FARPROC *)&ask = GetProcAddress(library, save ? "GetSaveFileNameA" : "GetOpenFileNameA");
    if (!ask) { penguin_bgi_error = grIOerror; return 0; }
    ZeroMemory(&dialog, sizeof(dialog));
    dialog.lStructSize = sizeof(dialog);
    dialog.hwndOwner = penguin_bgi.window;
    dialog.lpstrFilter = save ? "BMP\0*.bmp\0" : "Images\0*.bmp;*.gif;*.jpg;*.jpeg;*.png\0";
    dialog.lpstrDefExt = "bmp";
    dialog.lpstrFile = name; dialog.nMaxFile = MAX_PATH;
    dialog.Flags = OFN_NOCHANGEDIR | OFN_HIDEREADONLY | (save ? OFN_OVERWRITEPROMPT : OFN_FILEMUSTEXIST);
    *name = 0;
    done = ask(&dialog);
    FreeLibrary(library);
    return done;
}
/* Always a BMP file, whatever its extension. */
#ifdef __cplusplus
static __inline void writeimagefile(const char *file = NULL, int left = 0, int top = 0, int right = 0x7FFFFFFF, int bottom = 0x7FFFFFFF,
                                    bool active = true, HWND unused = NULL)
#else
static __inline void writeimagefile(const char *file, int left, int top, int right, int bottom, int active, HWND unused)
#endif
{
    BITMAPINFO info;
    BITMAPFILEHEADER header;
    char name[MAX_PATH];
    HANDLE out;
    DWORD done = 0, bytes, *copy;
    (void)unused;
    copy = penguin_bgi_copy(&left, &top, &right, &bottom, active, &info);
    if (!copy) return;
    if (penguin_bgi_ask(file, name, 1)) {
        out = CreateFileA(name, GENERIC_WRITE, 0, NULL, CREATE_ALWAYS, FILE_ATTRIBUTE_NORMAL, NULL);
        bytes = (DWORD)info.bmiHeader.biWidth * (DWORD)-info.bmiHeader.biHeight * 4;
        ZeroMemory(&header, sizeof(header));
        header.bfType = 0x4D42;
        header.bfOffBits = sizeof(header) + sizeof(BITMAPINFOHEADER);
        header.bfSize = header.bfOffBits + bytes;
        if (out == INVALID_HANDLE_VALUE || !WriteFile(out, &header, sizeof(header), &done, NULL) ||
            !WriteFile(out, &info.bmiHeader, sizeof(BITMAPINFOHEADER), &done, NULL) ||
            !WriteFile(out, copy, bytes, &done, NULL) || done != bytes) penguin_bgi_error = grIOerror;
        if (out != INVALID_HANDLE_VALUE) CloseHandle(out);
    }
    HeapFree(GetProcessHeap(), 0, copy);
}
/* BMP, GIF, JPEG or PNG, through GDI+, stretched to the rectangle. Without right
 * and bottom, at its own size. */
#ifdef __cplusplus
static __inline void readimagefile(const char *file = NULL, int left = 0, int top = 0, int right = 0x7FFFFFFF, int bottom = 0x7FFFFFFF)
#else
static __inline void readimagefile(const char *file, int left, int top, int right, int bottom)
#endif
{
    struct { UINT32 version; void *callback; BOOL no_thread, no_codecs; } input = {1, NULL, FALSE, FALSE};
    int(WINAPI *start)(ULONG_PTR *, const void *, void *);
    void(WINAPI *stop)(ULONG_PTR);
    int(WINAPI *open)(const WCHAR *, void **);
    int(WINAPI *convert)(void *, HBITMAP *, DWORD);
    int(WINAPI *dispose)(void *);
    HMODULE library;
    ULONG_PTR token = 0;
    void *image = NULL, *bits = NULL;
    HBITMAP picture = NULL, scaled;
    BITMAP size;
    BITMAPINFO info;
    char name[MAX_PATH];
    WCHAR wide[MAX_PATH];
    int x, y, width, height, read = 0;
    if (!penguin_bgi_ready() || !penguin_bgi_ask(file, name, 0)) return;
    if (!MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, name, -1, wide, MAX_PATH)) MultiByteToWideChar(1252, 0, name, -1, wide, MAX_PATH);
    library = LoadLibraryA("gdiplus.dll");
    if (!library) { penguin_bgi_error = grIOerror; return; }
    *(FARPROC *)&start = GetProcAddress(library, "GdiplusStartup");
    *(FARPROC *)&stop = GetProcAddress(library, "GdiplusShutdown");
    *(FARPROC *)&open = GetProcAddress(library, "GdipCreateBitmapFromFile");
    *(FARPROC *)&convert = GetProcAddress(library, "GdipCreateHBITMAPFromBitmap");
    *(FARPROC *)&dispose = GetProcAddress(library, "GdipDisposeImage");
    if (start && stop && open && convert && dispose && !start(&token, &input, NULL)) {
        if (!open(wide, &image)) { convert(image, &picture, 0xFF000000); dispose(image); }
        stop(token);
    }
    FreeLibrary(library);
    if (picture && GetObjectA(picture, sizeof(size), &size)) {
        width = right == 0x7FFFFFFF ? (int)size.bmWidth : penguin_bgi_limit(right) - penguin_bgi_limit(left) + 1;
        height = bottom == 0x7FFFFFFF ? (int)size.bmHeight : penguin_bgi_limit(bottom) - penguin_bgi_limit(top) + 1;
        if (width > 0 && height > 0 && width <= 16384 && height <= 16384) {
            HDC from = CreateCompatibleDC(NULL), to = CreateCompatibleDC(NULL);
            penguin_bgi_header(&info.bmiHeader, width, height, 32);
            scaled = CreateDIBSection(NULL, &info, DIB_RGB_COLORS, &bits, NULL, 0);
            if (from && to && scaled) {
                HGDIOBJ old_from = SelectObject(from, picture), old_to = SelectObject(to, scaled);
                SetStretchBltMode(to, COLORONCOLOR);
                read = StretchBlt(to, 0, 0, width, height, from, 0, 0, size.bmWidth, size.bmHeight, SRCCOPY);
                GdiFlush();
                for (y = 0; read && y < height; y++)
                    for (x = 0; x < width; x++) {
                        DWORD c = ((const DWORD *)bits)[(size_t)y * width + x];
                        penguin_bgi_plot(penguin_bgi_limit(left) + x, penguin_bgi_limit(top) + y,
                                         0x03000000 | (c >> 16 & 255) | (c & 0xFF00) | (c & 255) << 16);
                    }
                SelectObject(from, old_from); SelectObject(to, old_to);
            }
            if (scaled) DeleteObject(scaled);
            if (from) DeleteDC(from);
            if (to) DeleteDC(to);
        }
    }
    if (picture) DeleteObject(picture);
    if (!read) penguin_bgi_error = picture ? grError : grFileNotFound;
    penguin_bgi_changed();
}
/* Asks for a printer; sizes in inches. */
#ifdef __cplusplus
static __inline void printimage(const char *title = NULL, double width_inches = 7, double border_left_inches = .75, double border_top_inches = .75,
                                int left = 0, int top = 0, int right = 0x7FFFFFFF, int bottom = 0x7FFFFFFF, bool active = true, HWND unused = NULL)
#else
static __inline void printimage(const char *title, double width_inches, double border_left_inches, double border_top_inches,
                                int left, int top, int right, int bottom, int active, HWND unused)
#endif
{
    PRINTDLGA dialog;
    DOCINFOA document;
    BITMAPINFO info;
    HMODULE library;
    BOOL(WINAPI *ask)(PRINTDLGA *) = NULL;
    DWORD *copy;
    (void)unused;
    copy = penguin_bgi_copy(&left, &top, &right, &bottom, active, &info);
    if (!copy) return;
    library = LoadLibraryA("comdlg32.dll");
    if (library) *(FARPROC *)&ask = GetProcAddress(library, "PrintDlgA");
    ZeroMemory(&dialog, sizeof(dialog));
    dialog.lStructSize = sizeof(dialog);
    dialog.hwndOwner = penguin_bgi.window;
    dialog.Flags = PD_RETURNDC | PD_NOPAGENUMS | PD_NOSELECTION;
    if (!ask) penguin_bgi_error = grIOerror;
    else if (ask(&dialog) && dialog.hDC) {
        int dpi_x = GetDeviceCaps(dialog.hDC, LOGPIXELSX), dpi_y = GetDeviceCaps(dialog.hDC, LOGPIXELSY);
        int width = (int)info.bmiHeader.biWidth, height = (int)-info.bmiHeader.biHeight;
        ZeroMemory(&document, sizeof(document));
        document.cbSize = sizeof(document);
        document.lpszDocName = title ? title : penguin_bgi.title;
        if (StartDocA(dialog.hDC, &document) > 0) {
            StartPage(dialog.hDC);
            StretchDIBits(dialog.hDC, (int)(border_left_inches * dpi_x), (int)(border_top_inches * dpi_y), (int)(width_inches * dpi_x),
                          (int)(width_inches * dpi_y * height / width), 0, 0, width, height, copy, &info, DIB_RGB_COLORS, SRCCOPY);
            EndPage(dialog.hDC);
            EndDoc(dialog.hDC);
        } else penguin_bgi_error = grIOerror;
        DeleteDC(dialog.hDC);
    }
    if (dialog.hDevMode) GlobalFree(dialog.hDevMode);
    if (dialog.hDevNames) GlobalFree(dialog.hDevNames);
    if (library) FreeLibrary(library);
    HeapFree(GetProcessHeap(), 0, copy);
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

static __inline void delay(int milliseconds) { if (milliseconds > 0) Sleep((DWORD)milliseconds); }

/* With a window open, keys come from it; otherwise from the console. */
static __inline int penguin_bgi_kbhit(void)
{
    return penguin_bgi.window ? penguin_bgi.key_read != penguin_bgi.key_write : _kbhit();
}

static __inline int penguin_bgi_getch(void)
{
    int key;
    if (!penguin_bgi.window) return _getch();
    while (penguin_bgi.key_read == penguin_bgi.key_write) WaitForSingleObject(penguin_bgi.key_ready, INFINITE);
    key = penguin_bgi.keys[penguin_bgi.key_read];
    InterlockedExchange(&penguin_bgi.key_read, (penguin_bgi.key_read + 1) & 255);
    return key;
}
/* Macros, because <conio.h> already declares both names. */
#undef getch
#undef kbhit
#define getch() penguin_bgi_getch()
#define kbhit() penguin_bgi_kbhit()
#endif
