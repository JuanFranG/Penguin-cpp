// Dev-C++ classroom code: <conio.h> stays MinGW's, so a program may define its
// own gotoxy/clrscr and use RED/GREEN names. Borland names are opt-in via <conio2.h>.
#include <windows.h>
#include <conio.h>
#include <cstdio>
#include "check.h"

enum Semaforo { RED, YELLOW, GREEN };

void gotoxy(int x, int y)
{
    COORD c = {(SHORT)x, (SHORT)y};
    SetConsoleCursorPosition(GetStdHandle(STD_OUTPUT_HANDLE), c);
}

void clrscr() { system("cls"); }

int main()
{
    clrscr();
    gotoxy(4, 2);
    CONSOLE_SCREEN_BUFFER_INFO info;
    BOOL ok = GetConsoleScreenBufferInfo(GetStdHandle(STD_OUTPUT_HANDLE), &info);
    CHECK("conio_user_code.own_gotoxy", ok && info.dwCursorPosition.X == 4 && info.dwCursorPosition.Y == 2);
    Semaforo s = GREEN;
    CHECK("conio_user_code.own_enum", s == 2 && RED == 0);
    return matrix_done();
}
