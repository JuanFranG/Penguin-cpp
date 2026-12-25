=== es
Escribir más rápido | Autocompletar, buscar, moverte por el código y darle formato.
## Deja que Penguin complete
Escribe las primeras letras de un nombre y pulsa {{⌥Espacio}} ({{Ctrl+Espacio}} en Linux). Elige con las flechas y acepta con {{Enter}}.

@shot guide/completion | Al escribir «first» aparece la variable `firstNumber`.

## Busca y reemplaza
- {{⌘F}} busca en el archivo y {{⌘R}} reemplaza.
- {{⇧⌘F}} busca en varios archivos; los resultados salen en *Find Results*.
- {{⌘G}} va a una línea por su número.
- {{⇧⌘G}} muestra todas las funciones para saltar a una.

@shot windows/find | Las opciones de búsqueda: mayúsculas, palabra completa, dirección y alcance.

## Trabaja con líneas
- {{⌘E}} duplica la línea y {{⌘D}} la borra.
- {{Tab}} y {{⇧Tab}} mueven la selección a la derecha o a la izquierda.
- **Edit → Toggle Comment** convierte las líneas en comentario, o al revés.
- **Edit → Toggle Bookmark** deja una marca para volver con **Goto Bookmark**.

## Ordena el código
**Formatting → AStyle → Format Current File** corrige espacios y llaves de todo el archivo. En *Formatting Options* eliges el estilo y ves cómo quedará antes de aceptar.

@shot windows/astyle | El estilo elegido se aplica en la vista previa de abajo.

@check En `hello.cpp`, escribe `total` y pide que complete. Debe ofrecer `totalSum`.
@check Quita los espacios del principio de unas líneas y da formato. Vuelven a quedar alineadas; {{⌘Z}} lo deshace.
=== en
Write faster | Complete names, search, move around the code and format it.
## Let Penguin complete
Type the first letters of a name and press {{⌥Space}} ({{Ctrl+Space}} on Linux). Choose with the arrows and accept with {{Enter}}.

@shot guide/completion | Typing “first” offers the variable `firstNumber`.

## Search and replace
- {{⌘F}} searches the file and {{⌘R}} replaces.
- {{⇧⌘F}} searches several files; the results appear in *Find Results*.
- {{⌘G}} goes to a line by its number.
- {{⇧⌘G}} lists every function so that you can jump to one.

@shot windows/find | The search options: capitals, whole word, direction and scope.

## Work with lines
- {{⌘E}} duplicates the line and {{⌘D}} deletes it.
- {{Tab}} and {{⇧Tab}} move the selection right or left.
- **Edit → Toggle Comment** turns the lines into a comment, or back.
- **Edit → Toggle Bookmark** leaves a mark to return to with **Goto Bookmark**.

## Tidy the code
**Formatting → AStyle → Format Current File** fixes the spaces and braces of the whole file. In *Formatting Options* you choose the style and see the result before accepting.

@shot windows/astyle | The chosen style is applied in the preview below.

@check In `hello.cpp`, type `total` and ask for completion. It must offer `totalSum`.
@check Remove the leading spaces of some lines and format. They line up again; {{⌘Z}} undoes it.
