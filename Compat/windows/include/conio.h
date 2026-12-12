/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. MinGW's own conio.h, unchanged, plus two link
 * aliases. It adds no Borland functions or color names: those are opt-in
 * through <conio2.h>, so programs defining their own gotoxy keep compiling.
 */
#ifndef PENGUIN_WINDOWS_CONIO_H
#define PENGUIN_WINDOWS_CONIO_H
#include_next <conio.h>

/* LLVM-MinGW/UCRT declares these old spellings without exporting their
 * aliases. Use the CRT implementations with the same console contracts. */
#if defined(_UCRT) && !defined(NO_OLDNAMES)
#ifndef cputs
#define cputs _cputs
#endif
#ifndef cgets
#define cgets _cgets
#endif
#endif
#endif
