/* SPDX-License-Identifier: MIT
 * The types and constants of Borland's conio.h, for every conio2.h. */
#ifndef PENGUIN_TEXT_SCREEN_H
#define PENGUIN_TEXT_SCREEN_H
#include "colors.h"
#ifndef BLINK
#define BLINK 128
#endif
enum text_modes { LASTMODE = -1, BW40 = 0, C40 = 1, BW80 = 2, C80 = 3, MONO = 7, C4350 = 64 };
#define _NOCURSOR 0
#define _SOLIDCURSOR 1
#define _NORMALCURSOR 2
struct text_info {
    unsigned char winleft, wintop, winright, winbottom;
    unsigned char attribute, normattr, currmode;
    unsigned char screenheight, screenwidth;
    unsigned char curx, cury;
};
#endif
