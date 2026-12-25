=== es
Tu primer programa | Escribe, guarda, compila y ejecuta un programa de verdad.
## Escribe el código
1. Elige **File → New → Source File** o pulsa {{⌘N}} ({{Ctrl+N}} en Linux). Se abre una pestaña vacía.
2. Escribe este programa. También puedes [descargarlo](../../examples/first-steps/hello.cpp).

```
#include <iostream>
using namespace std;

int main() {
    int firstNumber = 7;
    int secondNumber = 5;
    int totalSum = firstNumber + secondNumber;

    cout << "Hello from Penguin cpp!" << endl;
    cout << firstNumber << " + " << secondNumber << " = " << totalSum << endl;
    return 0;
}
```

3. Guárdalo con {{⌘S}} como `hello.cpp`. La terminación `.cpp` le dice a Penguin que es C++.

@shot guide/new-source | Un archivo nuevo, todavía sin nombre.

## Compila
Pulsa {{F9}}. Compilar convierte tu texto en un programa. En un Mac quizá tengas que mantener pulsada la tecla {{fn}}.

Si Penguin pregunta para qué equipo es el programa, elige la opción recomendada, la de tu sistema. El [capítulo siguiente](target.html) explica las demás.

@shot guide/compiled | «Errors: 0» en la pestaña Compile Log: el programa se creó.

## Ejecuta
Pulsa {{F10}}. Se abre Terminal con el resultado. Al terminar, pulsa {{Enter}} y la ventana se cierra sola.

@shot guide/terminal-hello | El resultado en Terminal, con el tiempo y el código de salida.

Lo normal es pulsar {{F11}}, que hace las dos cosas: compila y, si no hay errores, ejecuta.

> Si el programa se queda esperando o en un bucle, vuelve a Penguin y pulsa {{F6}}. El programa termina y su ventana se cierra.

@check En Terminal aparece `7 + 5 = 12` y «return value 0». El 0 significa que el programa terminó bien.
@check Cambia el 7 por un 10 y pulsa {{F11}}. Ahora debe decir `10 + 5 = 15`.
=== en
Your first program | Write, save, compile and run a real program.
## Write the code
1. Choose **File → New → Source File** or press {{⌘N}} ({{Ctrl+N}} on Linux). An empty tab opens.
2. Type this program. You can also [download it](../../examples/first-steps/hello.cpp).

```
#include <iostream>
using namespace std;

int main() {
    int firstNumber = 7;
    int secondNumber = 5;
    int totalSum = firstNumber + secondNumber;

    cout << "Hello from Penguin cpp!" << endl;
    cout << firstNumber << " + " << secondNumber << " = " << totalSum << endl;
    return 0;
}
```

3. Save it with {{⌘S}} as `hello.cpp`. The `.cpp` ending tells Penguin that it is C++.

@shot guide/new-source | A new file, still without a name.

## Compile
Press {{F9}}. Compiling turns your text into a program. On a Mac you may need to hold the {{fn}} key.

If Penguin asks which computer the program is for, choose the recommended option, the one of your system. The [next chapter](target.html) explains the others.

@shot guide/compiled | “Errors: 0” in the Compile Log tab: the program was created.

## Run
Press {{F10}}. Terminal opens with the result. When it ends, press {{Enter}} and the window closes by itself.

@shot guide/terminal-hello | The result in Terminal, with the time and the exit code.

You will usually press {{F11}}, which does both: it compiles and, without errors, runs.

> If the program keeps waiting or loops forever, go back to Penguin and press {{F6}}. The program ends and its window closes.

@check Terminal shows `7 + 5 = 12` and “return value 0”. The 0 means that the program ended well.
@check Change the 7 to a 10 and press {{F11}}. Now it must say `10 + 5 = 15`.
