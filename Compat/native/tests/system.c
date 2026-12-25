/* system() with the commands of Windows, in C. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include "check.h"

static int file_is(const char *text)
{
    char found[64] = "";
    FILE *f = fopen("system.txt", "r");
    if (f) { found[fread(found, 1, 63, f)] = 0; fclose(f); }
    remove("system.txt");
    return !strcmp(found, text);
}
static int exit_code(int status) { return WIFEXITED(status) ? WEXITSTATUS(status) : -1; }
int main(void)
{
    int number = 0;
    CHECK("system.shell_available", system(NULL) != 0);
    CHECK("system.exit_code", exit_code(system("exit 7")) == 7);
    CHECK("system.unknown", exit_code(system("pausex 2>/dev/null")) == 127);
    CHECK("system.untouched", system("echo \"a & b\" > system.txt; echo c >> system.txt") == 0 && file_is("a & b\nc\n"));
    CHECK("system.environment", system("test \"$HOME\"") == 0);
    matrix_wait_input("pause");
    printf("no newline"); /* must appear before the message */
    CHECK("system.pause", system("PAUSE") == 0);
    matrix_wait_input("quiet");
    CHECK("system.quiet_pause", system("pause > nul") == 0);
    matrix_wait_input("arrow");
    CHECK("system.pause_with_an_arrow", system("@pause>nul") == 0);
    matrix_wait_input("compound");
    CHECK("system.compound", system("echo A> system.txt & pause >nul & echo B>> system.txt") == 0 && file_is("A\nB\n"));
    CHECK("system.and", exit_code(system("exit 5 && pause")) == 5);
    CHECK("system.or", system("cls || clear") == 0);
    CHECK("system.nul", system("cls & echo hidden > NUL") == 0);
    CHECK("system.quoted", system("echo \"x & pause\" > system.txt && chcp 65001 > nul") == 0 && file_is("x & pause\n"));
    CHECK("system.color", system("color 1E") == 0 && system("color 77") != 0 && system("color zz") != 0 && system("color") == 0);
    CHECK("system.title", system("title Mi programa & cls") == 0);
    matrix_wait_input("number");
    CHECK("system.scanf_afterwards", scanf("%d", &number) == 1 && number == 42);
    return matrix_done();
}
