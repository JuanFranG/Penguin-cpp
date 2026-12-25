=== es
Programas de Windows | Crea y ejecuta un .exe sin salir de tu Mac o Linux.
Algunos ejercicios usan `windows.h`, o hay que entregar un `.exe`. La edición completa trae un compilador y un motor para esos programas.

## Modo automático
No tienes que configurar nada: si tu código usa `windows.h`, Penguin recomienda el destino *Windows*, crea un `.exe` y lo ejecuta. La primera vez prepara su entorno privado y tarda un poco más. `conio.h` y `graphics.h` también funcionan sin Windows: [tú eliges el destino](target.html).

@shot guide/windows-compiled | `pausa.cpp` incluye `windows.h`, así que el resultado es `pausa.exe`.

**Tools → Windows compatibility** muestra el estado del entorno y guarda lo que se usa en los programas sin destino elegido.

@shot windows/windows-compatibility | «Included environment detected»: el compilador y el motor vienen con Penguin.

## Consola con colores
Para `clrscr`, `gotoxy`, `textcolor`, `window` y las demás funciones de Borland, incluye `conio2.h`. `system("pause")` espera una tecla de verdad.

@shot guide/terminal-colors | [colores.cpp](../../examples/windows-basics/colores.cpp): colores, posición del cursor y pausa.

## Gráficos con graphics.h
Penguin incluye su propia versión de `graphics.h`. Dibuja en una ventana, y lee el teclado y el ratón.

@shot guide/graphics | [rebote.cpp](../../examples/windows-graphics/rebote.cpp): una pelota que rebota en una ventana gráfica.

## Ventanas propias
**File → New → Project** trae cuatro programas de Windows que ya funcionan, para partir de ellos: una ventana con una caja de texto y un botón (*Basic → Windows Application*), y en *Win32* una animación, un editor de texto y un editor con pestañas.

@shot guide/windows-templates | Tres de las plantillas, ejecutadas desde Penguin en macOS.

## Menús, diálogos e icono
Un proyecto con destino *Windows* también compila archivos de recursos (`.rc`). Añádelos con **Project → Add To Project**. El icono, la versión y el aspecto del `.exe` se eligen en *Project Options → Windows program*. Los errores de un `.rc` salen en la pestaña *Compiler* con su línea.

@shot windows/project-windows | El icono, los estilos visuales y los datos de versión del `.exe`.

## Depurar y medir
{{F5}}, *Profile Analysis* y *Attach to process* también funcionan con programas Windows. Necesitan el compilador LLVM incluido: si elegiste GCC, Penguin te avisa y te lleva a la ventana donde se cambia.

> La compatibilidad es amplia, pero no total. Los programas que dependen de otras bibliotecas de Windows, o del acceso directo al hardware de DOS, pueden no funcionar.

El estado de cada función está en la [guía de programas Windows](../../es/windows.html).

@check Descarga [los archivos del ejemplo](../../examples/windows-resources.zip), abre `Recursos.dev` y pulsa {{F11}}. Sale una ventana con menú e icono.
@check Abre [pausa.cpp](../../examples/windows-basics/pausa.cpp) y pulsa {{F11}}. Al pulsar una tecla, el programa termina.
@check En *Windows compatibility*, el botón *Verify environment* acaba en «Environment ready».
=== en
Windows programs | Create and run an .exe without leaving your Mac or Linux.
Some exercises use `windows.h`, or an `.exe` must be handed in. The complete edition brings a compiler and a runtime for those programs.

## Automatic mode
There is nothing to configure: if your code uses `windows.h`, Penguin recommends the *Windows* target, creates an `.exe` and runs it. The first time it prepares its private environment and takes a little longer. `conio.h` and `graphics.h` also work without Windows: [you choose the target](target.html).

@shot guide/windows-compiled | `pausa.cpp` includes `windows.h`, so the result is `pausa.exe`.

**Tools → Windows compatibility** shows the state of the environment and keeps what is used in programs without a chosen target.

@shot windows/windows-compatibility | “Included environment detected”: the compiler and the runtime come with Penguin.

## Console with colours
For `clrscr`, `gotoxy`, `textcolor`, `window` and the other Borland functions, include `conio2.h`. `system("pause")` waits for a real key.

@shot guide/terminal-colors | [colores.cpp](../../examples/windows-basics/colores.cpp): colours, cursor position and pause.

## Graphics with graphics.h
Penguin includes its own version of `graphics.h`. It draws in a window, and reads the keyboard and the mouse.

@shot guide/graphics | [rebote.cpp](../../examples/windows-graphics/rebote.cpp): a ball that bounces in a graphics window.

## Your own windows
**File → New → Project** has four Windows programs that already work, to start from: a window with a text box and a button (*Basic → Windows Application*), and in *Win32* an animation, a text editor and an editor with tabs.

@shot guide/windows-templates | Three of the templates, run from Penguin on macOS.

## Menus, dialogs and icon
A project whose target is *Windows* also compiles resource files (`.rc`). Add them with **Project → Add To Project**. The icon, the version and the look of the `.exe` are chosen in *Project Options → Windows program*. The errors of an `.rc` appear in the *Compiler* tab with their line.

@shot windows/project-windows | The icon, the visual styles and the version data of the `.exe`.

## Debug and measure
{{F5}}, *Profile Analysis* and *Attach to process* also work with Windows programs. They need the included LLVM compiler: if you chose GCC, Penguin tells you and takes you to the window where it is changed.

> Compatibility is broad, but not total. Programs that depend on other Windows libraries, or on DOS's direct access to the hardware, may not work.

@check Download [the sample files](../../examples/windows-resources.zip), open `Recursos.dev` and press {{F11}}. A window with a menu and an icon appears.
@check Open [pausa.cpp](../../examples/windows-basics/pausa.cpp) and press {{F11}}. When you press a key, the program ends.
@check In *Windows compatibility*, the *Verify environment* button ends in “Environment ready”.
