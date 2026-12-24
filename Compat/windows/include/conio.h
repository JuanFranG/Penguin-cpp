/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. MinGW's own conio.h, unchanged, plus link
 * aliases and a console reader for cscanf. It adds no Borland functions or
 * color names: those are opt-in through <conio2.h>, so programs defining
 * their own gotoxy keep compiling.
 */
#ifndef PENGUIN_WINDOWS_CONIO_H
#define PENGUIN_WINDOWS_CONIO_H
#include_next <conio.h>

#include <stdarg.h>
#include <stdio.h>

/* Wine's ucrtbase aborts in _cscanf, so read the console here. Each conversion
 * collects its characters with _getche, as the CRT does, and sscanf converts
 * them. The first character that does not fit stays pending, also as the CRT.
 * shortcut: a token longer than 255 characters is split; grow the buffer then. */
static __inline int penguin_conio_getche(void)
{
    int c = _getche();
    if (c == 0 || c == 0xe0) { _getch(); return penguin_conio_getche(); } /* arrow or function key */
    return c;
}
static __inline int penguin_conio_space(int c) { return c == ' ' || (c >= 9 && c <= 13); }
static __inline int penguin_conio_accepts(const char *spec, int kind, int c)
{
    char text[2], found[2];
    if (kind == 'c') return 1;
    if (kind == '[') {
        text[0] = (char)c; text[1] = 0;
        return c && sscanf(text, spec, found) == 1;
    }
    if (penguin_conio_space(c)) return 0;
    if (kind == 's' || (c >= '0' && c <= '9') || c == '+' || c == '-') return 1;
    if (kind == 'd' || kind == 'u') return 0;
    if ((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z')) return 1;
    return c == '.' && kind != 'i' && kind != 'x' && kind != 'X' && kind != 'o' && kind != 'p';
}
static __inline int penguin_vcscanf(const char *format, va_list args)
{
    int done = 0, total = 0;
    while (*format) {
        char spec[80], one[80], token[256];
        int n = 0, m = 0, length = 0, width = 0, skip = 0, c, kind;
        void *target;
        if (penguin_conio_space(*format)) {
            while (penguin_conio_space(*format)) format++;
            if (!*format) break; /* do not wait for a key after the last conversion */
            do { c = penguin_conio_getche(); total++; } while (penguin_conio_space(c));
            _ungetch(c); total--;
            continue;
        }
        if (*format != '%' || format[1] == '%') {
            if (*format == '%') format++;
            c = penguin_conio_getche();
            if (c != (unsigned char)*format) { _ungetch(c); return done; }
            format++; total++;
            continue;
        }
        spec[n++] = *format++;
        one[m++] = '%'; one[m++] = '1';
        if (*format == '*') { skip = 1; format++; }
        while (*format >= '0' && *format <= '9') width = width * 10 + (*format++ - '0');
        while (*format == 'h' || *format == 'l' || *format == 'L' || *format == 'I' ||
               *format == 'j' || *format == 'z' || *format == 't' ||
               (n > 1 && spec[n - 1] == 'I' && (*format == '6' || *format == '3')) ||
               (n > 2 && spec[n - 2] == 'I' && (*format == '4' || *format == '2')))
            if (n < 8) spec[n++] = *format++; else return done;
        kind = (unsigned char)*format;
        if (!kind) return done;
        spec[n++] = one[m++] = *format++;
        if (kind == '[') {
            int first = 1;
            if (*format == '^') spec[n++] = one[m++] = *format++;
            while (*format && (first || *format != ']') && n < 78) {
                spec[n++] = one[m++] = *format++; first = 0;
            }
            if (*format != ']') return done;
            spec[n++] = one[m++] = *format++;
        }
        spec[n] = one[m] = 0;
        target = skip ? NULL : va_arg(args, void *);
        if (kind == 'n') { if (target) *(int *)target = total; continue; }
        if (!width) width = kind == 'c' ? 1 : 255;
        if (width > 255) width = 255;
        for (;;) {
            c = penguin_conio_getche();
            if (c == '\b' && kind != 'c') { /* rub out the last character of this token */
                if (length) { length--; total--; _putch(' '); _putch('\b'); }
                continue;
            }
            if (length || kind == 'c' || kind == '[' || !penguin_conio_space(c)) {
                if (!penguin_conio_accepts(one, kind, c)) { _ungetch(c); break; }
                token[length++] = (char)c;
            }
            total++;
            if (length == width) break;
        }
        if (!length) return done;
        token[length] = 0;
        if (kind == 'c') {
            for (c = 0; target && c < length; c++) ((char *)target)[c] = token[c];
        } else if (target && sscanf(token, spec, target) != 1) return done;
        if (target) done++;
    }
    return done;
}
static __inline int penguin_cscanf(const char *format, ...)
{
    int result;
    va_list args;
    va_start(args, format);
    result = penguin_vcscanf(format, args);
    va_end(args);
    return result;
}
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
