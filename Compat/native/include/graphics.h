/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. graphics.h for macOS and Linux, without Wine. The
 * drawing is in common/include/penguin/bgi.h; the window, the text, the image
 * files and the dialogs are in libpenguin-graphics.a (../graphics/bgi.c), with
 * SDL3 and FreeType inside. On macOS the program needs -Wl,-e,_penguin_entry:
 * windows belong to the first thread there, so main runs in another one.
 */
#ifndef PENGUIN_NATIVE_GRAPHICS_H
#define PENGUIN_NATIVE_GRAPHICS_H
#pragma GCC system_header
#include <conio.h> /* before the getch/kbhit names of bgi.h replace its own */
#include <stddef.h>

/* The mouse messages that WinBGIm takes from windows.h */
enum {
    WM_MOUSEFIRST = 0x200, WM_MOUSEMOVE = 0x200, WM_LBUTTONDOWN, WM_LBUTTONUP, WM_LBUTTONDBLCLK,
    WM_RBUTTONDOWN, WM_RBUTTONUP, WM_RBUTTONDBLCLK, WM_MBUTTONDOWN, WM_MBUTTONUP, WM_MBUTTONDBLCLK,
    WM_MOUSEWHEEL, WM_XBUTTONDOWN, WM_XBUTTONUP, WM_XBUTTONDBLCLK, WM_MOUSEHWHEEL, WM_MOUSELAST = WM_MOUSEHWHEEL
};

typedef struct { void *window, *renderer, *texture, *key; } penguin_bgi_system;
#define PENGUIN_BGI_LIBRARY
#define PENGUIN_BGI_SYSTEM extern
#define PENGUIN_BGI_PATH 4096
#include "../../common/include/penguin/bgi.h"
#endif
