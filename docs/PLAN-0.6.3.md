# Plan de la 0.6.3

Estado: **en curso desde el 2026-12-24; hechos en local los bloques 1 a 9, sin publicar.** Los avances se registran en [PENDIENTES.md](../PENDIENTES.md).

## Objetivo

Que un ejercicio con `graphics.h`, `conio.h` o `system("pause")` funcione como programa propio de macOS o de Linux, sin Wine, y que cada persona elija para qué sistema trabaja. El modo Windows se queda para `windows.h` y para entregar un `.exe`, y se completa: recursos `.rc`, `conio` de Borland, depurador y perfil.

## Cómo corre cada destino

| | macOS (nuevo) | Windows |
|---|---|---|
| Se crea | Un programa ARM64 propio | Un `.exe` x64 |
| Se ejecuta | Directo en el procesador | Wine ARM64; FEX traduce el código x64. No usa Rosetta |
| Ventana de `graphics.h` | SDL3 sobre Metal | La dibuja Wine |
| `windows.h` | No existe | Sí |

Metal y Rosetta son cosas distintas: Metal dibuja, y lo que evita Rosetta es FEX.

## Comprobado antes de escribir el plan (2026-12-24, macOS 27, Apple Silicon)

- macOS exige manejar las ventanas desde el hilo principal, y ahí corre el programa del alumno. Una entrada propia (`-Wl,-e`) lo resuelve: el `main` del alumno pasa a otro hilo. Se mantienen `cin`, los argumentos, los objetos globales y el código de salida; SDL3 informó de `metal`.
- El `windres` del compilador incluido convierte un `.rc` con menú y diálogo en un objeto enlazable.
- La SDL3 de Homebrew exige macOS 27, y Penguin promete 26. Hay que compilar la nuestra.

Falta comprobar lo mismo en Linux.

## Flujo para quien programa

1. **La primera vez** que abre un `.cpp` o un proyecto, crea uno o compila, Penguin pregunta: **«¿Para qué equipo es este programa?»** macOS, Windows o Linux.
2. Viene marcada la opción que encaja con el código. Con `windows.h`, Windows; con el resto, el sistema en el que está.
3. Una casilla, «Usar para mis programas nuevos hasta cerrar Penguin», evita repetir la pregunta en esa sesión; al cerrar se olvida. «Decidir al compilar» la aplaza.
4. La respuesta se guarda con el proyecto (`.dev`) o, para un archivo suelto, en las preferencias. El `.cpp` no se modifica.
5. Un selector junto a la lista de compiladores muestra el destino y permite cambiarlo.
6. Si el destino no puede ser, Penguin lo dice y ofrece el cambio: «Este programa usa `windows.h`, que solo existe en Windows».

Quien ya fijó Nativo o Windows en un proyecto conserva su elección y no recibe la pregunta.

**El otro sistema.** macOS y Linux comparten la forma de escribir programas, pero no los ya compilados. Desde un Mac se puede crear y probar un programa de macOS o de Windows; para Linux se entrega el código, con **File → Export**.

## Exportar para otro equipo

El submenú **File → Export** ya existe, con HTML, RTF y TeX, que son para imprimir o publicar el código. Se le añade **«Para otro equipo…»**:

1. Se elige el destino: macOS, Windows o Linux.
2. Penguin muestra la lista de lo que irá en el `.zip`. Se puede añadir o quitar.
3. Guarda el `.zip`, y avisa si el código usa algo que no existe en ese destino, como `windows.h` en Linux.

| Dentro del `.zip` | macOS | Windows | Linux |
|---|---|---|---|
| Todos los `.cpp` y `.h` del proyecto, o los que incluya un archivo suelto | Sí | Sí | Sí |
| Proyecto `.dev`, iconos y recursos | Sí | Sí | Sí |
| Datos que el programa lee: textos, imágenes, sonidos | Los que se marquen | Los que se marquen | Los que se marquen |
| `graphics.h` y `conio.h` de Penguin, en fuente, si se usan | Sí | Sí | Sí |
| Makefile y una guía corta: qué instalar y qué orden escribir | Sí | Sí | Sí |
| Programa ya compilado | Si se exporta desde un Mac | Sí | Si se exporta desde Linux |

