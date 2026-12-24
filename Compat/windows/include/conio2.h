/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. Opt-in Borland-style console extension for Win32,
 * included as <conio2.h> like Dev-C++'s historical conio2 package. <conio.h>
 * stays MinGW's own, so programs that define their own gotoxy/clrscr or use
 * RED/GREEN names keep compiling. Coordinates are 1-based within the visible
 * console viewport. This does not implement Borland window(), text modes, or
 * direct video-memory access.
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
#include <stdio.h>

#include "../../common/include/penguin/colors.h"

static __inline void gotoxy(int column, int row)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    HANDLE output = GetStdHandle(STD_OUTPUT_HANDLE);
    COORD position;
    fflush(stdout);
    if (!GetConsoleScreenBufferInfo(output, &info) || column < 1 || row < 1 ||
        column > info.srWindow.Right - info.srWindow.Left + 1 ||
        row > info.srWindow.Bottom - info.srWindow.Top + 1) return;
    position.X = (SHORT)(info.srWindow.Left + column - 1);
    position.Y = (SHORT)(info.srWindow.Top + row - 1);
    SetConsoleCursorPosition(output, position);
}

static __inline int wherex(void)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    fflush(stdout);
    if (!GetConsoleScreenBufferInfo(GetStdHandle(STD_OUTPUT_HANDLE), &info)) return 0;
    return info.dwCursorPosition.X - info.srWindow.Left + 1;
}

static __inline int wherey(void)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    fflush(stdout);
    if (!GetConsoleScreenBufferInfo(GetStdHandle(STD_OUTPUT_HANDLE), &info)) return 0;
    return info.dwCursorPosition.Y - info.srWindow.Top + 1;
}

static __inline void textcolor(int color)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    HANDLE output = GetStdHandle(STD_OUTPUT_HANDLE);
    fflush(stdout);
    if (color < 0 || color > 15 || !GetConsoleScreenBufferInfo(output, &info)) return;
    SetConsoleTextAttribute(output, (WORD)((info.wAttributes & ~0x0f) | color));
}

static __inline void textbackground(int color)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    HANDLE output = GetStdHandle(STD_OUTPUT_HANDLE);
    fflush(stdout);
    if (color < 0 || color > 15 || !GetConsoleScreenBufferInfo(output, &info)) return;
    SetConsoleTextAttribute(output, (WORD)((info.wAttributes & ~0xf0) | (color << 4)));
}

static __inline void clrscr(void)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    HANDLE output = GetStdHandle(STD_OUTPUT_HANDLE);
    COORD position;
    DWORD written, width;
    int row;
    fflush(stdout);
    if (!GetConsoleScreenBufferInfo(output, &info)) return;
    width = (DWORD)(info.srWindow.Right - info.srWindow.Left + 1);
    position.X = info.srWindow.Left;
    for (row = info.srWindow.Top; row <= info.srWindow.Bottom; ++row) {
        position.Y = (SHORT)row;
        FillConsoleOutputCharacterW(output, L' ', width, position, &written);
        FillConsoleOutputAttribute(output, info.wAttributes, width, position, &written);
    }
    position.Y = info.srWindow.Top;
    SetConsoleCursorPosition(output, position);
}
#endif
