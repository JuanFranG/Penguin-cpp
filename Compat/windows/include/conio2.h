/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. The Borland console for the Windows target, included
 * as <conio2.h> like Dev-C++'s historical conio2 package. <conio.h> stays
 * MinGW's own, so programs that define their own gotoxy/clrscr or use RED/GREEN
 * names keep compiling. Coordinates start at 1, are relative to window() and
 * stay within the visible part of the console. Header only: the source files of
 * one program share the window. No direct access to the video memory.
 */
#ifndef PENGUIN_WINDOWS_CONIO2_H
#define PENGUIN_WINDOWS_CONIO2_H
#include <conio.h> /* MinGW conio plus the UCRT cputs/cgets aliases */
/* Console declarations only: leave windows.h available to later includes. */
#include <windef.h>
#ifndef LF_FACESIZE
#define LF_FACESIZE 32 /* GCC's wincon.h needs it and only wingdi.h, not included here, defines it */
#endif
#include <winbase.h>
#include <wincon.h>
#include <winnls.h>
#include <stdarg.h>
#include <stdio.h>
#include "../../common/include/penguin/text_screen.h"

typedef struct {
    int left, top, right, bottom; /* window(), 0 until it is called: the whole screen */
    int mode, missing;            /* missing: bytes of a character that putch began */
    char partial[4];
    int partial_length;
} penguin_conio_state;
#ifdef __cplusplus
extern "C" { __declspec(selectany) penguin_conio_state penguin_conio = {}; }
#else
__declspec(selectany) penguin_conio_state penguin_conio = {0};
#endif

/* ---- The window, in console coordinates ---- */

static __inline HANDLE penguin_conio_output(void) { return GetStdHandle(STD_OUTPUT_HANDLE); }
static __inline COORD penguin_conio_at(int x, int y)
{
    COORD position;
    position.X = (SHORT)x; position.Y = (SHORT)y;
    return position;
}
/* 0 when there is no console, for example with the output in a file */
static __inline int penguin_conio_view(CONSOLE_SCREEN_BUFFER_INFO *info, SMALL_RECT *area)
{
    fflush(stdout); /* cout and printf come first */
    if (!GetConsoleScreenBufferInfo(penguin_conio_output(), info)) return 0;
    *area = info->srWindow;
    if (penguin_conio.left && penguin_conio.right <= area->Right - area->Left + 1 && penguin_conio.bottom <= area->Bottom - area->Top + 1) {
        area->Right = (SHORT)(area->Left + penguin_conio.right - 1);
        area->Bottom = (SHORT)(area->Top + penguin_conio.bottom - 1);
        area->Left = (SHORT)(area->Left + penguin_conio.left - 1);
        area->Top = (SHORT)(area->Top + penguin_conio.top - 1);
    }
    return 1;
}
static __inline int penguin_conio_whole(const CONSOLE_SCREEN_BUFFER_INFO *info, const SMALL_RECT *area)
{
    return area->Left == info->srWindow.Left && area->Right == info->srWindow.Right && area->Top == info->srWindow.Top && area->Bottom == info->srWindow.Bottom;
}
static __inline void penguin_conio_blank(const CONSOLE_SCREEN_BUFFER_INFO *info, int x1, int y1, int x2, int y2)
{
    DWORD written;
    int y;
    for (y = y1; y <= y2; y++) {
        FillConsoleOutputCharacterW(penguin_conio_output(), L' ', (DWORD)(x2 - x1 + 1), penguin_conio_at(x1, y), &written);
        FillConsoleOutputAttribute(penguin_conio_output(), info->wAttributes, (DWORD)(x2 - x1 + 1), penguin_conio_at(x1, y), &written);
    }
}
/* Moves the lines first..area->Bottom by one, up or down, inside the window */
static __inline void penguin_conio_shift(const CONSOLE_SCREEN_BUFFER_INFO *info, const SMALL_RECT *area, int first, int down)
{
    SMALL_RECT moved = *area, clip = *area;
    CHAR_INFO empty;
    clip.Top = (SHORT)first;
    moved.Top = (SHORT)(down ? first : first + 1);
    empty.Char.UnicodeChar = L' ';
    empty.Attributes = info->wAttributes;
    if (moved.Top > moved.Bottom || first == area->Bottom) penguin_conio_blank(info, area->Left, first, area->Right, first);
    else ScrollConsoleScreenBufferW(penguin_conio_output(), &moved, &clip, penguin_conio_at(area->Left, down ? first + 1 : first), &empty);
}

