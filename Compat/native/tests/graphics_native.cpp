// graphics.h where macOS and Linux differ from Windows: main in another thread,
// cin, several files and formats, names of the program, repeated windows.
#include <graphics.h>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <string>
#include "check.h"
using namespace std;

struct Global { string text; Global() : text("before main") {} ~Global() { puts("GLOBAL_DESTROYED"); } } global;
typedef int DWORD, HWND; // graphics.h must not take the Windows names
int RGB(int value) { return value; }

static int deep(int left) { volatile char room[4096]; room[0] = (char)left; return left ? deep(left - 1) + room[0] * 0 : 1; }

static int count_color(int left, int top, int right, int bottom, unsigned color)
{
    int total = 0;
    for (int y = top; y <= bottom; y++) for (int x = left; x <= right; x++) total += getpixel(x, y) == color;
    return total;
}

int main(int argc, char **argv)
{
    CHECK("native.arguments", argc == 3 && string(argv[1]) == "uno" && string(argv[2]) == "dos tres" && global.text == "before main");
    CHECK("native.names", RGB(3) == 3 && sizeof(DWORD) + sizeof(HWND) == 8 && fabs(y1(1.0) + 0.7812) < .001);
    CHECK("native.recursion", deep(1500) == 1); // 6 MB of stack
    matrix_wait_input("number");
    int number = 0;
    cin >> number;
    CHECK("native.cin_before_the_window", number == 42);
    int gd = DETECT, gm;
    for (int i = 0; i < 20; i++) { initgraph(&gd, &gm, ""); putpixel(i, i, RED); }
    CHECK("native.many_windows", graphresult() == grOk && getpixel(19, 19) == RED && getpixel(18, 18) == BLACK);
    matrix_wait_input("other");
    cin >> number;
    CHECK("native.cin_with_a_window", number == 7);
    const char *formats[] = {"image.png", "image.jpg", "image.gif", "image.bmp"};
    for (const char *name : formats) {
        cleardevice(); readimagefile(name, 100, 100);
        unsigned left = getpixel(105, 105), right = getpixel(125, 105);
        bool ok = graphresult() == grOk && abs((int)(left & 255) - 255) < 6 && (left >> 8 & 0xFFFF) < 6 << 8 && (right & 0xFFFF) < 0x600 && (right >> 16 & 255) > 249;
        CHECK((string("native.read_") + (name + 6)).c_str(), ok && getpixel(132, 105) == BLACK);
    }
    setcolor(WHITE); setbkcolor(BLACK); cleardevice();
    int missing = installuserfont("No existe esta letra 123"); settextstyle(missing, HORIZ_DIR, 4); outtextxy(10, 10, "abc");
    CHECK("native.missing_font", count_color(10, 10, 80, 60, WHITE) > 30);
    settextstyle(DEFAULT_FONT, HORIZ_DIR, 1); cleardevice();
    outtextxy(10, 10, "\xE1"); int old_file = count_color(10, 10, 30, 30, WHITE); // Windows-1252
    cleardevice(); outtextxy(10, 10, "\xC3\xA1");
    CHECK("native.windows_1252_text", old_file > 5 && old_file == count_color(10, 10, 30, 30, WHITE));
    outtextxy(-5000, 9000, "out"); outtextxy(635, 475, "edge");
    writeimagefile("no such folder/x.bmp");
    CHECK("native.write_error", graphresult() == grIOerror);
    settextstyle(DEFAULT_FONT, HORIZ_DIR, 1); setenv("PENGUIN_PRINT_FILE", "print.pdf", 1);
    printimage("Dibujo de ñandú", 4, 1, 2, 0, 0, 399, 299);
    CHECK("native.printimage", graphresult() == grOk);
    CHECK("native.screen", getmaxwidth() > 300 && getmaxheight() > 200);
    initwindow(100, 100, "Segunda"); closegraph(); closegraph();
    CHECK("native.closed", getcurrentwindow() == NO_CURRENT_WINDOW);
    initwindow(200, 200); // left open on purpose: returning from main closes it
    return matrix_done() + 5;
}
