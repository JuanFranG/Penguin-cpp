# Penguin cpp 0.6.3

## Cambios y adiciones

Los ejercicios con `graphics.h`, `conio.h` o `system("pause")` ya son programas propios de tu Mac o de tu Linux. Solo `windows.h` necesita el modo Windows.

- **`graphics.h` nativo.** Las 114 funciones de BGI y WinBGIm, con el mismo dibujo que en Windows. El programa lleva dentro todo lo que necesita.
- **`conio.h`, `conio2.h` y `system()` nativos.** `getch`, `kbhit`, colores, `gotoxy`, y `pause`, `cls`, `color`, `title` y `chcp`.
- **Eliges para qué equipo es cada programa.** Penguin lo pregunta una vez: macOS, Windows o Linux. Se cambia en la barra de herramientas.
- **Exportar para otro equipo.** File → Export → «Para otro equipo…» prepara un `.zip` con el código, un Makefile, una guía y, si se puede, el programa ya creado.

Para los programas Windows:

- **Las 30 funciones de pantalla de Borland** en `conio2.h`: `window`, `clreol`, `gettext`, `puttext`, `movetext` y las demás.
- **Recursos `.rc`.** Menús, diálogos, icono, versión y estilos visuales, con sus errores en la pestaña Compiler y un ejemplo para descargar.
- **El perfil mide tiempos.** Tiempo propio, total y llamadas de cada función, también en los programas nativos de macOS y con GCC MinGW-w64.
- **Depurar un programa ya abierto.** Si un programa que lanzaste desde Penguin se queda en un bucle, «Adjuntar a proceso» lo detiene y muestra su línea.

### macOS

- **Motor de Windows renovado:** MetalSharp Wine 17.0 (Wine 12.0-rc1), sin Rosetta. La app completa ocupa menos y el primer arranque es más rápido. El entorno que ya tienes se actualiza solo la primera vez.
- **Ahora hace falta macOS 27.** En macOS 26, sigue con la 0.6.2.
- Incluye además rutas de gráficos alternativas y cálculo con la tarjeta gráfica (OpenCL): [cómo elegirlas](Compat/WINDOWS-MODE.md#graphics-and-gpu-routes-macos).

### Correcciones

Casi todas afectaban también a la 0.6.2:

- El IDE podía cerrarse al compilar si un archivo abierto acababa de cambiar fuera, y también al salir.
- Un proyecto Windows no compilaba si su carpeta tenía espacios, y se perdían las carpetas de cabeceras o bibliotecas con espacios.
- En Linux, el perfil de un programa nativo lento salía vacío.
- Un proyecto sin opciones guardadas no podía activar la depuración ni el perfil.
- Con GCC MinGW-w64, un programa con `-g3` no enlazaba.
- «Nueva plantilla» daba un error si el icono del proyecto guardaba sus tamaños pequeños en PNG.
- En macOS, `printimage` no imprimía en modo Windows y no avisaba.
- Los proyectos con `-lbgi` y otras bibliotecas de WinBGIm ya enlazan.
- El autocompletado seguía con las cabeceras antiguas de Windows al cambiar de carpeta de datos.

### Documentación

- Capítulo nuevo: [Elige para qué equipo es](https://juanfrang.github.io/Penguin-cpp/manual/guide/es/target.html). Los de perfil, depuración, proyectos y programas Windows están al día, con capturas de la 0.6.3.

## Validación

Comprobado en local antes de publicar; las cifras exactas y su alcance están en [QA 0.6.3](packaging/QA-0.6.3.md).

- Integración del IDE con compilación, ejecución y depuración reales: 652 comprobaciones en macOS y 578 en Linux amd64 (570 con GCC MinGW-w64).
- Matriz de 21 programas Windows en macOS y en Linux, con LLVM y con GCC MinGW-w64.
- `graphics.h`, `conio.h` y `system()` nativos: 202 comprobaciones en cada sistema, y en macOS también con detectores de errores de memoria.
- Un ejercicio completo, de crearlo a exportarlo y volver a abrirlo, en los dos sistemas. El dibujo sale idéntico como programa de macOS, de Linux y de Windows.
- Actualización desde la 0.6.2 publicada en un Ubuntu limpio.
- Todas las ventanas del IDE con capturas en macOS y 376 vistas revisadas en busca de solapes. Sin fugas de memoria en las pruebas de consola.

## Límites y pendientes

- Nadie ha probado aún esta versión en un Windows real, en un Linux físico ni en un Mac limpio. Las teclas y ventanas se comprueban con pruebas automáticas.
- Compatibilidad Windows experimental: no se garantiza toda su API. `windows.h` solo funciona en el modo Windows.
- Un programa de Linux se compila en Linux y uno de macOS en un Mac: al exportar para el otro sistema va el código.
- Los programas nativos de Linux siguen midiéndose con `gprof`.
- Adjuntar solo sirve para programas Windows lanzados por Penguin, compilados con el compilador incluido y con información de depuración.
- En macOS, los programas que compilan sombreadores HLSL al ejecutarse deben traer su compilador: es de Microsoft y no se incluye.
- En macOS no se ejecutan programas Windows de 32 bits: el motor necesita para ello un permiso que Apple solo da a desarrolladores con cuenta de pago. Tampoco lo hacían las versiones anteriores. Los programas que crea Penguin son de 64 bits.
- `printimage` se ha comprobado como PDF, no en papel.
- macOS requiere **27+ y Apple Silicon**. PKG/DMG completos experimentales sin Developer ID ni notarización.

Estado detallado en [PENDIENTES.md](PENDIENTES.md) y [compatibilidad Windows](Compat/WINDOWS-MODE.md).

## Descargas y publicación

| Sistema / contenido | Archivo |
|---|---|
| macOS 27+, Apple Silicon, entorno Windows completo | `Penguin-cpp-0.6.3-COMPLETE-UNSIGNED.pkg` o `Penguin-cpp-0.6.3-COMPLETE-UNSIGNED.dmg` |
| macOS, solo IDE nativo | `Penguin-cpp-0.6.3-arm64.dmg` |
| Linux amd64, Ubuntu 24.04 / base Mint 22 | APT recomendado; para instalación manual, instalar juntos los dos `.deb` adjuntos |
| Ejemplos: `graphics.h`, consola, recursos `.rc`, Pong, Tetris y Snake | `Penguin-cpp-0.6.3-EXAMPLES.zip` |
| Código completo del IDE | `Penguin-cpp-0.6.3-SOURCES.tar.gz` |
| Fuentes del entorno Windows de macOS | `Penguin-cpp-0.6.3-COMPAT-SOURCES.tar.gz` |
| Integridad | `SHA256SUMS.txt` y `SHA256SUMS-COMPLETE.txt` |

El entorno Windows de macOS usa el perfil revisado `penguin-windows-foss-2`; [qué incluye y qué no](Compat/REDISTRIBUTION.md).