/* ---- Writing ---- */

static __inline void penguin_conio_wide(const WCHAR *text, int length)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    DWORD written;
    int x, y;
    if (!penguin_conio_view(&info, &area)) return;
    if (penguin_conio_whole(&info, &area)) { WriteConsoleW(penguin_conio_output(), text, (DWORD)length, &written, NULL); return; }
    x = info.dwCursorPosition.X; y = info.dwCursorPosition.Y;
    if (x < area.Left || x > area.Right || y < area.Top || y > area.Bottom) { x = area.Left; y = area.Top; }
    for (; length--; text++) {
        int spaces = *text == L'\t' ? 8 - (x - area.Left) % 8 : 1;
        if (*text == L'\a') { WriteConsoleW(penguin_conio_output(), text, 1, &written, NULL); continue; }
        if (*text == L'\r') { x = area.Left; continue; }
        if (*text == L'\b') { if (x > area.Left) x--; continue; }
        if (*text == L'\n') { x = area.Left; y++; }
        else while (spaces--) {
            /* these two do not move the cursor, so the corner never scrolls the screen */
            FillConsoleOutputAttribute(penguin_conio_output(), info.wAttributes, 1, penguin_conio_at(x, y), &written);
            WriteConsoleOutputCharacterW(penguin_conio_output(), *text == L'\t' ? L" " : text, 1, penguin_conio_at(x, y), &written);
            if (++x > area.Right) { x = area.Left; y++; break; }
        }
        if (y > area.Bottom) { y = area.Bottom; penguin_conio_shift(&info, &area, area.Top, 0); }
    }
    SetConsoleCursorPosition(penguin_conio_output(), penguin_conio_at(x, y));
}
/* Text in the console's code page. putch may give a character byte by byte. */
static __inline void penguin_conio_bytes(const char *text, int length)
{
    WCHAR wide[256];
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    UINT page = GetConsoleOutputCP();
    int used = 0, i, count;
    if (!penguin_conio_view(&info, &area)) { fwrite(text, 1, (size_t)length, stdout); fflush(stdout); return; }
    for (i = 0; i < length; i++) {
        unsigned char c = (unsigned char)text[i];
        if (page == CP_UTF8 && c >= 0x80) {
            if (c >= 0xC0) { penguin_conio.missing = c >= 0xF0 ? 3 : c >= 0xE0 ? 2 : 1; penguin_conio.partial_length = 0; }
            else if (penguin_conio.missing) penguin_conio.missing--;
            else penguin_conio.partial_length = 0;
            penguin_conio.partial[penguin_conio.partial_length++ & 3] = (char)c;
            if (penguin_conio.missing) continue;
            count = MultiByteToWideChar(page, 0, penguin_conio.partial, penguin_conio.partial_length, wide + used, 256 - used);
            penguin_conio.partial_length = 0;
        } else {
            penguin_conio.missing = penguin_conio.partial_length = 0;
            if (c < 0x80) { wide[used] = c; count = 1; }
            else count = MultiByteToWideChar(page, 0, (const char *)&c, 1, wide + used, 256 - used);
        }
        used += count;
        if (used > 250) { penguin_conio_wide(wide, used); used = 0; }
    }
    if (used) penguin_conio_wide(wide, used);
}
static __inline int penguin_conio_putch(int character)
{
    char c = (char)character;
    penguin_conio_bytes(&c, 1);
    return character;
}
static __inline int penguin_conio_cputs(const char *text)
{
    penguin_conio_bytes(text, (int)__builtin_strlen(text));
    return 0;
}
static __inline int penguin_conio_cprintf(const char *format, ...)
{
    char few[512], *text = few;
    int length;
    va_list args;
    va_start(args, format);
    length = vsnprintf(few, sizeof(few), format, args);
    va_end(args);
    if (length < 0) return -1;
    if (length >= (int)sizeof(few)) {
        text = (char *)__builtin_malloc((size_t)length + 1);
        if (!text) return -1;
        va_start(args, format);
        vsnprintf(text, (size_t)length + 1, format, args);
        va_end(args);
    }
    penguin_conio_bytes(text, length);
    if (text != few) __builtin_free(text);
    return length;
}
/* These follow window(); the ones of <conio.h>, with _, do not know it */
#undef putch
#undef cputs
#undef cprintf
#define putch penguin_conio_putch
#define cputs penguin_conio_cputs
#define cprintf penguin_conio_cprintf

