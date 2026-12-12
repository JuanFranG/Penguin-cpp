// Classic WinBGIm exercise. Penguin cpp 0.6.0 ships no graphics.h for the Windows
// target, so this case documents the current state until W3 decides the route.
#include <graphics.h>
#include "check.h"

int main()
{
    int gd = DETECT, gm;
    initgraph(&gd, &gm, (char *)"");
    CHECK("graphics.initgraph", graphresult() == grOk);
    setcolor(RED);
    circle(100, 100, 50);
    CHECK("graphics.getpixel_circle", getpixel(150, 100) == RED);
    closegraph();
    return matrix_done();
}
