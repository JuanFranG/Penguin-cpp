=== es
Elige para qué equipo es | El mismo código puede ser un programa de macOS, de Windows o de Linux.
La primera vez que abres o compilas un programa, Penguin pregunta para qué equipo es. Solo pregunta una vez por programa.

@shot windows/program-target | Penguin marca la opción que mejor va con tu código.

## Qué elegir
- **Tu sistema** (*macOS* o *Linux*): el programa corre directo en tu equipo. Es lo normal para aprender.
- ***Windows***: crea un `.exe`. Elígelo si tu profesor pide un `.exe` o si el código usa `windows.h`.
- **El otro sistema**: Penguin lo prueba aquí y después envías el código para compilarlo allí.

Si no estás seguro, pulsa {{Enter}}: la opción recomendada sirve.

> *Use it for my new programs until I close Penguin* evita la pregunta en los demás programas nuevos de hoy. Al volver a abrir Penguin, pregunta otra vez.

## Cambia de idea
El destino está en la barra de herramientas, junto a la lista de compiladores. Cámbialo ahí y pulsa {{F11}}. *Automatic* deja que Penguin lo decida según las cabeceras que uses.

## Qué funciona en cada destino
- `iostream`, `string`, `vector` y el resto de C++: en todos.
- `conio.h`, `conio2.h` y `system("pause")`: en todos.
- `graphics.h`: en todos, con el mismo dibujo.
- `windows.h`: solo en *Windows*. Si eliges otro, Penguin te avisa y ofrece cambiarlo.

@shot guide/graphics-native | [rebote.cpp](../../examples/windows-graphics/rebote.cpp) como programa de macOS: no necesita el entorno Windows.

## Elige el estándar de C++
La última lista de la barra tiene C++11, 14, 17, 20 y 23. Solo salen los que acepta tu compilador: Clang en macOS, GCC en Linux y el incluido para Windows. Si no eliges, es C++17 en los tres, así que un ejercicio compila igual en cualquiera. En un proyecto, la elección se guarda con él.

`itoa`, `strrev`, `strupr`, `strlwr` y `stricmp`, que solo trae Windows, también funcionan en macOS y Linux.

## Entrega tu programa a otra persona
1. Elige **File → Export → For another computer**.
2. Marca dónde se va a usar.
3. Si tu programa lee archivos, márcalos o añádelos con *Add files*.
4. Pulsa *Save .zip*.

@shot windows/export-program | El `.zip` lleva el código y una guía breve; si se puede, también el programa ya creado.

Un programa de Linux se compila en Linux y uno de macOS en un Mac, así que en esos casos el `.zip` lleva el código. El `.exe` de Windows sí se crea desde aquí.

> macOS puede bloquear un programa que llega de otro Mac. La guía del `.zip` explica cómo abrirlo.

@check Abre `hello.cpp`, elige tu sistema y pulsa {{F11}}. En *Compile Log*, el resultado se llama `hello`, sin `.exe`.
@check Cambia el destino a *Windows* en la barra y pulsa {{F11}}. Ahora el resultado es `hello.exe` y muestra lo mismo.
=== en
Choose which computer it is for | The same code can be a macOS, Windows or Linux program.
The first time you open or compile a program, Penguin asks which computer it is for. It asks only once per program.

@shot windows/program-target | Penguin marks the option that suits your code best.

## Which one to choose
- **Your system** (*macOS* or *Linux*): the program runs directly on your computer. This is the usual choice for learning.
- ***Windows***: creates an `.exe`. Choose it if your teacher asks for an `.exe` or if the code uses `windows.h`.
- **The other system**: Penguin tests it here, and then you send the code to compile it there.

If you are not sure, press {{Enter}}: the recommended option works.

> *Use it for my new programs until I close Penguin* skips the question for the other new programs of today. When you open Penguin again, it asks again.

## Choose the C++ standard
The last list of the toolbar has C++11, 14, 17, 20 and 23. It only shows the ones your compiler accepts: Clang on macOS, GCC on Linux and the included one for Windows. If you do not choose, it is C++17 in all three, so an exercise builds the same in any of them. In a project, the choice is saved with it.

`itoa`, `strrev`, `strupr`, `strlwr` and `stricmp`, which only Windows brings, also work on macOS and Linux.

## Change your mind
The target is in the toolbar, beside the compiler list. Change it there and press {{F11}}. *Automatic* lets Penguin decide from the headers that you use.

## What works in each target
- `iostream`, `string`, `vector` and the rest of C++: in all of them.
- `conio.h`, `conio2.h` and `system("pause")`: in all of them.
- `graphics.h`: in all of them, with the same drawing.
- `windows.h`: only in *Windows*. If you choose another one, Penguin tells you and offers to change it.

@shot guide/graphics-native | [rebote.cpp](../../examples/windows-graphics/rebote.cpp) as a macOS program: it does not need the Windows environment.

## Give your program to someone else
1. Choose **File → Export → For another computer**.
2. Tick where it will be used.
3. If your program reads files, tick them or add them with *Add files*.
4. Press *Save .zip*.

@shot windows/export-program | The `.zip` has the code and a short guide and, when possible, the finished program.

A Linux program is compiled on Linux and a macOS one on a Mac, so in those cases the `.zip` has the code. The Windows `.exe` is created from here.

> macOS may block a program that comes from another Mac. The guide in the `.zip` explains how to open it.

@check Open `hello.cpp`, choose your system and press {{F11}}. In *Compile Log*, the result is called `hello`, without `.exe`.
@check Change the target to *Windows* in the toolbar and press {{F11}}. Now the result is `hello.exe` and it shows the same.