/* ---- Cursor, window and colors ---- */

static __inline void gotoxy(int column, int row)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    if (!penguin_conio_view(&info, &area) || column < 1 || row < 1 ||
        column > area.Right - area.Left + 1 || row > area.Bottom - area.Top + 1) return;
    SetConsoleCursorPosition(penguin_conio_output(), penguin_conio_at(area.Left + column - 1, area.Top + row - 1));
}
static __inline int wherex(void)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    return penguin_conio_view(&info, &area) ? info.dwCursorPosition.X - area.Left + 1 : 0;
}
static __inline int wherey(void)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    return penguin_conio_view(&info, &area) ? info.dwCursorPosition.Y - area.Top + 1 : 0;
}
static __inline void window(int left, int top, int right, int bottom)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    if (!penguin_conio_view(&info, &area) || left < 1 || top < 1 || left > right || top > bottom ||
        right > info.srWindow.Right - info.srWindow.Left + 1 || bottom > info.srWindow.Bottom - info.srWindow.Top + 1) return;
    penguin_conio.left = left; penguin_conio.top = top;
    penguin_conio.right = right; penguin_conio.bottom = bottom;
    gotoxy(1, 1);
}
/* The lower half is the color of the text and the upper one the background,
 * both 0 to 15: BLINK gives a bright background instead of blinking */
static __inline void penguin_conio_colors(int keep, int change)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    if (penguin_conio_view(&info, &area)) SetConsoleTextAttribute(penguin_conio_output(), (WORD)((info.wAttributes & (0xff00 | keep)) | change));
}
static __inline void textattr(int attribute) { penguin_conio_colors(0, attribute & 0xff); }
static __inline void textcolor(int color)
{
    if (color >= 0 && color <= 15) penguin_conio_colors(0xf0, color);
    else if (color >= BLINK && color <= BLINK + 15) penguin_conio_colors(0x70, color);
}
static __inline void textbackground(int color) { if (color >= 0 && color <= 15) penguin_conio_colors(0x0f, color << 4); }
static __inline void highvideo(void) { penguin_conio_colors(0xff, 8); }
static __inline void lowvideo(void) { penguin_conio_colors(0xf7, 0); }
static __inline void normvideo(void) { textattr(LIGHTGRAY); }
static __inline void _setcursortype(int type)
{
    CONSOLE_CURSOR_INFO cursor;
    cursor.bVisible = type != _NOCURSOR;
    cursor.dwSize = type == _SOLIDCURSOR ? 100 : 25;
    SetConsoleCursorInfo(penguin_conio_output(), &cursor);
}

/* ---- Erasing and lines ---- */

