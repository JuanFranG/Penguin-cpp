# Penguin cpp 0.6.1

## Cambios y adiciones

Versión de corrección centrada en la compatibilidad Windows de los ejercicios de clase.

- **`system("pause")` ya espera una tecla.** En 0.6.0 el programa se quedaba colgado en la terminal: el `conhost` de Wine nunca avisa de las teclas a quien espera sobre la entrada de la consola, que es lo que hace `pause` de cmd. El soporte de consola de Penguin atiende ahora `pause`, `pause>nul` y `pause > nul` leyendo una tecla directamente; cualquier otra orden sigue yendo a `cmd`.
- **Funciones de Borland en `<conio2.h>`, opcional.** `clrscr`, `gotoxy`, `wherex`, `wherey`, `textcolor`, `textbackground` y los 16 colores (`BLACK` … `WHITE`), con el nombre del antiguo paquete conio2 de Dev-C++. `<conio.h>` sigue siendo la de MinGW, así que los programas que definen su propio `gotoxy` o usan `RED`/`GREEN` siguen compilando. El modo Automático reconoce `conio2.h` como cabecera Windows.
- `cputs` y `cgets` enlazan con la UCRT (antes fallaban con símbolo indefinido).
- El perfil Windows enlaza siempre `gdi32`, `winmm` y `ws2_32`: los ejercicios con ventanas, sonido o sockets ya no necesitan opciones extra.
- Al terminar un programa ejecutado desde el IDE terminan también los procesos que creó.
- Nueva matriz de compatibilidad Windows (17 casos) y prueba de ciclo de vida de procesos; auditoría de las API de `graphics.h`/BGI y conio de Borland en `Compat/API-AUDIT.md`.

## Validación

Comprobado en local antes de publicar:

- Matriz de compatibilidad en **macOS ARM64** (Wine ARM64/FEX) y en **Linux amd64** (Ubuntu 24.04 en Docker con Xvfb, no hardware físico): pasan biblioteca estándar, consola (incluidos los avisos de `pause`), conio, hora, archivos, hilos, registro, ventanas, sonido, Winsock, `system()` y los nuevos casos `conio_user_code` y Borland en C y C++. `cscanf` queda como hueco conocido y `graphics.h` como fallo de compilación esperado.
- Integración Cocoa: **430 comprobaciones** correctas con compilación y ejecución Windows reales. Detección de cabeceras: 35 comprobaciones. Ciclo de vida de procesos: 19 comprobaciones.
- El recorrido F11 con `pause` en la app 0.6.0 real reproducía el cuelgue; la corrección se comprobó con las pruebas automáticas y la terminal de prueba.

La evidencia de empaquetado y CI de esta entrega se registra en [QA 0.6.1](packaging/QA-0.6.1.md).

## Límites y pendientes

- Compatibilidad Windows experimental: no se garantiza toda su API. `graphics.h`/WinBGIm sigue sin estar disponible; `cscanf` compila pero el motor Wine la aborta; no hay depuración ni perfilado de programas Windows desde el IDE.
- La prueba de `pause` con una tecla real en Terminal de macOS y en Linux Mint físico la debe confirmar una persona; la integración Qt5 no se repitió para esta versión antes del número.
- El sonido se comprueba por API, no por audio real. Linux se probó en contenedor.
- macOS requiere **26+ y Apple Silicon**. PKG/DMG completos experimentales sin Developer ID ni notarización.

Estado detallado en [PENDIENTES.md](PENDIENTES.md) y [compatibilidad Windows](Compat/WINDOWS-MODE.md).

## Descargas y publicación

| Sistema / contenido | Archivo |
|---|---|
| macOS 26+, Apple Silicon, entorno Windows completo | `Penguin-cpp-0.6.1-COMPLETE-UNSIGNED.pkg` o `Penguin-cpp-0.6.1-COMPLETE-UNSIGNED.dmg` |
| macOS, solo IDE nativo | `Penguin-cpp-0.6.1-arm64.dmg` |
| Linux amd64, Ubuntu 24.04 / base Mint 22 | APT recomendado; para instalación manual, instalar juntos los dos `.deb` adjuntos |
| Ejemplos Pong, Tetris y Snake | `Penguin-cpp-0.6.1-EXAMPLES.zip` |
| Código completo del IDE | `Penguin-cpp-0.6.1-SOURCES.tar.gz` |
| Integridad | `SHA256SUMS.txt` y `SHA256SUMS-COMPLETE.txt` |

El perfil de dependencias no cambia (penguin-windows-foss-1): sus fuentes conservan el nombre `Penguin-cpp-0.5.0-COMPAT-SOURCES.tar.gz`.
