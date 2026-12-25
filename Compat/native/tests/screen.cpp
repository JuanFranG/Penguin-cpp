// The Borland screen, in every system. Each snapshot is compared with screen_expected.py.
#include <conio2.h>
#include <cstring>
#include <iostream>
#include "check.h"
#ifndef _WIN32
#include <unistd.h> // declares its own getpass
#endif
using namespace std;

static int failures;
static void expect(bool ok, int line) { if (!ok) { failures++; cerr << "line " << line << "\n"; } }
#define EXPECT(x) expect((x), __LINE__)
#ifdef _WIN32 // run.py of the matrix reads these files
static void snapshot(const char *name)
{
    CONSOLE_SCREEN_BUFFER_INFO info;
    cout << flush;
    GetConsoleScreenBufferInfo(GetStdHandle(STD_OUTPUT_HANDLE), &info);
    FILE *out = fopen((string("screen-") + name + ".txt").c_str(), "wb");
    for (int y = info.srWindow.Top; y <= info.srWindow.Bottom; y++)
        for (int x = info.srWindow.Left; x <= info.srWindow.Right; x++) {
            WCHAR c = 0; WORD attribute = 0; DWORD count; COORD at = {(SHORT)x, (SHORT)y};
            ReadConsoleOutputCharacterW(GetStdHandle(STD_OUTPUT_HANDLE), &c, 1, at, &count);
            ReadConsoleOutputAttribute(GetStdHandle(STD_OUTPUT_HANDLE), &attribute, 1, at, &count);
            fprintf(out, "%d %d%c", c, attribute & 255, x == info.srWindow.Right ? '\n' : ' ');
        }
    fclose(out);
}
#else // and the one here, its own terminal
static void snapshot(const char *name) { cout << "\033]9;" << name << "\a" << flush; }
#endif

int main()
{
    clrscr();
    EXPECT(wherex() == 1 && wherey() == 1);
    gotoxy(5, 3); cputs("hola");
    EXPECT(wherex() == 9 && wherey() == 3);
    cout << "XY" << flush; // moves the cursor behind our back
    EXPECT(wherex() == 11 && wherey() == 3);
    gotoxy(0, 1); gotoxy(500, 500);
    EXPECT(wherex() == 11 && wherey() == 3);
    textcolor(YELLOW); textbackground(BLUE);
    gotoxy(1, 1); cprintf("%s %d", "a\xc3\xb1o", 42);
    EXPECT(wherex() == 7);
    snapshot("text");

    clreol(); gotoxy(1, 2); insline(); gotoxy(1, 1); putch('>');
    snapshot("lines");
    gotoxy(1, 2); delline();
    snapshot("deleted");

    textattr(LIGHTGRAY); clrscr();
    window(10, 5, 14, 7);
    EXPECT(wherex() == 1 && wherey() == 1);
    textbackground(RED); clrscr();
    cputs("abcdefgh\nxyz"); // wraps at the edge of the window
    snapshot("window");
    cputs("\n4\n5"); // scrolls only the window
    snapshot("scroll");
    text_info info; gettextinfo(&info);
    EXPECT(info.winleft == 10 && info.wintop == 5 && info.winright == 14 && info.winbottom == 7);
    EXPECT(info.screenwidth == 40 && info.screenheight == 12 && info.attribute == (RED << 4 | LIGHTGRAY) && info.curx == 2 && info.cury == 3);
    gotoxy(1, 2); insline(); gotoxy(2, 1); clreol();
    snapshot("window_edit");

    window(1, 1, 40, 12); textattr(WHITE); clrscr();
    gotoxy(2, 2); cputs("AB"); gotoxy(2, 3); textcolor(LIGHTGREEN); cputs("CD");
    char cells[8];
    EXPECT(gettext(2, 2, 3, 3, cells) == 1 && !memcmp(cells, "A\x0f" "B\x0f" "C\x0a" "D\x0a", 8));
    EXPECT(gettext(0, 1, 2, 2, cells) == 0 && puttext(40, 1, 41, 1, cells) == 0);
    EXPECT(movetext(2, 2, 3, 3, 3, 3) == 1); // overlaps itself
    cells[0] = 'Z'; EXPECT(puttext(20, 5, 21, 6, cells) == 1);
    char accents[6] = {(char)0xF1, 0x2F, ' ', 0x2F, (char)0xE9, 0x2F}; // Latin-1
    char again[6]; EXPECT(puttext(10, 7, 12, 7, accents) == 1 && gettext(10, 7, 12, 7, again) == 1 && !memcmp(accents, again, 6));
    snapshot("cells");
    highvideo(); EXPECT(wherex() == 4 && wherey() == 3);
    normvideo(); lowvideo(); gettextinfo(&info); EXPECT(info.attribute == LIGHTGRAY);
    textcolor(RED | BLINK); gettextinfo(&info); EXPECT(info.attribute == (0x80 | RED));
    clrscr(); window(37, 11, 40, 12); cputs("abcdefg"); // the corner must not scroll the screen
    EXPECT(wherex() == 4 && wherey() == 2);
    gotoxy(5, 1); EXPECT(wherex() == 4);
    textattr(LIGHTGRAY);
    snapshot("corner");
    textmode(C80); EXPECT(wherex() == 1);
    gettextinfo(&info); EXPECT(info.winright == 40 && info.currmode == C80);
    _setcursortype(_NOCURSOR); _setcursortype(_NORMALCURSOR);
    cprintf("%0600d", 1); // longer than the internal buffer
    clrscr();
    CHECK("screen.positions", failures == 0);
    matrix_wait_input("password");
    CHECK("screen.getpass", !strcmp(getpass("Clave: "), "secreto"));
    return matrix_done();
}
