# Validación de Penguin cpp 0.6.2

En preparación, sin publicar. Comprobaciones locales del 23 y 24 de diciembre de 2026 en un Mac con Apple Silicon. Linux es Ubuntu 24.04 amd64 en dos entornos: Docker con Rosetta, y una máquina virtual QEMU con núcleo Linux propio. Ninguno es hardware físico.

| Comprobación | Resultado |
|---|---|
| Matriz de compatibilidad, macOS | 20 casos correctos con el entorno incluido. |
| Matriz de compatibilidad, máquina virtual Linux, compilador incluido | 20 casos correctos. `winsock` falló al principio porque la máquina no tenía `/etc/hosts`; con él, 12 de 12. |
| Matriz de compatibilidad, Docker, GCC MinGW-w64 | 10 casos relacionados con los últimos cambios. Pasan todos, con las fuentes Liberation que instala el paquete. |
| Integración del IDE | Cocoa: 478 comprobaciones. Qt5 en la máquina virtual: completa y sin fallos. Incluye depurar, detener, perfilar y autocompletar un programa Windows. La integración con GCC no se repitió después de añadir el depurador. |
| App real, macOS | Sesión de depuración completa, aviso de GCC con cambio a LLVM y ejemplo `rebote.cpp` en la app 0.6.2 de prueba. La tecla de `pause` no se pudo pulsar desde la automatización. |
| Detector, analizador, motor lldb-dap nativo, consola y ciclo de vida de procesos, macOS | Correctos. |
| DEB | Construido con `packaging/build-deb.sh`, `lintian` sin errores, instalado sobre la 0.5.6 en un contenedor. Compila y ejecuta un programa con `<WinSock2.h>`, `<WINDOWS.H>`, `<Graphics.h>` y las fuentes incluidas. |
| PKG completo | Construido con el código final y extraído, no instalado. Firma ad hoc válida, versión 0.6.2, cabeceras y servidor de depuración presentes. |
| Ventanas del IDE, macOS | 46 vistas en inglés y en español y 26 escenas del tutorial, miradas una a una con macOS en oscuro. |
| Memoria | Suites de consola con `heaptrc`: 0 bloques sin liberar. Leer los 32 idiomas no aumenta la memoria. |
| Geometría de los diálogos | Auditoría automática Cocoa en los dos temas y tamaños de letra: 0 problemas. |
| Detener desde la pausa de Terminal, macOS | Tres casos en Terminal real y dos automáticos. |
| Notas, web y manual | `check-release.py`, `check-site.py` y `check-manual.py` correctos. |

Diagnósticos conocidos: en el primer arranque del DEB en Docker, un proceso auxiliar de Wine (`syswow64\rundll32.exe`) no se inicia y el emulador muestra una aserción; el programa termina bien. En la máquina virtual, una pasada se detuvo al preparar el entorno por cuarta vez; al repetirla, completa.

Pendiente: ejecución en Actions, publicación, tecla real con `pause`, instalación en un Mac limpio y Linux físico.
