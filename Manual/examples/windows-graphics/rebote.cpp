// graphics.h: una pelota que rebota con doble bufer y un pincel con el raton.
// Compila en modo Automatic: Penguin elige Windows por la cabecera.
#include <graphics.h>

int main()
{
    const int ancho = 640, alto = 480, radio = 25;
    initwindow(ancho, alto, "Rebote", 80, 80, true); // true: doble bufer, sin parpadeo

    int pelotaX = 100, pelotaY = 100, pasoX = 5, pasoY = 4, rebotes = 0;
    int pincelX = ancho / 2, pincelY = alto / 2;
    char texto[64];

    while (!kbhit()) {
        pelotaX += pasoX;
        pelotaY += pasoY;
        if (pelotaX < radio || pelotaX > ancho - radio) { pasoX = -pasoX; rebotes++; }
        if (pelotaY < radio + 40 || pelotaY > alto - radio) { pasoY = -pasoY; rebotes++; }
        if (ismouseclick(WM_LBUTTONDOWN)) getmouseclick(WM_LBUTTONDOWN, pincelX, pincelY);

        setbkcolor(BLACK);
        cleardevice();
        setfillstyle(SOLID_FILL, COLOR(30, 60, 110));
        bar(0, 0, ancho, 39);
        setcolor(WHITE);
        settextstyle(DEFAULT_FONT, HORIZ_DIR, 1);
        sprintf(texto, "Rebotes: %d   Clic: mueve la estrella   Tecla: salir", rebotes);
        outtextxy(12, 12, texto);

        int estrella[] = {pincelX, pincelY - 40, pincelX + 24, pincelY + 32, pincelX - 38, pincelY - 12,
                          pincelX + 38, pincelY - 12, pincelX - 24, pincelY + 32};
        setcolor(YELLOW);
        setfillstyle(SOLID_FILL, BROWN);
        fillpoly(5, estrella);

        setcolor(LIGHTRED);
        setfillstyle(SOLID_FILL, RED);
        fillellipse(pelotaX, pelotaY, radio, radio);

        swapbuffers();
        delay(15);
    }
    getch();
    closegraph();
    return 0;
}
