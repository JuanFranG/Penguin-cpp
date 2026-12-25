/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. MinGW's own conio.h, unchanged, plus link
 * aliases and a console reader for cscanf. It adds no Borland functions or
 * color names: those are opt-in through <conio2.h>, so programs defining
 * their own gotoxy keep compiling.
 */
#ifndef PENGUIN_WINDOWS_CONIO_H
#define PENGUIN_WINDOWS_CONIO_H
#include_next <conio.h>

#include "../../common/include/penguin/console_scan.h"
#define _cscanf penguin_cscanf

/* MinGW declares these old spellings, but neither LLVM/UCRT nor GCC/MSVCRT
 * exports them. Use the CRT implementations with the same console contracts. */
#ifndef NO_OLDNAMES
#ifndef cputs
#define cputs _cputs
#endif
#ifndef cgets
#define cgets _cgets
#endif
#ifndef cprintf
#define cprintf _cprintf
#endif
#ifndef cscanf
#define cscanf penguin_cscanf
#endif
#endif
#endif
