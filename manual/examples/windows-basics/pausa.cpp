#include <windows.h>
#include <iostream>
#include <cstdlib>
using namespace std;

int main()
{
    SetConsoleTitleA("Mi primer programa Windows");
    cout << "Hola desde un programa Windows en Penguin cpp" << endl;
    cout << "La suma de 2 + 3 es " << 2 + 3 << endl;
    system("pause");
    return 0;
}
