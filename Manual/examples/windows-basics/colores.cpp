#include <conio2.h>
#include <cstdlib>

int main()
{
    clrscr();
    textcolor(WHITE); textbackground(BLUE);
    gotoxy(4, 2); cputs("  Penguin cpp  -  conio2.h  ");
    textbackground(BLACK);
    const int colores[] = {LIGHTRED, YELLOW, LIGHTGREEN, LIGHTCYAN, LIGHTMAGENTA};
    const char *nombres[] = {"LIGHTRED", "YELLOW", "LIGHTGREEN", "LIGHTCYAN", "LIGHTMAGENTA"};
    for (int i = 0; i < 5; i++) {
        textcolor(colores[i]);
        gotoxy(6 + i * 2, 4 + i); cputs(nombres[i]);
    }
    textcolor(LIGHTGRAY);
    gotoxy(4, 10); system("pause");
    return 0;
}
