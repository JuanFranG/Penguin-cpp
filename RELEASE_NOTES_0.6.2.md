# Penguin cpp 0.6.2

## Cambios y adiciones

Más ejercicios de clase escritos para Windows compilan y funcionan sin cambios en Linux y macOS.

- **`graphics.h` en el modo Windows.** Implementación propia de las 114 funciones de BGI y WinBGIm: figuras, texto, imágenes, teclado, ratón, doble búfer, paleta, colores `COLOR(r, g, b)` y varias ventanas. No hace falta `-lbgi`. Diferencias en [GRAPHICS-H.md](Compat/GRAPHICS-H.md).
- **Depurar programas Windows.** Puntos de parada, paso a paso, variables, pila, registros y fallos de memoria, desde el mismo panel que los programas nativos, en Linux y macOS.
- **Perfilar programas Windows.** Cuenta las llamadas a cada función.
- **Autocompletado con las cabeceras de Windows** cuando el programa se compila para Windows.
- **`cscanf` funciona.** El motor Wine la aborta, así que `conio.h` lee ahora la consola por su cuenta.
- **`conio.h` y `conio2.h` compilan también con GCC MinGW-w64**, no solo con el compilador incluido.
- **`pause` funciona en cualquier sitio.** Dentro de `cls & pause`, `if`, `for`, `_wsystem` o un archivo `.bat`. Ahora lo atiende el propio `cmd`.
- **Con GCC MinGW-w64, `system("cls")` ya no cierra el programa.** En la 0.6.1 fallaba cualquier orden distinta de `pause`. Con el compilador incluido no ocurría.
- **El modo Automático acierta más.** Un `windows.h` dentro de `#ifdef _WIN32` ya no manda a Windows un programa portable. `system("pause")`, `system("cls")` y otras órdenes de Windows eligen el modo Windows aunque el programa no incluya cabeceras de Windows, siempre que el entorno esté instalado. El modo se puede seguir fijando a mano.
- **Cabeceras con mayúsculas en Linux.** `<Windows.h>`, `<WinSock2.h>` o `<Graphics.h>` funcionan como en Windows.
- **Mismo aspecto en los dos sistemas.** Se incluyen las fuentes Liberation (licencia OFL) para los programas Windows.
- Abrir un proyecto que ya está abierto no vuelve a preguntar si se quiere cerrar.
- **Autocompletado nativo más completo.** Se perdían las funciones declaradas en las cabeceras del sistema.
- Pulsar Detener justo cuando un programa acaba de terminar ya no puede cerrar el IDE.
- Nuevo ejemplo `rebote.cpp` de `graphics.h`.

### Documentación

- **[Documentación paso a paso en la web](https://juanfrang.github.io/Penguin-cpp/manual/guide/es/index.html).** Doce capítulos, de la instalación a las opciones avanzadas, con capturas de la 0.6.2 en macOS y una forma de comprobar cada paso. También en inglés.
- **Dos ayudas en el menú Help.** El manual instalado funciona sin conexión y es solo texto; la nueva entrada «Documentación en línea» abre la web con imágenes. Con el IDE en español ya no se abre la página en inglés.

### Correcciones de la interfaz

- **IDE claro en un Mac con tema oscuro.** Algunos cuadros salían negros (Buscar actualizaciones, Análisis de perfil, Editar herramienta) y el texto de los campos, casi invisible.
- **Detener un programa cierra su ventana de Terminal.** Antes quedaba abierta con un código de salida que no era del programa.
- **Salir después de ver la pestaña Clases ya no provoca un error.**
- **Chino, japonés y coreano.** El IDE ya no pierde cientos de megas de memoria al mostrar sus textos, y los japoneses con katakana de medio ancho se leen completos.
- Botones pegados o diminutos en macOS, etiquetas tapadas por su campo, nombres cortados en Clases y en el registro de compilación, y la × de las pestañas invisible en el tema oscuro.
- Las sugerencias del día se leen con tildes, y los atajos aparecen como en los menús (⌘N).

## Validación

Comprobado en local antes de publicar; las cifras exactas y su alcance están en [QA 0.6.2](packaging/QA-0.6.2.md).

- Matriz de compatibilidad de 20 casos en **macOS ARM64** (Wine ARM64/FEX) y en **Linux amd64** (Ubuntu 24.04 en una máquina virtual y en Docker, emulado en Apple Silicon), con el compilador incluido y, en Linux, también con GCC MinGW-w64.
- Integración del IDE en Cocoa y Qt5 con compilación y ejecución Windows reales.
- Sesión de depuración y ejemplo de `graphics.h` en la app real de macOS.
- Construcción e instalación del paquete DEB en un contenedor.
- Todas las ventanas del IDE revisadas una a una con capturas en macOS, en inglés y en español.
- Control de memoria (`heaptrc`) en las pruebas y en una sesión del IDE.

## Límites y pendientes

- Compatibilidad Windows experimental: no se garantiza toda su API.
- Depurar y perfilar programas Windows requiere el compilador LLVM incluido. Con GCC, Penguin lo avisa y ofrece abrir Compatibilidad con Windows para cambiarlo; no se puede adjuntar el depurador a un programa en marcha. El perfil no mide tiempos.
- `printimage` de `graphics.h` no se ha probado con una impresora.
- La prueba de `pause` y de `graphics.h` con teclado y pantalla reales la debe confirmar una persona. El sonido se comprueba por API.
- macOS requiere **26+ y Apple Silicon**. PKG/DMG completos experimentales sin Developer ID ni notarización.

Estado detallado en [PENDIENTES.md](PENDIENTES.md) y [compatibilidad Windows](Compat/WINDOWS-MODE.md).

## Descargas y publicación

| Sistema / contenido | Archivo |
|---|---|
| macOS 26+, Apple Silicon, entorno Windows completo | `Penguin-cpp-0.6.2-COMPLETE-UNSIGNED.pkg` o `Penguin-cpp-0.6.2-COMPLETE-UNSIGNED.dmg` |
| macOS, solo IDE nativo | `Penguin-cpp-0.6.2-arm64.dmg` |
| Linux amd64, Ubuntu 24.04 / base Mint 22 | APT recomendado; para instalación manual, instalar juntos los dos `.deb` adjuntos |
| Ejemplos Pong, Tetris y Snake | `Penguin-cpp-0.6.2-EXAMPLES.zip` |
| Código completo del IDE | `Penguin-cpp-0.6.2-SOURCES.tar.gz` |
| Integridad | `SHA256SUMS.txt` y `SHA256SUMS-COMPLETE.txt` |

El perfil de dependencias no cambia (penguin-windows-foss-1): sus fuentes conservan el nombre `Penguin-cpp-0.5.0-COMPAT-SOURCES.tar.gz`.
