// Menu con flechas, colores y pausa. Sirve para macOS, Linux y Windows.
#include <conio2.h>
#include <cstdlib>
#include <iostream>
using namespace std;

const int TECLA_ESPECIAL = 224, FLECHA_ARRIBA = 72, FLECHA_ABAJO = 80, ENTER = 13;
const int totalOpciones = 3;
const char *opciones[totalOpciones] = {"Saludar", "Sumar", "Salir"};

int elegirOpcion(int opcionActual)
{
    while (true) {
        for (int i = 0; i < totalOpciones; i++) {
            textbackground(i == opcionActual ? BLUE : BLACK);
            textcolor(i == opcionActual ? YELLOW : LIGHTGRAY);
            gotoxy(5, 5 + i);
            cprintf(" %-12s", opciones[i]);
        }
        int tecla = getch();
        if (tecla == ENTER) return opcionActual;
        if (tecla != TECLA_ESPECIAL) continue;
        tecla = getch(); // las flechas llegan en dos partes
        if (tecla == FLECHA_ARRIBA) opcionActual = (opcionActual + totalOpciones - 1) % totalOpciones;
        if (tecla == FLECHA_ABAJO) opcionActual = (opcionActual + 1) % totalOpciones;
    }
}

int main()
{
    int opcionActual = 0;
    do {
        normvideo();
        clrscr();
        gotoxy(3, 2); textcolor(LIGHTCYAN); cputs("Elige con las flechas y pulsa Enter");
        opcionActual = elegirOpcion(opcionActual);
        normvideo();
        gotoxy(3, 10);
        if (opcionActual == 0) {
            string nombre;
            cout << "Como te llamas? ";
            getline(cin, nombre);
            cout << "  Hola, " << nombre << endl;
        } else if (opcionActual == 1) {
            int primerNumero, segundoNumero;
            cout << "Escribe dos numeros: ";
            cin >> primerNumero >> segundoNumero;
            cin.ignore(1000, '\n');
            cout << "  La suma es " << primerNumero + segundoNumero << endl;
        }
        if (opcionActual != 2) system("pause");
    } while (opcionActual != 2);
    system("cls");
    return 0;
}
