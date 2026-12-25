/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. The Borland console for macOS and Linux programs.
 * Coordinates start at 1 and are relative to window(). gettext, movetext and
 * the like know the text written with these functions, not the one that cout
 * or printf wrote: a terminal does not let a program read its screen. */
#ifndef PENGUIN_NATIVE_CONIO2_H
#define PENGUIN_NATIVE_CONIO2_H
#include "conio.h"
#include "../../common/include/penguin/text_screen.h"

static __inline void clrscr(void) { penguin_clrscr(); }
static __inline void clreol(void) { penguin_clreol(); }
static __inline void insline(void) { penguin_insline(); }
static __inline void delline(void) { penguin_delline(); }
static __inline void gotoxy(int column, int row) { penguin_gotoxy(column, row); }
static __inline int wherex(void) { return penguin_wherex(); }
static __inline int wherey(void) { return penguin_wherey(); }
static __inline void window(int left, int top, int right, int bottom) { penguin_window(left, top, right, bottom); }
static __inline void textattr(int attribute) { penguin_textattr(attribute); }
/* The upper half of an attribute is the background, 0 to 15, as in the Windows
 * console: BLINK gives a bright background instead of blinking */
static __inline void textcolor(int color)
{
    if (color >= 0 && color <= 15) penguin_textattr((penguin_attribute() & 0xf0) | color);
    else if (color >= BLINK && color <= BLINK + 15) penguin_textattr((penguin_attribute() & 0x70) | color);
}
static __inline void textbackground(int color)
{
    if (color >= 0 && color <= 15) penguin_textattr((penguin_attribute() & 0x0f) | (color << 4));
}
static __inline void highvideo(void) { penguin_textattr(penguin_attribute() | 8); }
static __inline void lowvideo(void) { penguin_textattr(penguin_attribute() & ~8); }
static __inline void normvideo(void) { penguin_textattr(LIGHTGRAY); }
static __inline void textmode(int mode) { penguin_textmode(mode); }
static __inline void _setcursortype(int type) { penguin_setcursortype(type); }
static __inline int puttext(int left, int top, int right, int bottom, const void *cells)
{ return penguin_puttext(left, top, right, bottom, cells); }
static __inline int movetext(int left, int top, int right, int bottom, int new_left, int new_top)
{ return penguin_movetext(left, top, right, bottom, new_left, new_top); }
static __inline void gettextinfo(struct text_info *info) { penguin_gettextinfo(info); }
/* The system's own headers declare functions with these two names */
#define gettext penguin_gettext
#define getpass penguin_getpass
#endif
