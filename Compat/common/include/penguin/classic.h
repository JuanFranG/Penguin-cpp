/* SPDX-License-Identifier: MIT
 * Penguin cpp contributors. The functions that the C library of Windows adds to
 * <stdlib.h> and <string.h>, for macOS and Linux. Penguin gives this file to the
 * programs that call them and do not have their own, as -Ditoa=penguin_itoa.
 * It goes before the program: no system header here, they depend on its macros. */
#ifndef PENGUIN_CLASSIC_H
#define PENGUIN_CLASSIC_H
#ifndef _WIN32

static __inline char *penguin_ultoa(unsigned long value, char *text, int base)
{
    char digits[8 * sizeof(long)];
    int count = 0, i = 0;
    if (base >= 2 && base <= 36)
        do {
            digits[count++] = "0123456789abcdefghijklmnopqrstuvwxyz"[value % (unsigned long)base];
            value /= (unsigned long)base;
        } while (value);
    while (count) text[i++] = digits[--count];
    text[i] = 0;
    return text;
}

/* Only base 10 has a sign: in the others, the bits of the number. A long of
 * Windows has 32, but here it keeps the ones of this system. */
static __inline char *penguin_ltoa(long value, char *text, int base)
{
    if (base != 10 || value >= 0) return penguin_ultoa((unsigned long)value, text, base);
    *text = '-';
    penguin_ultoa(0UL - (unsigned long)value, text + 1, base);
    return text;
}

static __inline char *penguin_itoa(int value, char *text, int base)
{
    return base == 10 ? penguin_ltoa(value, text, base) : penguin_ultoa((unsigned int)value, text, base);
}

static __inline char *penguin_strrev(char *text)
{
    char *left = text, *right = text;
    while (*right) ++right;
    while (left < right) {
        char c = *--right;
        *right = *left;
        *left++ = c;
    }
    return text;
}

/* Only the letters of English, as in a Windows program that did not call setlocale */
static __inline char *penguin_strupr(char *text)
{
    char *c;
    for (c = text; *c; ++c) if (*c >= 'a' && *c <= 'z') *c = (char)(*c - 32);
    return text;
}

static __inline char *penguin_strlwr(char *text)
{
    char *c;
    for (c = text; *c; ++c) if (*c >= 'A' && *c <= 'Z') *c = (char)(*c + 32);
    return text;
}

static __inline int penguin_strnicmp(const char *a, const char *b, __SIZE_TYPE__ count)
{
    for (; count; --count, ++a, ++b) {
        int x = (unsigned char)*a, y = (unsigned char)*b;
        if (x >= 'A' && x <= 'Z') x += 32;
        if (y >= 'A' && y <= 'Z') y += 32;
        if (x != y || !x) return x - y;
    }
    return 0;
}

static __inline int penguin_stricmp(const char *a, const char *b)
{
    return penguin_strnicmp(a, b, (__SIZE_TYPE__)-1);
}
#define penguin_strcmpi penguin_stricmp

#endif
#endif
