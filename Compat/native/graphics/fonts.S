/* SPDX-License-Identifier: MIT
 * The Liberation fonts (SIL OFL 1.1, Fonts/Liberation/LICENSE) inside the
 * library, so that a program draws the same text on any computer. */
#ifdef __APPLE__
    .section __TEXT,__const
#define MONO _penguin_font_mono
#define SANS _penguin_font_sans
#define SERIF _penguin_font_serif
#define END _penguin_font_end
#else
    .section .rodata
#define MONO penguin_font_mono
#define SANS penguin_font_sans
#define SERIF penguin_font_serif
#define END penguin_font_end
#endif
    .globl MONO
    .globl SANS
    .globl SERIF
    .globl END
    .p2align 3
MONO:
    .incbin "LiberationMono-Regular.ttf"
    .p2align 3
SANS:
    .incbin "LiberationSans-Regular.ttf"
    .p2align 3
SERIF:
    .incbin "LiberationSerif-Regular.ttf"
    .p2align 3
END:
    .long 0
#ifndef __APPLE__
    .section .note.GNU-stack,"",%progbits
#endif