static __inline void clrscr(void)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    if (!penguin_conio_view(&info, &area)) return;
    penguin_conio_blank(&info, area.Left, area.Top, area.Right, area.Bottom);
    SetConsoleCursorPosition(penguin_conio_output(), penguin_conio_at(area.Left, area.Top));
}
/* The cursor's place, when it is inside the window */
static __inline int penguin_conio_inside(CONSOLE_SCREEN_BUFFER_INFO *info, SMALL_RECT *area)
{
    return penguin_conio_view(info, area) && info->dwCursorPosition.X >= area->Left && info->dwCursorPosition.X <= area->Right &&
           info->dwCursorPosition.Y >= area->Top && info->dwCursorPosition.Y <= area->Bottom;
}
static __inline void clreol(void)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    if (penguin_conio_inside(&info, &area)) penguin_conio_blank(&info, info.dwCursorPosition.X, info.dwCursorPosition.Y, area.Right, info.dwCursorPosition.Y);
}
static __inline void insline(void)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    if (penguin_conio_inside(&info, &area)) penguin_conio_shift(&info, &area, info.dwCursorPosition.Y, 1);
}
static __inline void delline(void)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    if (penguin_conio_inside(&info, &area)) penguin_conio_shift(&info, &area, info.dwCursorPosition.Y, 0);
}
/* The size is the console's: a text mode only starts again */
static __inline void textmode(int mode)
{
    if (mode != LASTMODE) penguin_conio.mode = mode;
    else if (!penguin_conio.mode) penguin_conio.mode = C80;
    penguin_conio.left = 0;
    textattr(LIGHTGRAY);
    clrscr();
}
static __inline void gettextinfo(struct text_info *text)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    int width, height;
    __builtin_memset(text, 0, sizeof(*text));
    if (!penguin_conio_view(&info, &area)) return;
    width = info.srWindow.Right - info.srWindow.Left + 1; height = info.srWindow.Bottom - info.srWindow.Top + 1;
#define PENGUIN_CONIO_BYTE(value) (unsigned char)((value) > 255 ? 255 : (value))
    text->winleft = PENGUIN_CONIO_BYTE(area.Left - info.srWindow.Left + 1); text->wintop = PENGUIN_CONIO_BYTE(area.Top - info.srWindow.Top + 1);
    text->winright = PENGUIN_CONIO_BYTE(area.Right - info.srWindow.Left + 1); text->winbottom = PENGUIN_CONIO_BYTE(area.Bottom - info.srWindow.Top + 1);
    text->attribute = (unsigned char)info.wAttributes; text->normattr = LIGHTGRAY;
    text->currmode = (unsigned char)(penguin_conio.mode ? penguin_conio.mode : C80);
    text->screenwidth = PENGUIN_CONIO_BYTE(width); text->screenheight = PENGUIN_CONIO_BYTE(height);
    text->curx = PENGUIN_CONIO_BYTE(info.dwCursorPosition.X - area.Left + 1); text->cury = PENGUIN_CONIO_BYTE(info.dwCursorPosition.Y - area.Top + 1);
#undef PENGUIN_CONIO_BYTE
}

/* ---- Pieces of the screen: coordinates of the whole screen, not of window() ---- */

