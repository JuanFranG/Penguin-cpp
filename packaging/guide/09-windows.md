=== es
Programas de Windows | Usa windows.h, conio.h y graphics.h sin salir de tu Mac o Linux.
Muchos ejercicios de clase usan cabeceras que solo existen en Windows. La edición completa trae un compilador y un motor para esos programas.

## Modo automático
No tienes que configurar nada: si tu código usa `windows.h`, `conio.h` o `graphics.h`, Penguin crea un programa Windows (`.exe`) y lo ejecuta. La primera vez prepara su entorno privado y tarda un poco más.

@shot guide/windows-compiled | `pausa.cpp` incluye `windows.h`, así que el resultado es `pausa.exe`.

Puedes elegir el modo en **Tools → Windows compatibility**: *Automatic*, *Native* (nunca Windows) o *Windows* (siempre).

@shot windows/windows-compatibility | «Environment ready»: el compilador y el motor funcionan.

## Consola con colores
Para `clrscr`, `gotoxy` y `textcolor`, incluye `conio2.h`. `system("pause")` espera una tecla de verdad.

@shot guide/terminal-colors | [colores.cpp](../../examples/windows-basics/colores.cpp): colores, posición del cursor y pausa.

## Gráficos con graphics.h
Penguin incluye su propia versión de `graphics.h`. Dibuja en una ventana, y lee el teclado y el ratón.

@shot guide/graphics | [rebote.cpp](../../examples/windows-graphics/rebote.cpp): una pelota que rebota en una ventana gráfica.

## Depurar y medir
{{F5}} y *Profile Analysis* también funcionan con programas Windows. Necesitan el compilador LLVM incluido: si elegiste GCC, Penguin te avisa y te lleva a la ventana donde se cambia.

> La compatibilidad es amplia, pero no total. Los programas que dependen de otras bibliotecas de Windows, o del acceso directo al hardware de DOS, pueden no funcionar.

El estado de cada función está en la [guía de programas Windows](../../es/windows.html).

@check Abre [pausa.cpp](../../examples/windows-basics/pausa.cpp) y pulsa {{F11}}. Al pulsar una tecla, el programa termina.
@check En *Windows compatibility*, el botón *Verify environment* acaba en «Environment ready».
=== en
Windows programs | Use windows.h, conio.h and graphics.h without leaving your Mac or Linux.
Many class exercises use headers that only exist on Windows. The complete edition brings a compiler and a runtime for those programs.

## Automatic mode
There is nothing to configure: if your code uses `windows.h`, `conio.h` or `graphics.h`, Penguin creates a Windows program (`.exe`) and runs it. The first time it prepares its private environment and takes a little longer.

@shot guide/windows-compiled | `pausa.cpp` includes `windows.h`, so the result is `pausa.exe`.

You can choose the mode in **Tools → Windows compatibility**: *Automatic*, *Native* (never Windows) or *Windows* (always).

@shot windows/windows-compatibility | “Environment ready”: the compiler and the runtime work.

## Console with colours
For `clrscr`, `gotoxy` and `textcolor`, include `conio2.h`. `system("pause")` waits for a real key.

@shot guide/terminal-colors | [colores.cpp](../../examples/windows-basics/colores.cpp): colours, cursor position and pause.

## Graphics with graphics.h
Penguin includes its own version of `graphics.h`. It draws in a window, and reads the keyboard and the mouse.

@shot guide/graphics | [rebote.cpp](../../examples/windows-graphics/rebote.cpp): a ball that bounces in a graphics window.

## Debug and measure
{{F5}} and *Profile Analysis* also work with Windows programs. They need the included LLVM compiler: if you chose GCC, Penguin tells you and takes you to the window where it is changed.

> Compatibility is broad, but not total. Programs that depend on other Windows libraries, or on DOS's direct access to the hardware, may not work.

@check Open [pausa.cpp](../../examples/windows-basics/pausa.cpp) and press {{F11}}. When you press a key, the program ends.
@check In *Windows compatibility*, the *Verify environment* button ends in “Environment ready”.
