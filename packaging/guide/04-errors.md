=== es
Entender y corregir errores | Lee el mensaje, salta a la línea y arréglala.
Equivocarse es parte de programar. Aquí tienes [un programa con dos errores](../../examples/first-steps/broken.cpp) para practicar.

1. Abre `broken.cpp` y pulsa {{F9}}.
2. Mira la pestaña *Compiler*. Cada fila dice la línea, la columna y qué pasó.
3. Haz doble clic en una fila. El editor salta a esa línea y la marca.

@shot guide/errors | Dos errores: falta un punto y coma en la línea 5 y hay un nombre mal escrito en la 7.

## Corrige siempre el primero
Un solo error puede provocar varios mensajes. Arregla el primero, vuelve a compilar y sigue con lo que quede.

- `expected ';' at end of declaration`: falta un punto y coma al final de esa línea.
- `use of undeclared identifier`: ese nombre no existe. Suele ser una letra de más o de menos; el mensaje a veces propone el correcto.
- `file not found`: el `#include` no encuentra ese archivo. Revisa el nombre y las mayúsculas.
- `undefined symbol`: declaraste una función, pero falta su código o el archivo que lo contiene.

> *Warning* no impide crear el programa, pero suele señalar un fallo real. Conviene leerlos.

@check Corrige los dos errores y pulsa {{F11}}. Debe mostrar `Age: 18` y `Next year: 19`.
=== en
Understand and fix errors | Read the message, jump to the line and fix it.
Making mistakes is part of programming. Here is [a program with two errors](../../examples/first-steps/broken.cpp) to practise.

1. Open `broken.cpp` and press {{F9}}.
2. Look at the *Compiler* tab. Each row gives the line, the column and what happened.
3. Double-click a row. The editor jumps to that line and marks it.

@shot guide/errors | Two errors: a missing semicolon on line 5 and a misspelled name on line 7.

## Always fix the first one
A single error can cause several messages. Fix the first, compile again and continue with what is left.

- `expected ';' at end of declaration`: a semicolon is missing at the end of that line.
- `use of undeclared identifier`: that name does not exist. It is usually one letter too many or too few; the message sometimes suggests the right one.
- `file not found`: the `#include` cannot find that file. Check the name and its capitals.
- `undefined symbol`: you declared a function, but its code, or the file that holds it, is missing.

> A *Warning* does not stop the program from being created, but it often points to a real mistake. Read them.

@check Fix both errors and press {{F11}}. It must show `Age: 18` and `Next year: 19`.