Penguin propone los datos que están en la carpeta del programa, pero no puede saber con certeza cuáles lee: por eso se enseñan. No se incluyen rutas ni datos personales, ni los restos de compilación. Un `.cpp` suelto que solo usa la biblioteca estándar no necesita nada de esto, y la ventana lo dice.

## Bloques

Tamaño relativo: S, unas pocas piezas; M, un bloque normal; L, comparable al `graphics.h` de la 0.6.2.

### 1. Elegir el destino — M

- `FileNeedsWindows` (`WindowsGameCore.pas`) pasa a dar tres respuestas: solo Windows, adaptable (`graphics.h`, `conio.h`, `system`) o estándar.
- Ventana de la pregunta, selector en la barra y memoria del destino (`main.pas`, `Compiler.pas`, `Project.pas`, `devCFG.pas`). Textos en español e inglés.
- El autocompletado usa las cabeceras del destino elegido.
- **Listo cuando:** un proyecto y un archivo suelto recuerdan su destino al reabrirlos, los `.dev` anteriores se comportan igual que antes y el selector cambia el resultado de F11.

### 2. `system()` y `conio.h` nativos — M

- `system`: `pause`, `cls`, `color` y `title` hacen lo esperado; cualquier otra orden va al sistema. Funciona también fuera del IDE.
- `conio.h` y `conio2.h`: las 30 funciones de Borland revisadas; hoy hay 7. Incluye teclas de flecha con doble código, como en DOS.
- El terminal queda como estaba al terminar, también con Control-C o al detener.
- **Listo cuando:** los casos `conio*`, `borland_conio*` y `system_cmd` de la matriz pasan en nativo.

### 3. `graphics.h` nativo — L

- Separar `Compat/windows/include/graphics.h` en dos partes: el dibujo, común, y la ventana, el teclado, el ratón, las letras y las imágenes, una por sistema. Así un arreglo del dibujo vale para todos.
- Parte nativa con SDL3, letras Liberation y lectura de BMP, PNG, JPEG y GIF. Sustituye al prototipo que había en `Compat/native`.
- SDL3 dentro del programa: funciona en otro Mac sin instalar nada. Versión fijada por SHA-256 y licencias (zlib y las de letras e imágenes) en `REDISTRIBUTION.md` y en el archivo de bloqueo.
- **Listo cuando:** las 96 comprobaciones de `graphics`, `graphics_more` y `graphics_c` pasan en macOS y Linux, y `rebote.cpp` da el mismo dibujo en los dos destinos.

### 4. Conectar lo nativo al IDE y a los instaladores — M

- Biblioteca y cabeceras en el PKG, los DMG y el DEB, también en el DMG nativo, que hoy no trae nada de esto.
- Compilar, depurar y perfilar con `graphics.h` nativo desde F9, F11 y F5, en archivos sueltos y proyectos.
- **File → Export → Para otro equipo…**, como se describe arriba.
- **Listo cuando:** en un Mac sin Homebrew ni SDL, F11 abre `rebote.cpp` sin Wine, y su `.zip` para Linux se compila en un Ubuntu limpio siguiendo solo su guía.

### 5. `conio` de Borland en Windows — S

- Las 15 que faltan: `window`, `clreol`, `insline`, `delline`, `gettext`, `puttext`, `movetext`, `gettextinfo`, `textattr`, `textmode`, `highvideo`, `lowvideo`, `normvideo`, `getpass` y `_setcursortype`.
- `conio.h` sigue sin definir nombres que un programa pueda traer propios, como `gotoxy`.
- **Listo cuando:** los mismos casos pasan en Windows y en nativo.

