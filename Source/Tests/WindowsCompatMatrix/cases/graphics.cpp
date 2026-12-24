// The 40 implemented graphics.h calls, one or more checks each. Pixels are read back
// from the canvas; "window_shows_canvas" reads the real window instead.
#include <graphics.h>
#include <windows.h> // must still work after graphics.h
#include <cstdlib>
#include <cstring>
#include "check.h"

void other_file_draws(); // graphics_other.cpp: a second source file shares the window

static int count_color(int left, int top, int right, int bottom, unsigned color)
{
    int total = 0;
    for (int y = top; y <= bottom; y++) for (int x = left; x <= right; x++) total += getpixel(x, y) == color;
    return total;
}

int main()
{
    int gd = DETECT, gm;
    line(0, 0, 5, 5);
    CHECK("graphics.error_before_init", graphresult() == grNoInitGraph && graphresult() == grOk);
    CHECK("graphics.grapherrormsg", std::strcmp(grapherrormsg(grOk), "No error") == 0);
    detectgraph(&gd, &gm);
    CHECK("graphics.detectgraph", gd == VGA && gm == VGAHI);
    gd = VGA; gm = VGAMED; initgraph(&gd, &gm, "");
    CHECK("graphics.initgraph_mode", getmaxy() == 349);
    gd = DETECT; initgraph(&gd, &gm, "C:\\TC\\BGI");
    CHECK("graphics.initgraph", graphresult() == grOk && gd == VGA && getmaxx() == 639 && getmaxy() == 479);
    CHECK("graphics.getmaxcolor", getmaxcolor() == 15);

    setcolor(RED); circle(100, 100, 50);
    CHECK("graphics.circle", getpixel(150, 100) == RED && getpixel(100, 50) == RED && getpixel(100, 100) == BLACK);
    setfillstyle(SOLID_FILL, GREEN); floodfill(100, 100, RED);
    CHECK("graphics.floodfill", getpixel(100, 100) == GREEN && getpixel(149, 100) == GREEN && getpixel(151, 100) == BLACK);
    setfillstyle(XHATCH_FILL, YELLOW); bar(10, 200, 25, 215);
    CHECK("graphics.setfillstyle_pattern", count_color(10, 200, 25, 215, YELLOW) == 64);
    setfillstyle(SOLID_FILL, BLUE); bar(30, 200, 40, 210);
    CHECK("graphics.bar", count_color(29, 199, 41, 211, BLUE) == 121);
    setcolor(WHITE); rectangle(50, 200, 60, 210);
    CHECK("graphics.rectangle", count_color(50, 200, 60, 210, WHITE) == 40);
    line(70, 200, 90, 210);
    CHECK("graphics.line", getpixel(70, 200) == WHITE && getpixel(90, 210) == WHITE && getpixel(80, 205) == WHITE);
    setlinestyle(DOTTED_LINE, 0, NORM_WIDTH); line(0, 220, 15, 220);
    CHECK("graphics.setlinestyle_dotted", count_color(0, 220, 15, 220, WHITE) == 8);
    setlinestyle(SOLID_LINE, 0, THICK_WIDTH); line(0, 230, 9, 230);
    CHECK("graphics.setlinestyle_thick", count_color(0, 228, 9, 232, WHITE) == 30);
    setlinestyle(SOLID_LINE, 0, NORM_WIDTH);
    arc(200, 100, 0, 90, 30);
    CHECK("graphics.arc", getpixel(230, 100) == WHITE && getpixel(200, 70) == WHITE && getpixel(170, 100) == BLACK && getpixel(200, 130) == BLACK);
    ellipse(300, 100, 180, 360, 40, 20);
    CHECK("graphics.ellipse", getpixel(260, 100) == WHITE && getpixel(300, 120) == WHITE && getpixel(300, 80) == BLACK);
    setfillstyle(SOLID_FILL, CYAN); fillellipse(400, 100, 40, 20);
    CHECK("graphics.fillellipse", getpixel(400, 100) == CYAN && getpixel(440, 100) == WHITE && getpixel(441, 100) == BLACK);
    const int triangle[] = {500, 50, 550, 100, 450, 100, 500, 50};
    drawpoly(4, triangle);
    CHECK("graphics.drawpoly", getpixel(500, 100) == WHITE && getpixel(525, 75) == WHITE);
    moveto(100, 250); lineto(120, 250); lineto(120, 260);
    CHECK("graphics.moveto_lineto", getpixel(110, 250) == WHITE && getpixel(120, 260) == WHITE);
    putpixel(5, 5, LIGHTCYAN);
    CHECK("graphics.putpixel_getpixel", getpixel(5, 5) == LIGHTCYAN && getpixel(-1, 9999) == 0);

    void *image = std::malloc(imagesize(30, 200, 40, 210));
    getimage(30, 200, 40, 210, image);
    putimage(300, 200, image, COPY_PUT);
    CHECK("graphics.putimage_copy", count_color(300, 200, 310, 210, BLUE) == 121);
    putimage(300, 200, image, XOR_PUT);
    CHECK("graphics.putimage_xor", count_color(300, 200, 310, 210, BLACK) == 121);
    std::free(image);

    setcolor(YELLOW); settextstyle(DEFAULT_FONT, HORIZ_DIR, 2); outtextxy(10, 300, "Hola n\xC3\xB1");
    int plain = count_color(10, 300, 200, 340, YELLOW);
    CHECK("graphics.outtextxy", plain > 60);
    settextstyle(TRIPLEX_FONT, VERT_DIR, 4); outtextxy(300, 300, "Vertical");
    CHECK("graphics.settextstyle_vertical", count_color(300, 380, 340, 440, YELLOW) > 20 && count_color(345, 300, 460, 340, YELLOW) == 0);
    settextstyle(DEFAULT_FONT, HORIZ_DIR, 1); settextjustify(RIGHT_TEXT, TOP_TEXT); outtextxy(600, 300, "HHHH");
    CHECK("graphics.settextjustify", count_color(560, 300, 599, 320, YELLOW) > 10 && count_color(601, 300, 639, 320, YELLOW) == 0);
    settextjustify(LEFT_TEXT, TOP_TEXT); moveto(400, 350); outtext("HH"); outtext("HH");
    CHECK("graphics.outtext_advances", count_color(400, 350, 415, 370, YELLOW) > 5 && count_color(416, 350, 440, 370, YELLOW) > 5);

    setviewport(500, 200, 519, 219, 1); setfillstyle(SOLID_FILL, RED); bar(-10, -10, 50, 50);
    setviewport(0, 0, 639, 479, 1);
    CHECK("graphics.setviewport_clips", count_color(480, 180, 560, 260, RED) == 400);
    setviewport(500, 200, 509, 219, 1); clearviewport(); setviewport(0, 0, 639, 479, 1);
    CHECK("graphics.clearviewport", count_color(480, 180, 560, 260, RED) == 200);
    other_file_draws();
    CHECK("graphics.second_source_file", getpixel(620, 460) == LIGHTMAGENTA);

    // What the user sees, and that both threads work together.
    HWND window = FindWindowA("PenguinBGI", nullptr);
    setfillstyle(SOLID_FILL, LIGHTGREEN); bar(0, 400, 100, 479); delay(400);
    HDC screen = GetDC(window);
    COLORREF shown = GetPixel(screen, 50, 440);
    ReleaseDC(window, screen);
    CHECK("graphics.window_shows_canvas", shown == RGB(85, 255, 85));
    CHECK("graphics.kbhit_empty", !kbhit());
    PostMessageA(window, WM_CHAR, 'k', 1); PostMessageA(window, WM_KEYDOWN, VK_UP, 1); delay(200);
    CHECK("graphics.kbhit", kbhit());
    int first = getch(), second = getch(), third = getch();
    CHECK("graphics.getch", first == 'k' && second == 0 && third == 72);
    /* Not GetTickCount: Wine moves it in 16 ms steps, later on a busy machine */
    LARGE_INTEGER before, after, frequency;
    QueryPerformanceFrequency(&frequency); QueryPerformanceCounter(&before); delay(100); QueryPerformanceCounter(&after);
    CHECK("graphics.delay", (after.QuadPart - before.QuadPart) * 1000 / frequency.QuadPart >= 99);
    restorecrtmode();
    CHECK("graphics.restorecrtmode", !IsWindowVisible(window) && getpixel(5, 5) == LIGHTCYAN);
    setbkcolor(BLUE); cleardevice();
    CHECK("graphics.setbkcolor_cleardevice", count_color(0, 0, 639, 479, BLUE) == 640 * 480);
    closegraph(); closegraph();
    CHECK("graphics.closegraph", !IsWindow(window) && getmaxx() == 0 && graphresult() == grNoInitGraph);
    CHECK("graphics.initwindow_rejects", initwindow(0, 10) == -1 && graphresult() == grError);
    CHECK("graphics.initwindow", initwindow(320, 200, "Title", 20, 20) == 0 && getmaxx() == 319 && getmaxy() == 199);
    window = FindWindowA("PenguinBGI", "Title");
    CHECK("graphics.window_title", window != nullptr);
    matrix_done();
    // Closing the window ends the program with code 0, even while it waits for a key.
    PostMessageA(window, WM_CLOSE, 0, 0);
    getch();
    return 1;
}
