=== es
Medir tu programa | Averigua qué funciones tardan más.
Si un programa va lento, conviene medir antes de cambiarlo.

1. En la lista de compiladores, elige el que termina en *Profiling*.
2. Pulsa {{F12}} para rehacer el programa y luego {{F10}} para ejecutarlo hasta el final.
3. Abre **Execute → Profile Analysis**.

@shot windows/profiler | `addOneByOne` se lleva casi todo el tiempo.

## Cómo leer la tabla
- El tiempo **propio** (*Own*) es el que gasta la función en su código. Empieza por la que tenga más.
- El tiempo **total** (*Total*) incluye las funciones a las que llama. En `main` es casi todo.
- *Calls* dice cuántas veces se llamó.

Una pausa o una espera del teclado no cuenta: se mide el trabajo del procesador. Funciona en macOS, en los programas Windows y, con el programa gprof, en Linux.

> Medir hace el programa más lento. Compara unas funciones con otras, no con el reloj. Si detienes el programa con {{F6}}, no quedan datos.

Para borrar los datos y empezar de nuevo, usa **Execute → Delete Profiling Information**. Cuando termines, vuelve al compilador *Release*.

@check Descarga [slow.cpp](../../examples/first-steps/slow.cpp), que suma de dos maneras. `addOneByOne` debe salir la primera, con casi todo el tiempo y 3 llamadas.
@check En `main`, usa `addWithFormula` también dentro del `for`. Rehaz, ejecuta y abre el análisis: el programa ya casi no tarda.
=== en
Measure your program | Find out which functions take the longest.
If a program is slow, measure before changing it.

1. In the compiler list, choose the one that ends in *Profiling*.
2. Press {{F12}} to build the program again, then {{F10}} to run it to the end.
3. Open **Execute → Profile Analysis**.

@shot windows/profiler | `addOneByOne` takes almost all the time.

## How to read the table
- **Own** time is what the function spends in its own code. Start with the one that has the most.
- **Total** time includes the functions that it calls. In `main` it is almost everything.
- *Calls* says how many times it was called.

A pause or a wait for the keyboard does not count: what is measured is the work of the processor. It works on macOS, in Windows programs and, with gprof, on Linux.

> Measuring makes the program slower. Compare functions with each other, not with the clock. If you stop the program with {{F6}}, there is no data.

To delete the data and start again, use **Execute → Delete Profiling Information**. When you finish, go back to the *Release* compiler.

@check Download [slow.cpp](../../examples/first-steps/slow.cpp), which adds in two ways. `addOneByOne` must come first, with almost all the time and 3 calls.
@check In `main`, use `addWithFormula` inside the `for` too. Build, run and open the analysis: the program now takes almost no time.
