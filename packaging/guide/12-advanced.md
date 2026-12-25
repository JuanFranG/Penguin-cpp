=== es
Opciones avanzadas | Compilador, bibliotecas, argumentos, plantillas y herramientas propias.
## Ajusta el compilador
**Tools → Compiler Options** cambia la configuración para todos tus programas. Para un solo proyecto, usa *Project Options*.

- *Settings*: estándar de C++, avisos y optimización.
- *General*: opciones escritas a mano. Marca la casilla para activarlas.
- *Directories*: carpetas de cabeceras y bibliotecas.
- *Programs*: qué compilador, Make y depurador se usan.

@shot windows/compiler-settings | Las opciones por grupos. Cada una muestra el texto que recibe el compilador.
@shot guide/compiler-programs | Los programas que Penguin llama en este Mac.

## Usa una biblioteca
1. En *Directories*, añade la carpeta de sus cabeceras (`.h`) y la de sus bibliotecas.
2. En *Project Options → Parameters → Linker*, escribe `-l` y su nombre, por ejemplo `-lm`.
3. Pulsa {{F12}}.

La biblioteca debe ser del mismo sistema que tu programa: una de Windows no sirve en un programa nativo de macOS.

## Pasa argumentos al programa
Escríbelos en **Execute → Parameters**. Tu programa los recibe en `argv`.

@shot windows/arguments | Los argumentos se entregan al ejecutar, no al compilar.

## Crea código con asistentes
**File → New → Class** escribe la cabecera y el código de una clase. **File → New → Project Template** guarda tu proyecto como punto de partida para otros.

@shot windows/new-class | La clase, su herencia y los archivos que se crearán.

## Añade tus herramientas
**Tools → Configure Tools** pone otros programas en el menú. `<PROJECTPATH>` y las demás macros se cambian por el valor actual.

@shot windows/edit-tool | Una herramienta con su programa, carpeta y parámetros.

## Mira la CPU
Con el depurador detenido, el botón *CPU* muestra las instrucciones, los registros y las llamadas.

@shot windows/cpu-active | Las instrucciones de `add` y los registros del procesador.

**Execute → Attach to process** depura un programa que ya está en marcha: uno nativo, o uno de Windows que ejecutaste desde Penguin. macOS puede pedir permiso o impedir los nativos.

@check Añade `-Wall` en las opciones de C++ de tu proyecto, pulsa {{F12}} y búscalo en *Compile Log*.
@check Escribe `hola` en *Parameters* e imprime `argv[1]`. Debe mostrar `hola`.
=== en
Advanced options | Compiler, libraries, arguments, templates and your own tools.
## Tune the compiler
**Tools → Compiler Options** changes the settings for all your programs. For a single project, use *Project Options*.

- *Settings*: C++ standard, warnings and optimization.
- *General*: options typed by hand. Tick the box to enable them.
- *Directories*: folders of headers and libraries.
- *Programs*: which compiler, Make and debugger are used.

@shot windows/compiler-settings | The options by group. Each shows the text that the compiler receives.
@shot guide/compiler-programs | The programs that Penguin calls on this Mac.

## Use a library
1. In *Directories*, add the folder of its headers (`.h`) and the one of its libraries.
2. In *Project Options → Parameters → Linker*, type `-l` and its name, for example `-lm`.
3. Press {{F12}}.

The library must be for the same system as your program: a Windows one does not work in a native macOS program.

## Pass arguments to the program
Type them in **Execute → Parameters**. Your program receives them in `argv`.

@shot windows/arguments | Arguments are given when running, not when compiling.

## Create code with wizards
**File → New → Class** writes the header and the code of a class. **File → New → Project Template** saves your project as a starting point for others.

@shot windows/new-class | The class, its inheritance and the files to be created.

## Add your tools
**Tools → Configure Tools** puts other programs in the menu. `<PROJECTPATH>` and the other macros are replaced by the current value.

@shot windows/edit-tool | A tool with its program, folder and parameters.

## Look at the CPU
With the debugger stopped, the *CPU* button shows the instructions, the registers and the calls.

@shot windows/cpu-active | The instructions of `add` and the processor registers.

**Execute → Attach to process** debugs a program that is already running: a native one, or a Windows one that you ran from Penguin. macOS may ask for permission or prevent the native ones.

@check Add `-Wall` to the C++ options of your project, press {{F12}} and look for it in *Compile Log*.
@check Type `hello` in *Parameters* and print `argv[1]`. It must show `hello`.
