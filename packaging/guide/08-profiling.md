=== es
Medir tu programa | Averigua qué funciones se usan más.
Si un programa va lento, conviene medir antes de cambiarlo.

1. En la lista de compiladores, elige el que termina en *Profiling*.
2. Pulsa {{F12}} para rehacer el programa y luego {{F10}} para ejecutarlo hasta el final.
3. Abre **Execute → Profile Analysis**.

@shot windows/profiler | Cada función con el número de veces que se llamó.

En macOS y en los programas Windows, la tabla cuenta **llamadas**, no tiempo. En Linux, el programa gprof también puede dar tiempos.

Para borrar los datos y empezar de nuevo, usa **Execute → Delete Profiling Information**. Cuando termines, vuelve al compilador *Release*: medir hace el programa más lento.

@check Con el proyecto de ejemplo, `main` y `add` aparecen con 1 llamada cada una.
@check Llama a `add` dos veces en `main.cpp`, rehaz, ejecuta y abre el análisis. Ahora `add` tiene 2.
=== en
Measure your program | Find out which functions are used the most.
If a program is slow, measure before changing it.

1. In the compiler list, choose the one that ends in *Profiling*.
2. Press {{F12}} to build the program again, then {{F10}} to run it to the end.
3. Open **Execute → Profile Analysis**.

@shot windows/profiler | Each function with the number of times it was called.

On macOS and in Windows programs, the table counts **calls**, not time. On Linux, gprof can also give times.

To delete the data and start again, use **Execute → Delete Profiling Information**. When you finish, go back to the *Release* compiler: measuring makes the program slower.

@check With the sample project, `main` and `add` appear with 1 call each.
@check Call `add` twice in `main.cpp`, build, run and open the analysis. Now `add` has 2.
