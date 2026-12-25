# Plan de la 0.7.0: la misma clase en Windows, Linux y macOS

Estado: **los bloques 1, 2, 4 y 5 salieron en la [0.6.4](../RELEASE_NOTES_0.6.4.md)** ([seguimiento](../PENDIENTES.md)). El 3 y lo demás se decidirán con programas hechos en clase.

## Objetivo

Que quien dicta la clase use Penguin en Linux o en macOS al mismo ritmo que un estudiante con Embarcadero Dev-C++ en Windows: lo que se escribe en un equipo compila en el otro, sin cambiar el código ni explicar diferencias. Penguin ya se instala en los laboratorios donde trabaja el autor.

## Punto de partida, medido el 2026-12-24 con la 0.6.3

Las 143 acciones que comparten Penguin y Embarcadero tienen los mismos atajos. En Mac, además, los adapta al teclado de Apple.

| Costumbre de clase | macOS nativo | Linux nativo | Destino Windows |
|---|---|---|---|
| `#include <bits/stdc++.h>` | Falla | Bien | Falla con el compilador incluido |
| `itoa`, `strrev`, `strupr`, `stricmp` | Falla | Falla | Bien |
| `optional` y otras partes de C++17 sin tocar nada | Falla (usa C++14) | Bien (usa C++17) | Bien (usa C++17) |
| `string` sin su cabecera, arreglos de tamaño variable, `fflush(stdin)`, `setlocale` | Compila | Compila | Compila |

Compilado con Clang de Apple, GCC 13.3 y el LLVM incluido, sueltos. Dentro de Penguin, `bits/stdc++.h` ya funcionaba en los tres: la tabla se equivocaba en esa fila. No se ha probado en un Embarcadero real; su README dice que trae TDM-GCC 9.2.

## Bloques

### 1. Selector de C++ según el compilador — S

- C++11, 14, 17, 20 y 23. Cada compilador muestra solo los que acepta: Penguin se lo pregunta a Clang en macOS, a GCC en Linux y al del destino Windows.
- Visible en la barra o a un clic, y guardado por proyecto. Un solo valor por defecto en los tres, para que un ejercicio no cambie de resultado al cambiar de equipo.
- Los proyectos que ya eligieron uno no cambian.
- **Listo cuando:** el mismo archivo compila igual en los tres, y elegir un estándar que el compilador no tiene es imposible.

### 2. Las funciones de siempre, también nativas — S

- `itoa`, `strrev`, `strupr`, `strlwr`, `stricmp` y sus formas con `_`, en macOS y Linux. Un programa que define las suyas sigue compilando.
- `bits/stdc++.h` en macOS y en el destino Windows.
- **Listo cuando:** la tabla de arriba queda sin fallos. Así es en la 0.6.4.

### 3. Proyectos de ida y vuelta — M

- Abrir en Penguin un `.dev` creado en Embarcadero, cambiarlo, guardarlo y volver a abrirlo en Windows sin perder nada: rutas con `\`, tildes en nombres y en el código, opciones del compilador.
- Hay que comprobar primero cuánto funciona ya. Hacen falta dos o tres proyectos reales de clase.
- **Listo cuando:** esos proyectos van y vuelven sin diferencias que no haya hecho la persona.

### 4. Plantillas de Windows que faltan — S

- Embarcadero trae ventanas con menú, animación y editor de archivos. Penguin las había quitado porque no compilaba recursos `.rc`; desde la 0.6.3 sí.
- Hechas y rediseñadas con aspecto actual; el editor de varios documentos usa pestañas. Las dos de Direct3D se quedan fuera.
- **Listo cuando:** se crean desde File → New → Project, compilan y abren su ventana.

### 5. Modo clase — S

- Un botón que agranda la letra del editor, los mensajes y la terminal a la vez para el proyector, y otro clic lo devuelve todo a su sitio.

## Por decidir

- **Comprobar mi programa:** un botón que ejecuta el ejercicio vigilado y avisa si lee fuera de un arreglo, usa una variable sin valor o no libera memoria. No cambia el compilador: usa una opción que GCC y Clang ya traen.

## Descartado por el autor

Pruebas con personas, errores explicados o traducidos, casos de prueba para ejercicios y el bloque de fiabilidad. Tampoco: cambiar el motor de Windows por rutina, `windows.h` nativo o un asistente de inteligencia artificial.

## Orden

1 → 2 → 4 → 3. Los dos primeros son pequeños y podrían salir antes como 0.6.4.
