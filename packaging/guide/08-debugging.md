=== es
Depurar paso a paso | Detén el programa donde quieras y mira cuánto vale cada variable.
Cuando el resultado no es el que esperabas, el depurador te deja avanzar línea a línea.

## Prepara el programa
1. Abre el [proyecto de ejemplo](../../examples/header-project.zip).
2. En la lista de compiladores, elige el que termina en *Debug*.
3. Pulsa {{F12}} para rehacer el programa con esa información.

## Pon un punto de parada
Ve a la línea que te interesa y pulsa {{F4}}, o haz clic en su número. La línea queda en rojo. Debe ser una línea que haga algo, no un comentario ni una vacía.

@shot guide/breakpoint | El programa se detendrá antes de ejecutar la línea 6.

## Avanza
Pulsa {{F5}} para empezar. Los botones están en la pestaña *Debug* de abajo.

- {{F7}} *Next line*: ejecuta la línea y pasa a la siguiente.
- {{F8}} *Into function*: entra en la función que se llama en esa línea.
- *Continue*: sigue hasta el próximo punto de parada.
- {{F6}} *Stop Execution*: termina.

## Mira las variables
Pulsa *Add watch* y escribe un nombre. Su valor aparece a la izquierda y cambia mientras avanzas. En *Evaluate* puedes calcular una expresión, como `left + right`.

@shot windows/debugger | Detenido en `calculator.cpp`: left vale 2, right vale 3 y total vale 5.

> En macOS el depurador puede detenerse primero al entrar en `main`. Pulsa *Continue* para llegar a tu punto de parada.

## Un programa Windows que ya está abierto
¿Lo ejecutaste con {{F10}} y se quedó en un bucle? No hace falta empezar de nuevo:

1. Compílalo con el compilador *Debug* y ejecútalo desde Penguin.
2. Cuando se quede parado, elige **Execute → Attach to process**.
3. Penguin lo detiene y muestra la línea en la que está. *Continue* lo deja seguir.

@check Pon la parada en la línea 5 de `calculator.cpp`, pulsa {{F5}} y vigila `total`. Debe valer 5.
@check Pulsa {{F6}}. El título deja de mostrar «[Debugging]».
=== en
Debug step by step | Stop the program where you want and see the value of each variable.
When the result is not what you expected, the debugger lets you move line by line.

## Prepare the program
1. Open the [sample project](../../examples/header-project.zip).
2. In the compiler list, choose the one that ends in *Debug*.
3. Press {{F12}} to build the program again with that information.

## Set a breakpoint
Go to the line that interests you and press {{F4}}, or click its number. The line turns red. It must be a line that does something, not a comment or an empty one.

@shot guide/breakpoint | The program will stop before running line 6.

## Move forward
Press {{F5}} to start. The buttons are in the *Debug* tab below.

- {{F7}} *Next line*: runs the line and goes to the next.
- {{F8}} *Into function*: enters the function called on that line.
- *Continue*: goes on to the next breakpoint.
- {{F6}} *Stop Execution*: ends.

## Watch the variables
Press *Add watch* and type a name. Its value appears on the left and changes as you move. In *Evaluate* you can calculate an expression, such as `left + right`.

@shot windows/debugger | Stopped in `calculator.cpp`: left is 2, right is 3 and total is 5.

> On macOS the debugger may first stop on entering `main`. Press *Continue* to reach your breakpoint.

## A Windows program that is already open
Did you run it with {{F10}} and it is stuck in a loop? There is no need to start again:

1. Compile it with the *Debug* compiler and run it from Penguin.
2. When it gets stuck, choose **Execute → Attach to process**.
3. Penguin stops it and shows the line where it is. *Continue* lets it go on.

@check Set the breakpoint on line 5 of `calculator.cpp`, press {{F5}} and watch `total`. It must be 5.
@check Press {{F6}}. The title no longer shows “[Debugging]”.
