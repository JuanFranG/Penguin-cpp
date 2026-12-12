# Validación y publicación de Penguin cpp 0.6.1

Estado: preparada en local; pendiente de etiqueta, CI y publicación.

| Comprobación | Resultado |
|---|---|
| Matriz de compatibilidad Windows | macOS ARM64 (Wine ARM64/FEX) y Linux amd64 (Ubuntu 24.04 en Docker con Xvfb): todos los casos pasan; `cscanf` hueco conocido y `graphics.h` fallo de compilación esperado. |
| Integración Cocoa | 430 comprobaciones antes y después del cambio de número a 0.6.1. |
| Detector de cabeceras | 35 comprobaciones, incluida `conio2.h`. |
| Ciclo de vida de procesos | 19 comprobaciones en macOS. |
| App de prueba 0.6.1 | Compilación con `lazbuild -B`; F11 compila con LLVM-MinGW y ejecuta en Terminal `pausa.cpp`, `colores.cpp`, `mi_gotoxy.cpp` y Snake. |

Pendiente: integración Qt5, prueba de tecla real en `pause`, instalación en Mac limpio, Linux físico.
