// SPDX-License-Identifier: MIT
// Exercise every declared graphics operation and its failure boundaries.
#include <graphics.h>
#include <conio.h>
#include <SDL3/SDL.h>
#include <climits>
#include <cstdio>
#include <cstring>

static int checks = 0, failures = 0;
static void check(bool ok, const char *name) {
    ++checks;
    std::printf("%s %s\n", ok ? "PASS" : "FAIL", name);
    std::fflush(stdout);
    if (!ok) ++failures;
}
static void key(SDL_WindowID id, SDL_Keycode value, SDL_Keymod mod = 0) {
    SDL_Event event{};
    event.type = SDL_EVENT_KEY_DOWN;
    event.key.windowID = id; event.key.key = value; event.key.mod = mod;
    check(SDL_PushEvent(&event), "queue keyboard event");
}
int main() {
    check(getmaxx() == -1 && graphresult() == grNoInitGraph, "getmaxx before init");
    check(getmaxy() == -1 && graphresult() == grNoInitGraph, "getmaxy before init");
    line(0,0,1,1); check(graphresult() == grNoInitGraph, "line before init");
    rectangle(0,0,1,1); check(graphresult() == grNoInitGraph, "rectangle before init");
    bar(0,0,1,1); check(graphresult() == grNoInitGraph, "bar before init");
    circle(0,0,1); check(graphresult() == grNoInitGraph, "circle before init");
    putpixel(0,0,1); check(graphresult() == grNoInitGraph, "putpixel before init");
    check(getpixel(0,0) == -1 && graphresult() == grNoInitGraph, "getpixel before init");
    cleardevice(); check(graphresult() == grNoInitGraph, "clear before init");
    outtextxy(0,0,"a"); check(graphresult() == grNoInitGraph, "text before init");
    closegraph(); closegraph();
    check(!std::strcmp(penguin_graphics_backend(), "none"), "idempotent close");
    check(initwindow(0,10) == -1 && graphresult() == grInvalidArgument, "zero width rejected");
    check(initwindow(10,-1) == -1 && graphresult() == grInvalidArgument, "negative height rejected");
    check(initwindow(8193,10) == -1 && graphresult() == grInvalidArgument, "oversized window rejected");
    check(initwindow(80,64,"BGI API audit") > 0, "initwindow success");
    if (graphresult() != grOk || getmaxx() < 0) return 2;
#ifdef __APPLE__
    check(!std::strcmp(penguin_graphics_backend(), "metal"), "Metal required on macOS");
#else
    check(std::strcmp(penguin_graphics_backend(), "none") != 0, "SDL renderer available");
#endif
    check(getmaxx() == 79 && getmaxy() == 63, "dimensions use inclusive maxima");
    check(getcolor() == WHITE && getbkcolor() == BLACK, "initial colors");
    for (int color = BLACK; color <= WHITE; ++color) {
        putpixel(color,0,color);
        check(getpixel(color,0) == color, "16-color palette round trip");
    }
    setcolor(RED); check(getcolor() == RED, "set/get color");
    setcolor(16); check(getcolor() == RED && graphresult() == grInvalidArgument, "invalid pen preserves state");
    setbkcolor(BLUE); check(getbkcolor() == BLUE, "set/get background");
    setbkcolor(-1); check(getbkcolor() == BLUE && graphresult() == grInvalidArgument, "invalid background preserves state");
    cleardevice(); check(getpixel(0,0) == BLUE && getpixel(79,63) == BLUE, "clear covers whole canvas");
    setbkcolor(BLACK); cleardevice();
    line(2,2,7,2); check(getpixel(2,2) == RED && getpixel(7,2) == RED, "line endpoints");
    rectangle(10,10,20,20);
    check(getpixel(10,10) == RED && getpixel(20,20) == RED, "rectangle inclusive corners");
    check(getpixel(21,20) == BLACK && getpixel(15,15) == BLACK, "rectangle outside and interior untouched");
    rectangle(3,3,2,2); check(graphresult() == grInvalidArgument, "inverted rectangle rejected");
    setfillstyle(SOLID_FILL,GREEN); bar(30,10,35,15);
    check(getpixel(30,10) == GREEN && getpixel(35,15) == GREEN && getpixel(36,15) == BLACK, "bar inclusive bounds");
    setfillstyle(99,BLUE); check(graphresult() == grInvalidArgument, "unsupported fill rejected");
    bar(40,10,41,11); check(getpixel(40,10) == GREEN, "invalid fill preserves previous style");
    setfillstyle(SOLID_FILL,99); check(graphresult() == grInvalidArgument, "invalid fill color rejected");
    setfillstyle(EMPTY_FILL,WHITE); bar(30,10,35,15);
    check(getpixel(30,10) == BLACK, "empty fill uses background");
    bar(3,3,2,2); check(graphresult() == grInvalidArgument, "inverted bar rejected");
    circle(50,35,5);
    check(getpixel(55,35) == RED && getpixel(45,35) == RED && getpixel(50,30) == RED && getpixel(50,40) == RED, "circle cardinal points");
    check(getpixel(50,35) == BLACK, "circle unfilled");
    circle(60,45,0); check(getpixel(60,45) == RED, "zero radius circle");
    circle(1,1,-1); check(graphresult() == grInvalidArgument, "negative radius rejected");
    circle(1,1,32768); check(graphresult() == grInvalidArgument, "oversized radius rejected");
    check(getpixel(-1,0) == -1 && graphresult() == grInvalidArgument, "negative read rejected");
    check(getpixel(80,0) == -1 && graphresult() == grInvalidArgument, "out of bounds read rejected");
    putpixel(0,1,16); check(graphresult() == grInvalidArgument, "invalid pixel color rejected");
    outtextxy(0,0,nullptr); check(graphresult() == grInvalidArgument, "null text rejected");
    outtextxy(0,48,"A");
    bool ink = false;
    for (int y=48; y<56; ++y) for (int x=0; x<8; ++x) ink |= getpixel(x,y) == RED;
    check(ink && graphresult() == grOk, "debug font emits visible pixels");
    check(!std::strcmp(grapherrormsg(grOk), "No error"), "success description");
    check(*grapherrormsg(grInvalidArgument) && *grapherrormsg(grNoInitGraph) && *grapherrormsg(999), "error descriptions");
    check(graphresult() == grOk, "graphresult clears error");
    Uint64 start = SDL_GetTicks(); delay(12);
    check(SDL_GetTicks()-start >= 10, "delay waits");

    int count=0; SDL_Window **windows = SDL_GetWindows(&count);
    SDL_WindowID own = count ? SDL_GetWindowID(windows[0]) : 0; SDL_free(windows);
    SDL_Window *other = SDL_CreateWindow("foreign window",16,16,SDL_WINDOW_HIDDEN);
    check(own != 0 && other != nullptr, "event isolation fixtures");
    if (!own || !other) return 2;
    key(SDL_GetWindowID(other), SDLK_X); key(own, SDLK_A);
    check(_kbhit() && _getch() == 'a', "foreign keyboard event ignored");
    // Remove any remaining key from the failed baseline before checking close.
    while (kbhit()) (void)getch();
    SDL_Event event{}; event.type=SDL_EVENT_WINDOW_CLOSE_REQUESTED;
    event.window.windowID=SDL_GetWindowID(other); SDL_PushEvent(&event);
    start=SDL_GetTicks(); delay(45);
    check(SDL_GetTicks()-start >= 35, "foreign close does not close graphics");
    SDL_DestroyWindow(other);
    key(own, SDLK_B, SDL_KMOD_SHIFT); check(getche() == 'B', "shifted letter");
    key(own, SDLK_RETURN); check(getch() == 13, "enter key");
    key(own, SDLK_ESCAPE); check(getch() == 27, "escape key");
    key(own, SDLK_BACKSPACE); check(getch() == 8, "backspace key");
    event.window.windowID=own; SDL_PushEvent(&event);
    check(getch() == EOF, "closing own window ends keyboard wait");
    closegraph();
    int driver=DETECT, mode=0; initgraph(&driver,&mode,"");
    check(graphresult() == grOk && driver == VGA && mode == VGAHI, "initgraph driver result");
    check(getmaxx() == 639 && getmaxy() == 479, "initgraph fixed VGA canvas");
    rectangle(INT_MIN,0,INT_MAX,1);
    check(graphresult() == grInvalidArgument, "overflowing rectangle rejected");
    bar(INT_MIN,0,INT_MAX,1);
    check(graphresult() == grInvalidArgument, "overflowing bar rejected");
    circle(INT_MAX,0,2);
    check(graphresult() == grInvalidArgument, "overflowing circle coordinates rejected");
    closegraph();
    check(getmaxx() == -1 && graphresult() == grNoInitGraph, "closed state reset");
    std::printf("RESULT checks=%d failures=%d\n",checks,failures);
    return failures ? 1 : 0;
}
