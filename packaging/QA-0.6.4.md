# Validación de Penguin cpp 0.6.4

Publicada el 25 de diciembre de 2026, marcada como latest. La etiqueta v0.6.4 corresponde a `8e8f5f0`. Comprobaciones locales del 24 y 25 de diciembre. macOS: un Mac con Apple Silicon y macOS 27.3. Linux: Ubuntu 24.04 en Docker, ARM64 sin emular y amd64 emulado con Rosetta. Ninguno es un Linux físico, y no se ha usado un Windows real.

## macOS

| Comprobación | Resultado |
|---|---|
| Integración del IDE (Cocoa) con programas Windows | 916 comprobaciones, 0 fallos, antes de rediseñar las plantillas. |
| Estándar de C++, modo clase, tamaños de ventana e instalación nueva, con el código final | 377, 0 fallos. |
| Plantillas de Windows con el código final | 203, 0 fallos: las cuatro, en C y en C++. |
| Uso de las cuatro plantillas en el Wine de Penguin | Botón, animación, guardar y abrir con tildes en UTF-8, pestañas, aviso de cambios y cierre: sin fallos. Vistas en capturas. |
| Ventanas | 744 vistas (español e inglés, claro y oscuro, letra 10 y 14), 0 incidencias. |
| Formularios contra sus clases | 9248 comprobaciones, 0 problemas. |
| `conio.h`, `system()` y `graphics.h` nativos | 202 de 202. |
| `classic.h` | Con AddressSanitizer y UBSan en C90, C17, C++98 y C++17. |
| Capturas | 50 ventanas y 18 escenas de la guía hechas con la 0.6.4. Dos escenas de Terminal siguen siendo de la 0.6.2: su salida es la misma. |

## Linux

| Comprobación | Resultado |
|---|---|
| Integración (Qt5), ARM64 sin emular | 673, 0 fallos. No incluye programas Windows. |
| Estándar de C++, modo clase e instalación nueva, con el código final, ARM64 | 371, 0 fallos. |
| Integración con programas Windows, amd64 emulado, LLVM | 833, 0 fallos. |
| Lo mismo con GCC MinGW-w64 | 611, 0 fallos, sin el bloque del modo clase. |
| Plantillas de Windows con el código final, GCC y LLVM | 203 y 203, 0 fallos. Con GCC y `-Wall -Wextra`, sin avisos. |
| Ventanas | 752 vistas, 0 incidencias. |

Incidencias:

- **Fallo corregido antes de publicar:** en una instalación nueva los compiladores se guardaban con su ruta, y Penguin avisaba de que no encontraba `/usr/bin/g++`. Lo vio el autor. Las pruebas no lo detectaban; ahora hay una que lo comprueba.
- El emulador de Linux se atascó tres veces al ejecutar un programa nativo desde la prueba. Sin emular, 0 de 41. Explica la parada sin explicar de la [0.6.3](QA-0.6.3.md).
- Con la máquina cargada, el perfil atribuyó 0,1 s de trabajo a una pausa de 0,6 s. A solas pasó.

## Publicación

| Comprobación | Resultado |
|---|---|
| Linux/Qt5, Cocoa y consola Windows sobre `main` | Correctos. Los dos primeros envíos fallaron en Linux: un campo que ya no se usaba, y una prueba que daba por instalado `xterm`. |
| DEB y APT | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/51742420097). |
| Cocoa y DMG nativo sobre la etiqueta | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/51742420044). |
| PKG y DMG completos | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/51744190513), con su prueba de arranque. |
| `.deb` publicado | Descargado; actualiza la 0.6.3 en Ubuntu 24.04 (Docker) y trae las plantillas y los dibujos nuevos. |
| `.pkg` publicado | Descargado y extraído en local, no instalado: huella y firma ad hoc válidas, versión y plantillas correctas. |
| Integridad | `SHA256SUMS.txt` con las sumas de GitHub de los 16 adjuntos. |

## Pendiente

- Un Windows real, un Linux físico, un Mac limpio y un proyecto creado en Embarcadero Dev-C++.
- Ver el modo clase en las terminales de Linux y las teclas y ventanas en manos de una persona.
