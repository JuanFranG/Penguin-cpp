// The other graphics.h calls: pages, shapes, mouse, settings, palette, files and windows.
#include <winbgim.h> // the other usual name of graphics.h
#include <windows.h>
#include <cstdlib>
#include <cstring>
#include "check.h"

static int count_color(int left, int top, int right, int bottom, unsigned color)
{
    int total = 0;
    for (int y = top; y <= bottom; y++) for (int x = left; x <= right; x++) total += getpixel(x, y) == color;
    return total;
}
static COLORREF shown_at(HWND window, int x, int y)
{
    refreshallbgi(); delay(150);
    HDC screen = GetDC(window);
    COLORREF color = GetPixel(screen, x, y);
    ReleaseDC(window, screen);
    return color;
}
static volatile int handled_x = 0, handled_y = 0;
static void on_click(int x, int y) { handled_x = x; handled_y = y; }

int main()
{
    CHECK("graphics_more.no_window", getcurrentwindow() == NO_CURRENT_WINDOW && getcolor() == 0 && graphresult() == grNoInitGraph);
    int gd = DETECT, gm;
    initgraph(&gd, &gm, "");
    HWND window = FindWindowA("PenguinBGI", nullptr);

    // Shapes
    setcolor(WHITE); setfillstyle(SOLID_FILL, RED);
    pieslice(100, 100, 0, 90, 50);
    CHECK("graphics_more.pieslice", getpixel(115, 85) == RED && getpixel(150, 100) == WHITE && getpixel(100, 50) == WHITE && getpixel(85, 85) == BLACK && getpixel(115, 115) == BLACK);
    arccoordstype arc_at; getarccoords(&arc_at);
    CHECK("graphics_more.getarccoords", arc_at.x == 100 && arc_at.xstart == 150 && arc_at.ystart == 100 && arc_at.xend == 100 && arc_at.yend == 50);
    sector(300, 100, 180, 360, 60, 30);
    CHECK("graphics_more.sector", getpixel(300, 115) == RED && getpixel(300, 85) == BLACK && getpixel(240, 100) == WHITE);
    int square[] = {400, 50, 450, 50, 450, 100, 400, 100};
    fillpoly(4, square);
    CHECK("graphics_more.fillpoly", count_color(400, 50, 450, 100, RED) == 49 * 49 && count_color(400, 50, 450, 100, WHITE) == 200);
    int star[] = {550, 50, 580, 130, 505, 80, 595, 80, 520, 130};
    fillpoly(5, star);
    CHECK("graphics_more.fillpoly_even_odd", getpixel(550, 95) == BLACK && getpixel(550, 65) == RED);
    bar3d(20, 200, 60, 260, 20, 1);
    CHECK("graphics_more.bar3d", getpixel(40, 230) == RED && getpixel(80, 245) == WHITE && getpixel(60, 185) == WHITE && getpixel(20, 230) == WHITE);
    moveto(100, 200); linerel(20, 10); moverel(5, -5);
    CHECK("graphics_more.linerel_moverel", getpixel(120, 210) == WHITE && getx() == 125 && gety() == 205);

    // Settings
    setcolor(GREEN); setbkcolor(BLACK);
    CHECK("graphics_more.getcolor_getbkcolor", getcolor() == GREEN && getbkcolor() == BLACK);
    linesettingstype line_now; setlinestyle(DASHED_LINE, 0, THICK_WIDTH); getlinesettings(&line_now); setlinestyle(SOLID_LINE, 0, NORM_WIDTH);
    CHECK("graphics_more.getlinesettings", line_now.linestyle == DASHED_LINE && line_now.thickness == THICK_WIDTH);
    fillsettingstype fill_now; getfillsettings(&fill_now);
    CHECK("graphics_more.getfillsettings", fill_now.pattern == SOLID_FILL && fill_now.color == RED);
    viewporttype view_now; setviewport(10, 20, 110, 120, 1); getviewsettings(&view_now); setviewport(0, 0, 639, 479, 1);
    CHECK("graphics_more.getviewsettings", view_now.left == 10 && view_now.bottom == 120 && view_now.clip == 1);
    int xasp, yasp; getaspectratio(&xasp, &yasp); setaspectratio(1, 2); circle(200, 300, 40); setaspectratio(xasp, yasp);
    CHECK("graphics_more.aspectratio", xasp == 10000 && yasp == 10000 && getpixel(200, 280) == GREEN && getpixel(240, 300) == GREEN && getpixel(200, 260) == BLACK);
    char half[8] = {(char)0xF0, (char)0xF0, (char)0xF0, (char)0xF0, (char)0xF0, (char)0xF0, (char)0xF0, (char)0xF0}, read_back[8];
    setfillpattern(half, YELLOW); getfillpattern(read_back); bar(320, 200, 335, 215);
    CHECK("graphics_more.fillpattern", !std::memcmp(half, read_back, 8) && count_color(320, 200, 335, 215, YELLOW) == 128 && getpixel(320, 200) == YELLOW);
    setwritemode(XOR_PUT); setcolor(WHITE); rectangle(350, 200, 380, 230);
    int drawn = count_color(350, 200, 380, 230, WHITE);
    rectangle(350, 200, 380, 230); setwritemode(COPY_PUT);
    CHECK("graphics_more.setwritemode", drawn == 120 && count_color(350, 200, 380, 230, BLACK) == 31 * 31);

    // Text
    settextstyle(DEFAULT_FONT, HORIZ_DIR, 2);
    CHECK("graphics_more.textwidth_textheight", textwidth("abcd") == 64 && textheight("abcd") >= 30 && textheight("abcd") <= 34 && textwidth("") == 0);
    textsettingstype text_now; gettextsettings(&text_now);
    CHECK("graphics_more.gettextsettings", text_now.font == DEFAULT_FONT && text_now.charsize == 2 && text_now.vert == TOP_TEXT);
    settextstyle(SANS_SERIF_FONT, HORIZ_DIR, 4); int normal = textwidth("Penguin"), tall = textheight("P");
    setusercharsize(2, 1, 1, 1); int wide = textwidth("Penguin");
    CHECK("graphics_more.setusercharsize", wide > normal * 17 / 10 && wide < normal * 23 / 10 && textheight("P") == tall);
    int mine = installuserfont("Liberation Mono"); settextstyle(mine, HORIZ_DIR, 4);
    CHECK("graphics_more.installuserfont", mine > BOLD_FONT && textwidth("iiii") == textwidth("WWWW"));
    settextstyle(DEFAULT_FONT, HORIZ_DIR, 1); setcolor(YELLOW);
    bgiout << "n=" << 12 << std::endl << "x"; outstreamxy(400, 300);
    CHECK("graphics_more.outstreamxy", count_color(400, 300, 440, 315, YELLOW) > 15 && count_color(400, 316, 408, 331, YELLOW) > 5 && bgiout.str().empty());
    moveto(500, 300); bgiout << "ab"; outstream();
    CHECK("graphics_more.outstream", getx() == 516 && count_color(500, 300, 516, 316, YELLOW) > 10);

    // Colors and palette
    int orange = COLOR(255, 128, 0);
    CHECK("graphics_more.COLOR", IS_RGB_COLOR(orange) && !IS_BGI_COLOR(orange) && RED_VALUE(orange) == 255 && GREEN_VALUE(orange) == 128 && BLUE_VALUE(RED) == 0);
    CHECK("graphics_more.converttorgb", converttorgb(orange) == (int)RGB(255, 128, 0) && converttorgb(BLUE) == (int)RGB(0, 0, 170) && getdisplaycolor(orange) == orange);
    setfillstyle(SOLID_FILL, orange); bar(0, 400, 50, 450);
    CHECK("graphics_more.rgb_drawing", getpixel(25, 425) == (unsigned)orange && shown_at(window, 25, 425) == RGB(255, 128, 0));
    setfillstyle(SOLID_FILL, MAGENTA); bar(60, 400, 110, 450);
    setrgbpalette(MAGENTA, 10, 20, 30);
    CHECK("graphics_more.setrgbpalette", getpixel(85, 425) == MAGENTA && shown_at(window, 85, 425) == RGB(10, 20, 30));
    palettetype palette; setpalette(MAGENTA, LIGHTGREEN); getpalette(&palette);
    CHECK("graphics_more.setpalette_getpalette", palette.size == 16 && palette.colors[MAGENTA] == LIGHTGREEN && shown_at(window, 85, 425) == RGB(85, 255, 85));
    setallpalette(getdefaultpalette());
    CHECK("graphics_more.setallpalette", getpalettesize() == 16 && shown_at(window, 85, 425) == RGB(170, 0, 170));

    // Pages
    setvisualpage(0); setactivepage(1); cleardevice(); setfillstyle(SOLID_FILL, LIGHTBLUE); bar(0, 0, 639, 479);
    CHECK("graphics_more.setactivepage", getactivepage() == 1 && getvisualpage() == 0 && shown_at(window, 25, 425) == RGB(255, 128, 0));
    swapbuffers();
    CHECK("graphics_more.swapbuffers", getactivepage() == 0 && getvisualpage() == 1 && shown_at(window, 25, 425) == RGB(85, 85, 255) && getpixel(25, 425) == (unsigned)orange);
    swapbuffers(); setactivepage(0);
    setrefreshingbgi(false); setfillstyle(SOLID_FILL, WHITE); delay(100); bar(200, 400, 250, 450); delay(150);
    HDC screen = GetDC(window); COLORREF before = GetPixel(screen, 225, 425);
    refreshbgi(200, 400, 250, 450); delay(100); COLORREF after = GetPixel(screen, 225, 425); ReleaseDC(window, screen);
    CHECK("graphics_more.refreshbgi", !getrefreshingbgi() && before == RGB(0, 0, 0) && after == RGB(255, 255, 255));
    setrefreshingbgi(true);

    // Mouse, with the messages Windows sends
    int x = 0, y = 0;
    getmouseclick(WM_LBUTTONDOWN, x, y);
    CHECK("graphics_more.no_click", !ismouseclick(WM_LBUTTONDOWN) && x == NO_CLICK && y == NO_CLICK);
    registermousehandler(WM_RBUTTONDOWN, on_click);
    PostMessageA(window, WM_LBUTTONDOWN, 0, MAKELPARAM(10, 11)); PostMessageA(window, WM_LBUTTONDOWN, 0, MAKELPARAM(12, 13));
    PostMessageA(window, WM_RBUTTONDOWN, 0, MAKELPARAM(30, 40)); delay(200);
    CHECK("graphics_more.ismouseclick", ismouseclick(WM_LBUTTONDOWN) && !ismouseclick(WM_MBUTTONDOWN));
    getmouseclick(WM_LBUTTONDOWN, x, y);
    CHECK("graphics_more.getmouseclick", x == 12 && y == 13 && !ismouseclick(WM_LBUTTONDOWN));
    CHECK("graphics_more.registermousehandler", handled_x == 30 && handled_y == 40);
    setmousequeuestatus(WM_LBUTTONDOWN);
    for (int i = 1; i <= 3; i++) PostMessageA(window, WM_LBUTTONDOWN, 0, MAKELPARAM(i, i));
    delay(200); getmouseclick(WM_LBUTTONDOWN, x, y);
    CHECK("graphics_more.setmousequeuestatus", x == 1 && ismouseclick(WM_LBUTTONDOWN));
    clearmouseclick(WM_LBUTTONDOWN);
    CHECK("graphics_more.clearmouseclick", !ismouseclick(WM_LBUTTONDOWN));

    // Files
    setfillstyle(SOLID_FILL, orange); bar(300, 400, 339, 429); setfillstyle(SOLID_FILL, BLUE); bar(320, 400, 339, 429);
    writeimagefile("bgi_test.bmp", 300, 400, 339, 429);
    CHECK("graphics_more.writeimagefile", graphresult() == grOk);
    readimagefile("bgi_test.bmp", 0, 0);
    CHECK("graphics_more.readimagefile", graphresult() == grOk && getpixel(5, 5) == (unsigned)orange && getpixel(35, 25) == (unsigned)COLOR(0, 0, 170));
    readimagefile("bgi_test.bmp", 200, 0, 279, 59);
    CHECK("graphics_more.readimagefile_stretch", getpixel(235, 55) == (unsigned)orange && getpixel(275, 55) == (unsigned)COLOR(0, 0, 170));
    std::remove("bgi_test.bmp");
    readimagefile("missing.bmp", 0, 0);
    CHECK("graphics_more.readimagefile_missing", graphresult() == grFileNotFound);

    // Modes and drivers
    int low, high; getmoderange(VGA, &low, &high);
    CHECK("graphics_more.modes", low == 0 && high == 2 && getmaxmode() == VGAHI && getgraphmode() == VGAHI && !std::strcmp(getdrivername(), "EGAVGA") && std::strstr(getmodename(VGAMED), "350"));
    CHECK("graphics_more.dos_only_calls_fail", registerbgidriver(EGAVGA_driver) < 0 && registerbgifont(triplex_font) < 0 && installuserdriver("X", nullptr) < 0 && graphresult() == grInvalidDriver && std::strstr(grapherrormsg(grInvalidDriver), "DOS"));
    unsigned old_size = setgraphbufsize(8192);
    CHECK("graphics_more.setgraphbufsize", old_size == 4096 && setgraphbufsize(old_size) == 8192);
    setcolor(RED); graphdefaults();
    CHECK("graphics_more.graphdefaults", getcolor() == WHITE && getpixel(235, 55) == (unsigned)orange);
    restorecrtmode(); setgraphmode(getgraphmode());
    CHECK("graphics_more.setgraphmode", IsWindowVisible(window) && getpixel(235, 55) == BLACK);
    setgraphmode(VGAMED);
    CHECK("graphics_more.setgraphmode_size", getmaxy() == 349 && getgraphmode() == VGAMED);

    // Several windows
    int second = initwindow(200, 100, "Second", 30, 30, true, false);
    HWND other = FindWindowA("PenguinBGI", "Second");
    CHECK("graphics_more.second_window", second == 1 && getcurrentwindow() == 1 && getmaxx() == 199 && getactivepage() == 1);
    putpixel(5, 5, RED); setcurrentwindow(0);
    CHECK("graphics_more.setcurrentwindow", getmaxx() == 639 && getpixel(5, 5) == BLACK);
    setcurrentwindow(second);
    CHECK("graphics_more.window_size", getwindowwidth() >= 200 && getwindowheight() > 100 && getmaxwidth() > 300 && getmaxheight() > 200);
    clearresizeevent(); SetWindowPos(other, nullptr, 0, 0, 400, 300, SWP_NOMOVE | SWP_NOZORDER); delay(300);
    bool resized = isresizeevent(); clearresizeevent();
    CHECK("graphics_more.isresizeevent", resized && !isresizeevent() && getmaxx() == 199);
    closegraph(second);
    CHECK("graphics_more.close_one_window", !IsWindow(other) && getcurrentwindow() == NO_CURRENT_WINDOW);
    setcurrentwindow(0);
    CHECK("graphics_more.first_window_survives", getmaxx() == 639);
    // showerrorbox waits for the user: close it from outside
    HANDLE closer = CreateThread(nullptr, 0, [](LPVOID) -> DWORD {
        for (int i = 0; i < 100; i++) { HWND box = FindWindowA(nullptr, "BGI Error"); if (box) { PostMessageA(box, WM_COMMAND, IDOK, 0); return 1; } Sleep(50); }
        return 0; }, nullptr, 0, nullptr);
    showerrorbox("test");
    DWORD closed = 0; WaitForSingleObject(closer, INFINITE); GetExitCodeThread(closer, &closed);
    CHECK("graphics_more.showerrorbox", closed == 1);
    closegraph();
    CHECK("graphics_more.closegraph_all", getcurrentwindow() == NO_CURRENT_WINDOW && !FindWindowA("PenguinBGI", nullptr));
    return matrix_done();
}