/* That piece in console coordinates; 0 when it does not fit */
static __inline int penguin_conio_piece(int left, int top, int right, int bottom, SMALL_RECT *piece)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    SMALL_RECT area;
    if (!penguin_conio_view(&info, &area) || left < 1 || top < 1 || left > right || top > bottom ||
        right > info.srWindow.Right - info.srWindow.Left + 1 || bottom > info.srWindow.Bottom - info.srWindow.Top + 1) return 0;
    piece->Left = (SHORT)(info.srWindow.Left + left - 1); piece->Right = (SHORT)(info.srWindow.Left + right - 1);
    piece->Top = (SHORT)(info.srWindow.Top + top - 1); piece->Bottom = (SHORT)(info.srWindow.Top + bottom - 1);
    return 1;
}
/* One row at a time: the console refuses large blocks */
static __inline int penguin_conio_row(CHAR_INFO *cells, const SMALL_RECT *piece, int y, int write)
{
    SMALL_RECT row = *piece;
    COORD size = penguin_conio_at(piece->Right - piece->Left + 1, 1), start = penguin_conio_at(0, 0);
    row.Top = row.Bottom = (SHORT)y;
    return write ? WriteConsoleOutputW(penguin_conio_output(), cells, size, start, &row) != 0
                 : ReadConsoleOutputW(penguin_conio_output(), cells, size, start, &row) != 0;
}
static __inline CHAR_INFO *penguin_conio_cells(const SMALL_RECT *piece, int height)
{
    return (CHAR_INFO *)__builtin_malloc((size_t)(piece->Right - piece->Left + 1) * (size_t)height * sizeof(CHAR_INFO));
}
/* Two bytes for each cell: the character, in Latin-1 when it has one, and its attribute */
static __inline int gettext(int left, int top, int right, int bottom, void *destination)
{
    unsigned char *out = (unsigned char *)destination;
    SMALL_RECT piece;
    CHAR_INFO *cells;
    int x, y, done = 1;
    if (!penguin_conio_piece(left, top, right, bottom, &piece) || !(cells = penguin_conio_cells(&piece, 1))) return 0;
    for (y = piece.Top; done && y <= piece.Bottom; y++) {
        done = penguin_conio_row(cells, &piece, y, 0);
        for (x = 0; done && x <= right - left; x++) {
            *out++ = (unsigned char)(cells[x].Char.UnicodeChar < 0x100 ? cells[x].Char.UnicodeChar : '?');
            *out++ = (unsigned char)cells[x].Attributes;
        }
    }
    __builtin_free(cells);
    return done;
}
static __inline int puttext(int left, int top, int right, int bottom, const void *source)
{
    const unsigned char *in = (const unsigned char *)source;
    SMALL_RECT piece;
    CHAR_INFO *cells;
    int x, y, done = 1;
    if (!penguin_conio_piece(left, top, right, bottom, &piece) || !(cells = penguin_conio_cells(&piece, 1))) return 0;
    for (y = piece.Top; done && y <= piece.Bottom; y++) {
        for (x = 0; x <= right - left; x++, in += 2) {
            cells[x].Char.UnicodeChar = (WCHAR)(in[0] < ' ' || (in[0] >= 0x7f && in[0] < 0xa0) ? '?' : in[0]);
            cells[x].Attributes = in[1];
        }
        done = penguin_conio_row(cells, &piece, y, 1);
    }
    __builtin_free(cells);
    return done;
}
/* A copy, as in Borland; the two pieces may overlap */
static __inline int movetext(int left, int top, int right, int bottom, int new_left, int new_top)
{
    SMALL_RECT from, to;
    CHAR_INFO *cells;
    int y, width = right - left + 1, height = bottom - top + 1, done = 1;
    if (!penguin_conio_piece(left, top, right, bottom, &from) ||
        !penguin_conio_piece(new_left, new_top, new_left + width - 1, new_top + height - 1, &to) || !(cells = penguin_conio_cells(&from, height))) return 0;
    for (y = 0; done && y < height; y++) done = penguin_conio_row(cells + (size_t)y * (size_t)width, &from, from.Top + y, 0);
    for (y = 0; done && y < height; y++) done = penguin_conio_row(cells + (size_t)y * (size_t)width, &to, to.Top + y, 1);
    __builtin_free(cells);
    return done;
}

/* ---- Passwords: the keys are not shown ---- */

static __inline char *getpass(const char *prompt)
{
    static char text[128];
    WCHAR wide[128];
    wint_t key;
    int length = 0, bytes;
    cputs(prompt);
    while ((key = _getwch()) != L'\r' && key != L'\n' && key != WEOF) {
        if (key == 3) { ExitProcess(0xC000013A); } /* Control-C, as the console does */
        if (key == L'\b') { if (length) length--; }
        else if (key == 0 || key == 0xE0) _getwch(); /* an arrow or function key is two codes */
        else if (length < 40) wide[length++] = (WCHAR)key; /* 40: up to three bytes each */
    }
    bytes = WideCharToMultiByte(GetConsoleOutputCP(), 0, wide, length, text, (int)sizeof(text) - 1, NULL, NULL);
    text[bytes > 0 ? bytes : 0] = 0;
    putch('\n');
    return text;
}
#endif
