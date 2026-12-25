// Attached to while it runs: a loop that never ends, and a wait inside Windows
#include <windows.h>
#include <cstdlib>
#include <iostream>
#include <thread>
using namespace std;

volatile int salir = 0;

void bucle(int limite)
{
    int vueltas = 0;
    while (!salir) {
        vueltas = vueltas % limite + 1;
    }
}

int espera(int segundos)
{
    int total = segundos * 2;
    Sleep(segundos * 1000);
    total = total + 1;
    return total;
}

int main(int count, char **values)
{
    thread otro([] { while (!salir) Sleep(10); });
    otro.detach();
    if (count > 1) espera(atoi(values[1]));
    else bucle(1000);
    return 7;
}
