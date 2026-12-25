/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. conio.h for macOS and Linux programs, with the
 * names that MinGW's has on Windows. The Borland ones (gotoxy, textcolor...)
 * are in <conio2.h>, so programs that define their own keep compiling. */
#ifndef PENGUIN_NATIVE_CONIO_H
#define PENGUIN_NATIVE_CONIO_H
#include "penguin/console.h"

static __inline int _getch(void) { return penguin_getch(); }
static __inline int _getche(void) { return penguin_getche(); }
static __inline int _kbhit(void) { return penguin_kbhit(); }
static __inline int _ungetch(int key) { return penguin_ungetch(key); }
static __inline int _putch(int character) { return penguin_putch(character); }
static __inline int _cputs(const char *text) { return penguin_cputs(text); }
static __inline char *_cgets(char *buffer) { return penguin_cgets(buffer); }
static __inline int _cprintf(const char *format, ...)
{
    int result;
    va_list args;
    va_start(args, format);
    result = penguin_vcprintf(format, args);
    va_end(args);
    return result;
}
#include "../../common/include/penguin/console_scan.h"
#define _cscanf penguin_cscanf

#ifndef NO_OLDNAMES
static __inline int getch(void) { return penguin_getch(); }
static __inline int getche(void) { return penguin_getche(); }
static __inline int kbhit(void) { return penguin_kbhit(); }
static __inline int ungetch(int key) { return penguin_ungetch(key); }
static __inline int putch(int character) { return penguin_putch(character); }
#define cputs _cputs
#define cgets _cgets
#define cprintf _cprintf
#define cscanf penguin_cscanf
#endif
#endif
