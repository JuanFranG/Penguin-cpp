/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. The functions in libpenguin-native.a behind
 * conio.h and conio2.h. Programs use the names in those headers. */
#ifndef PENGUIN_NATIVE_CONSOLE_H
#define PENGUIN_NATIVE_CONSOLE_H
#include <stdarg.h>
#ifdef __cplusplus
extern "C" {
#endif
struct text_info; /* in penguin/text_screen.h */
int penguin_getch(void);
int penguin_getche(void);
int penguin_kbhit(void);
int penguin_ungetch(int key);
int penguin_putch(int character);
int penguin_cputs(const char *text);
char *penguin_cgets(char *buffer);
int penguin_vcprintf(const char *format, va_list args);
char *penguin_getpass(const char *prompt);
void penguin_clrscr(void);
void penguin_cls(void);
void penguin_clreol(void);
void penguin_insline(void);
void penguin_delline(void);
void penguin_gotoxy(int column, int row);
int penguin_wherex(void);
int penguin_wherey(void);
void penguin_window(int left, int top, int right, int bottom);
void penguin_textattr(int attribute);
int penguin_attribute(void);
void penguin_textmode(int mode);
void penguin_setcursortype(int type);
int penguin_gettext(int left, int top, int right, int bottom, void *cells);
int penguin_puttext(int left, int top, int right, int bottom, const void *cells);
int penguin_movetext(int left, int top, int right, int bottom, int new_left, int new_top);
void penguin_gettextinfo(struct text_info *info);
/* Gives the keyboard back to cin and to other programs */
void penguin_console_release(void);
#ifdef __cplusplus
}
#endif
#endif
