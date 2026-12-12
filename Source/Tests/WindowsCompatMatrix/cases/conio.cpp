// MinGW conio.h: _kbhit, _getch (including arrow keys), _putch, cin after getch.
#include <conio.h>
#include <windows.h>
#include <iostream>
#include <string>
#include <cstring>
#include "check.h"

int main()
{
    CHECK("conio.kbhit_idle", !kbhit() && !_kbhit());

    matrix_wait_input("letter");          // run.py sends "a"
    DWORD t0 = GetTickCount();
    while (!_kbhit() && GetTickCount() - t0 < 10000) Sleep(10);
    CHECK("conio.kbhit_after_key", kbhit() && _kbhit());
    int c = _getch();
    CHECK("conio.getch_letter", c == 'a');

    matrix_wait_input("arrow_up");        // run.py sends ESC [ A
    int first = _getch();
    int second = (first == 0 || first == 224) ? _getch() : -1;
    printf("INFO conio.arrow_up codes %d %d\n", first, second);
    CHECK("conio.getch_arrow_up", (first == 224 || first == 0) && second == 72);

    matrix_wait_input("enter");           // run.py sends CR
    CHECK("conio.getch_enter", _getch() == '\r');

    CHECK("conio.putch", _putch('Z') == 'Z' && putch('Y') == 'Y');
    printf("\n");

    matrix_wait_input("line");            // run.py sends "hola mundo" CR
    std::string line;
    std::getline(std::cin, line);
    CHECK("conio.cin_after_getch", line == "hola mundo");
    CHECK("conio.ungetch", ungetch('u') == 'u' && getch() == 'u');
    CHECK("conio.cputs", cputs("CONIO_CPUTS_OK") == 0);
    CHECK("conio.cprintf", cprintf("CONIO_CPRINTF_%d\n", 42) > 0);
    FlushConsoleInputBuffer(GetStdHandle(STD_INPUT_HANDLE));
    matrix_wait_input("echo");
    CHECK("conio.getche", getche() == 'e');
    return matrix_done();
}
