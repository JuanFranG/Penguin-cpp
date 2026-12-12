/* Shared by the matrix cases: one line per check, parsed by ../run.py. */
#ifndef PENGUIN_MATRIX_CHECK_H
#define PENGUIN_MATRIX_CHECK_H
#include <stdio.h>
static int matrix_failures = 0;
static void matrix_check(const char *id, int ok, const char *detail)
{
    printf("CHECK %s %s %s\n", id, ok ? "PASS" : "FAIL", detail ? detail : "");
    if (!ok) matrix_failures++;
    fflush(stdout);
}
#define CHECK(id, expr) matrix_check(id, (expr) ? 1 : 0, #expr)
/* Asks run.py for keyboard input; it answers with the bytes defined for the tag. */
static void matrix_wait_input(const char *tag) { printf("WAIT_INPUT %s\n", tag); fflush(stdout); }
static int matrix_done(void) { printf("CASE_DONE failures=%d\n", matrix_failures); fflush(stdout); return 0; }
#endif
