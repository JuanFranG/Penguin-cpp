# Validación de Penguin cpp 0.6.3

Publicada el 24 de diciembre de 2026, marcada como latest. La etiqueta v0.6.3 corresponde a `215fff8`. Comprobaciones locales del mismo día. macOS: un Mac con Apple Silicon y macOS 27.3. Linux: Ubuntu 24.04 amd64 en Docker con Rosetta y en una máquina virtual QEMU con núcleo Linux propio. Ninguno de los dos Linux es hardware físico, y no se ha usado un Windows real.

## macOS

| Comprobación | Resultado |
|---|---|
| Integración del IDE (Cocoa), con el entorno Windows de la app final | 652 comprobaciones, 0 fallos. Incluye depurar, adjuntar, perfilar, recursos y exportar. |
| Matriz de programas Windows, motor 17.0 | 21 de 21 casos. |
| Entorno creado con el motor 6.5 | Se actualiza solo en unos 5 segundos; 9 casos repetidos después, correctos. |
| Pong y Tetris (OpenGL, sombreadores GLSL, música) | Pasan sus pruebas propias. El sonido se comprueba por API. |
| Rutas de gráficos y cálculo | Mullion, WineMetalGL, MoltenVK y MetalCL; y, elegidas a mano, DXVK, VKD3D-Proton, Zink, KosmicKrisp y OpenCL de Apple. Cada una dibuja o calcula y se comprueba el resultado. Zink y KosmicKrisp juntos dibujan en negro. |
| `conio.h`, `system()` y `graphics.h` nativos | 202 de 202, y otra vez 202 de 202 con AddressSanitizer y UBSan. |
| Flujo de trabajo de principio a fin | 10 etapas sin fallos. El dibujo es idéntico, byte a byte, como programa de macOS y como `.exe`. |
| Memoria | Nueve baterías de consola y la de plegado con `heaptrc`: 0 bloques sin liberar. |
| Geometría de los diálogos | 376 vistas, 0 problemas. Formularios contra sus clases: 9428 comprobaciones. |
| PKG completo | Construido con el código final y extraído, no instalado: 610 MB, firma ad hoc válida, mínimo macOS 27.0. |
| Impresión | Código y `printimage` como PDF. No se ha impreso en papel. |
| Capturas | 50 vistas y 17 escenas hechas con la app 0.6.3. |

## Linux

| Comprobación | Resultado |
|---|---|
| Paquete `.deb` | Construido con este código, `lintian` sin errores. Actualiza la 0.6.2 instalada desde el repositorio APT público en un Ubuntu limpio. |
| Integración del IDE (Qt5), sin depurador, Docker | LLVM: 578 comprobaciones. GCC MinGW-w64: 570. 0 fallos. |
| Matriz de programas Windows, Wine 11.0 | LLVM: 21 de 21. GCC: 21 de 21. |
| `conio.h`, `system()` y `graphics.h` nativos | 202 de 202, con las bibliotecas que instala el paquete. |
| Depurar y adjuntar a un programa Windows, máquina virtual | Batería completa, 224 comprobaciones, 0 fallos. |
| Flujo de trabajo de principio a fin, máquina virtual | 10 etapas sin fallos, con `gdb` y con el depurador de Windows. |
| `gdb` con programas nativos, máquina virtual | 49 de 49, dos veces. |
| `.zip` exportado desde el Mac | En un Ubuntu 24.04 ARM64 limpio, solo con su guía: compila y dibuja lo mismo, byte a byte. |

Incidencias de las pruebas, no de Penguin salvo que se diga:

- `system_cmd` con GCC agotó el tiempo con la máquina cargada. La prueba dejaba de repetir la tecla si el cursor parpadeaba; corregida, pasa siempre.
- Dos pruebas de `gdb` pausaban a los 300 ms, y en la máquina emulada el programa aún se estaba cargando. `PENGUIN_TEST_SLOW=1` amplía ahora esa espera.
- **Sin explicar:** una pasada con GCC se quedó parada al ejecutar un programa nativo, con tres baterías y la creación de un disco a la vez en Docker con Rosetta. El programa ya había terminado. No se repitió en la batería completa ni en 11 200 ejecuciones a plena carga.

## Publicación

| Comprobación | Resultado |
|---|---|
| Linux/Qt5 sobre la etiqueta | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/51703987768). El [primer envío](https://github.com/JuanFranG/Penguin-cpp/actions/runs/51699063934) falló por una variable que Linux no usaba. |
| Cocoa sobre la etiqueta, en macOS 27.0.1 | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/51703987805). Dos intentos anteriores fallaron al preparar el compilador: el guardado apuntaba al Xcode de la imagen anterior, y Homebrew ya entrega FPC 3.2.4 para arrancar. |
| Consola Windows sobre la etiqueta | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/51703987722), con LLVM y con GCC MinGW-w64. |
| DEB y APT | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/51703987798). Un Ubuntu limpio ve y descarga la 0.6.3 desde el repositorio público. |
| PKG y DMG completos | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/51705995055), con el motor preparado desde su archivo original. |
| PKG publicado, descargado y extraído en local | Huellas y firma ad hoc válidas; 21 de 21 casos con su compilador y su motor. No instalado. |
| Integridad | `SHA256SUMS.txt` con las sumas de GitHub de los 16 adjuntos; las cinco comprobadas en local coinciden. |
| Web | Portada, documentación, imágenes y ejemplos responden 200. |

En la prueba del PKG apareció un límite que no estaba escrito: los programas Windows de 32 bits no se ejecutan en macOS. Tampoco con el motor 6.5. Añadido a las notas publicadas.

## Pendiente

- Un Windows real, un Linux físico, un Mac limpio y las teclas y ventanas en manos de una persona.
