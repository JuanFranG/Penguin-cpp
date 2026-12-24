/* graphics.h from C, with names that <math.h> or a careless header would take. */
#include <graphics.h>
#include <winsock2.h>
#include "check.h"
int y1, small, x;

int main(void)
{
    int gd = DETECT, gm;
    initgraph(&gd, &gm, "");
    CHECK("graphics_c.initgraph", graphresult() == grOk);
    setcolor(RED); circle(100, 100, 50);
    CHECK("graphics_c.circle", getpixel(150, 100) == RED);
    closegraph();
    return matrix_done();
}
