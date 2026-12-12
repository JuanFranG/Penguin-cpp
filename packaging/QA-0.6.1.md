# Validación y publicación de Penguin cpp 0.6.1

Publicada el 12 de diciembre de 2026 a las 17:59 (America/Bogota), marcada como latest. La etiqueta v0.6.1 corresponde a `0c9a08c`. Una primera etiqueta sobre `a7f5782` falló en `check-site.py` (insignia de versión de la web sin actualizar); su release se canceló antes de compilar, sin borrador ni cambios en APT, y la etiqueta se movió al commit corregido.

| Comprobación | Resultado |
|---|---|
| Matriz de compatibilidad Windows | macOS ARM64 (Wine ARM64/FEX) y Linux amd64 (Ubuntu 24.04 en Docker con Xvfb): todos los casos pasan; `cscanf` hueco conocido y `graphics.h` fallo de compilación esperado. |
| Integración Cocoa | 430 comprobaciones antes y después del cambio de número a 0.6.1. |
| Detector de cabeceras | 35 comprobaciones, incluida `conio2.h`. |
| Ciclo de vida de procesos | 19 comprobaciones en macOS. |
| App de prueba 0.6.1 | Compilación con `lazbuild -B`; F11 compila con LLVM-MinGW y ejecuta en Terminal `pausa.cpp`, `colores.cpp`, `mi_gotoxy.cpp` y Snake. |
| Linux/Qt5 sobre la etiqueta | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/49035773610) |
| Cocoa sobre la etiqueta | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/49035773528): DMG nativo descargado y verificado en local (hdiutil válido, CFBundleVersion 0.6.1, mínimo macOS 26.0, firma ad hoc, `conio.h` y `conio2.h` incluidos). |
| Consola Windows sobre la etiqueta | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/49035773577): incluye la matriz y el ciclo de vida de procesos bajo Xvfb. |
| DEB y APT | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/49035780050): el índice anuncia penguin-cpp 0.6.1 y el motor Wine 11 privado. |
| PKG y DMG completos | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/49036727913): self-test con `PENGUIN_WINDOWS_READY pid=32 sum=6`; conserva la aserción conocida `virtual_alloc_first_teb` de un proceso auxiliar de Wine. |
| Integridad | SHA256SUMS-COMPLETE.txt coincide con los digest de GitHub; SHA256SUMS.txt se generó con los digest de los 16 adjuntos anteriores, y los archivos subidos en local coinciden con ellos. |
| Fuentes y ejemplos | `git archive` de la etiqueta; el ZIP incluye los ejemplos básicos, Pong, Tetris y Snake, sin ejecutables. |
| Web y guía | Portada con la 0.6.1 y enlace a la guía; `manual/es/windows.html`, sus capturas y los `.cpp`/`.frag` descargables responden 200 en el dominio público. |

Pendiente: integración Qt5, prueba de tecla real en `pause`, instalación en Mac limpio, Linux físico.
