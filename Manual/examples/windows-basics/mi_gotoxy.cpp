#include <windows.h>
#include <conio.h>
#include <iostream>
using namespace std;

enum Semaforo { RED, YELLOW, GREEN };

// Como en muchos ejercicios de clase: un gotoxy propio con windows.h
void gotoxy(int x, int y)
{
    COORD c = {(SHORT)x, (SHORT)y};
    SetConsoleCursorPosition(GetStdHandle(STD_OUTPUT_HANDLE), c);
}

int main()
{
    system("cls");
    const char *luz[] = {"ROJO", "AMARILLO", "VERDE"};
    for (int s = RED; s <= GREEN; s++) {
        gotoxy(5, 2 + s * 2);
        cout << "Semaforo en " << luz[s];
    }
    gotoxy(5, 9);
    cout << "Pulsa una tecla para salir...";
    _getch();
    return 0;
}
