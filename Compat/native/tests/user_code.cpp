// Classroom code with its own gotoxy, clrscr and color names must keep compiling.
#include <conio.h>
#include <cstdlib>
#include "check.h"

enum Semaforo { RED, YELLOW, GREEN };
void gotoxy(int x, int y) { printf("\033[%d;%dH", y, x); }
void clrscr() { system("cls"); }
int window = 3;

int main()
{
    clrscr();
    gotoxy(4, 2);
    Semaforo s = GREEN;
    CHECK("user_code.own_names", s == 2 && RED == 0 && window == 3 && YELLOW == 1);
    return matrix_done();
}
