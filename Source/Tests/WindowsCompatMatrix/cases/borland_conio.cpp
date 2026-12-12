#include <conio2.h>
#include "check.h"

int main()
{
    HANDLE output = GetStdHandle(STD_OUTPUT_HANDLE);
    CONSOLE_SCREEN_BUFFER_INFO original, info;
    CHECK("borland_conio.console", GetConsoleScreenBufferInfo(output, &original));
    gotoxy(5, 5);
    int x = wherex(), y = wherey();
    CHECK("borland_conio.coordinates", x == 5 && y == 5);
    gotoxy(5, 5);
    gotoxy(0, 1); gotoxy(32767, 32767);
    x = wherex(); y = wherey();
    CHECK("borland_conio.invalid_coordinates", x == 5 && y == 5);
    textbackground(BLUE); textcolor(YELLOW);
    GetConsoleScreenBufferInfo(output, &info);
    CHECK("borland_conio.colors", (info.wAttributes & 0xff) == 0x1e);
    textcolor(-1); textbackground(16);
    GetConsoleScreenBufferInfo(output, &info);
    CHECK("borland_conio.invalid_colors", (info.wAttributes & 0xff) == 0x1e);
    gotoxy(1, 1); cprintf("X");
    clrscr();
    x = wherex(); y = wherey();
    GetConsoleScreenBufferInfo(output, &info);
    COORD top = {info.srWindow.Left, info.srWindow.Top};
    WCHAR character = 0; WORD attribute = 0; DWORD count = 0;
    BOOL cleared = ReadConsoleOutputCharacterW(output, &character, 1, top, &count);
    BOOL colored = ReadConsoleOutputAttribute(output, &attribute, 1, top, &count);
    CHECK("borland_conio.clear_position", x == 1 && y == 1);
    CHECK("borland_conio.clear_text", cleared && character == L' ');
    CHECK("borland_conio.clear_attribute", colored && (attribute & 0xff) == 0x1e);
    CHECK("borland_conio.keyboard_preserved", _kbhit() == 0);
    SetConsoleTextAttribute(output, original.wAttributes);
    return matrix_done();
}