### 6. Recursos `.rc` — M

- Los proyectos Windows compilan sus `.rc`, el icono, la información de versión y el manifiesto con `windres`, también en el Makefile generado. Sustituye al aviso actual (80236).
- Los errores del `.rc` aparecen en la pestaña Compiler con su línea.
- Ejemplo nuevo con menú, diálogo e icono.
- **Listo cuando:** ese ejemplo abre su menú y su diálogo, y se recompila si cambia el `.rc` o el icono.

### 7. Perfil con tiempos — M

- Tiempo total y propio de cada función, además de las llamadas, para programas Windows y de macOS, con la misma tabla.
- Medir hace el programa más lento; la ventana lo indica.
- **Listo cuando:** en un programa con una función lenta conocida, esa función sale primera, y dos hilos o una función recursiva no falsean la suma.

### 8. Depurar un programa Windows ya abierto — M

- Hoy hay que iniciarlo con F5. Con esto se podrá pulsar «Adjuntar» a uno que Penguin lanzó con F10 o F11 y que se quedó parado o en un bucle.
- Solo programas compilados con el compilador *Debug* y lanzados por Penguin, y solo desde el mismo equipo.
- **Listo cuando:** se detiene un bucle infinito en marcha, se ve su línea y el programa puede continuar.

### 9. Revisión y publicación — M

- **Flujo de trabajo completo**, pedido por el usuario el 2026-12-24: repetir [WorkflowTest](../Source/Tests/WorkflowTest/run.sh), ampliado con los bloques 5 a 8, y presentarle el resultado paso a paso.
- **Motor de Windows en macOS** (decidido por el usuario el 2026-12-24): pasar de MetalSharp Wine 6.5 a la versión vigente ese día, con macOS 27 como mínimo. La evaluación de la 17.0 está en PENDIENTES. Incluye licencias, fuentes exactas, exclusiones, textos y web, y probar la actualización de un entorno ya creado.
- Impresión: siempre como PDF, sin enviar nada a la impresora.
- Matriz en los tres destinos, integración en Cocoa y Qt5, memoria con `heaptrc` y con el detector de Clang para la biblioteca nativa, y revisión de seguridad.
- Capítulo nuevo de la documentación sobre elegir el destino, con capturas; actualizar el de programas de Windows.
- Pasos nuevos en Actions, notas, web y APT.

## Orden

1 → 2 → 3 → 4 es el camino de lo nativo, y cada paso necesita el anterior. 5, 6, 7 y 8 no dependen entre sí ni de él. Cada bloque se cierra con sus pruebas antes de abrir el siguiente.

## Fuera de la 0.6.3

- `windows.h` nativo: sería rehacer Wine.
- Depurar programas compilados con GCC MinGW-w64: el aviso que lleva a LLVM ya lo resuelve.
- Crear ejecutables de Linux desde macOS, o de macOS desde Linux.
- `printimage` nativo con impresora.

## Riesgos

| Riesgo | Qué hacer |
|---|---|
| Un programa creado en un Mac y descargado en otro puede quedar bloqueado: no lleva firma de desarrollador | Explicarlo en la documentación y al preparar la entrega |
| Diferencias de dibujo o de letras entre Windows y nativo | Mismo código de dibujo y mismas letras; comparar píxeles en las pruebas |
| Separar `graphics.h` puede romper lo que ya funciona en Windows | Hacer primero la separación, con las 96 comprobaciones en verde, y después añadir la parte nativa |
| La pregunta puede cansar | Se hace una vez, y se puede fijar para todos |
| Programas que usan el tamaño exacto de los tipos de Windows (`long`) | Avisar en la documentación; elegir Windows en esos casos |

## Decisiones

- Ejecutable de Linux desde macOS: descartado; se entrega el código con Exportar (usuario, 2026-12-24).
- Adjuntar (bloque 8): incluido, al final para no retrasar `graphics.h` (usuario, 2026-12-24).
