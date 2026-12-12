# Penguin cpp 0.6.0

## Cambios y adiciones

Esta versión reúne las mejoras de fiabilidad, depuración nativa e interfaz y
da prioridad a la compatibilidad Windows con ejemplos reproducibles.

- Proyectos: recuperación de fallos de plantillas y archivos ausentes; cancelar
  al retirar carpetas no continúa borrando; cerrar durante F11 espera la
  cancelación del proceso. Se conservan rutas y ediciones del usuario.
- Herramientas externas: ejecución cancelable, plazos y límites de salida.
  El perfilador y los recorridos de impresión comunican los fallos sin dejar
  la interfaz esperando indefinidamente.
- Depuración: perder el adaptador limpia CPU, variables, flecha y acciones;
  la sesión puede reiniciarse. GDB y LLDB tienen regresiones reales.
- Interfaz: distribución según fuente y contenido, acceso con desplazamiento
  en pantallas pequeñas, selectores nativos y correcciones de etiquetas y
  grupos Cocoa. Búsqueda, sustitución, F3 e inversa conservan su comportamiento.
- Windows: el modo Automático reconoce comentarios entre los tokens de
  `#include`; `bits/stdc++.h` se busca en los recursos del entorno seleccionado.
- Ejemplos incluidos en el manual y las fuentes: **Pong y Tetris** con ventanas
  Win32/WGL, shaders GLSL, efectos gráficos y música PCM original mediante
  WinMM. **Snake** usa una matriz de terminal para comparar ASCII, Unicode y
  bytes CP437 con bordes, bloques, acentos y colores.
- Documentación: arquitectura, índice de unidades, auditoría visual y tabla
  persistente de pendientes actualizados. Las pruebas de ejemplos Windows
  forman parte de la CI.

## Validación

Antes del cambio de número pasaron **422 comprobaciones de integración Cocoa
y 422 Qt5**, con compilación y ejecución Windows reales, selección Automática,
cabeceras indirectas, rutas con espacios, CRT UTF-8/OEM 437/modo controlado por
el programa, reenlazado y limpieza. La selección de cabeceras pasa también las
regresiones unitarias de ambos sistemas.

La auditoría local documentada cubre 33 clases de formularios, pestañas y
categorías, 32 idiomas, dos temas y fuentes de 10/14 puntos: 11.904 vistas Cocoa
y 12.032 Qt5, sin incidencias en los perfiles verificados. Incluye área de
1024×768 y acceso mediante desplazamiento en 640×480. GDB se probó en Linux
ARM64 nativo y LLDB en macOS; el perfilador registró siete llamadas reales.

Los ejemplos gráficos compilan sin advertencias y pasan lógica, compilación de
shaders, mensajes Win32 de teclado, redimensionamiento y lectura del framebuffer.
macOS utilizó **M1 / WineMetalGL** mediante Wine ARM64/FEX; Linux amd64 en
Docker utilizó **Mesa llvmpipe**. WinMM abre, avanza la reproducción y permite
silenciar/reanudar. Linux usa un ALSA nulo privado, no altavoces físicos.

Snake pasa la prueba con PTY y teclas reales en ambos sistemas: cada matriz se
comprueba por modo, con bordes de 40 columnas, bloques, `Español: áéíóú ñ`,
UTF-8 válido, color cian y restauración del terminal.

La comprobación de impresión macOS envió un trabajo PDF retenido a CUPS,
verificó su estado y canceló exclusivamente ese trabajo. No imprimió papel.
La evidencia de empaquetado y CI de esta entrega se registra en
[QA 0.6.0](packaging/QA-0.6.0.md); los resultados anteriores no se presentan
como verificaciones nuevas de los instaladores 0.6.0.

## Límites y pendientes

- Compatibilidad Windows experimental: no se garantiza toda su API. WinBGIm /
  `graphics.h`, autocompletado con el SDK Windows y depuración/perfilado Windows
  siguen abiertos. Los ejemplos WGL no equivalen a implementar WinBGIm.
- Las pruebas nuevas llaman al compilador del IDE o al compilador/motor real
  directamente; el recorrido completo F11 y terminal interactivo sigue abierto
  en W1. Los controles gráficos automatizados usan mensajes Win32, no una
  partida manual completa.
- En el primer arranque de un prefijo, Wine puede registrar una aserción
  `virtual_alloc_first_teb` de un proceso auxiliar; se observó en este
  empaquetado aunque el self-test terminó con código cero y el marcador
  `PENGUIN_WINDOWS_READY`. Se conserva el registro completo como evidencia.
- Linux físico: quedan GPU y audio real. El contenedor acredita renderizado
  por software y la API de audio con salida nula. No se modifican prefijos
  Wine del usuario durante estas pruebas.
- macOS requiere **26+ y Apple Silicon**. El entorno ARM64/FEX no depende de
  Rosetta, pero no prueba compatibilidad con futuras versiones de macOS.
  PKG/DMG completos experimentales sin Developer ID ni notarización; quedan
  instalación en Mac limpio y verificaciones reales de Gatekeeper/actualización.
- El usuario descartó los bloques propuestos de actualización e instalación
  del plan de trabajo actual; sus límites anteriores no se marcan como resueltos.
  Tampoco se acredita salida física de impresora ni todos los perfiles posibles
  de resolución, fuente y sistema.

Se conserva el perfil revisado de dependencias y sus fuentes/licencias. Apple
GPTK/conversores, redistribuibles Microsoft opcionales y FMOD siguen excluidos.
Estado detallado en [PENDIENTES.md](PENDIENTES.md),
[auditoría visual](docs/architecture/GUI-AUDIT.md) y
[compatibilidad Windows](Compat/WINDOWS-MODE.md).

## Descargas y publicación

| Sistema / contenido | Archivo |
|---|---|
| macOS 26+, Apple Silicon, entorno Windows completo | `Penguin-cpp-0.6.0-COMPLETE-UNSIGNED.pkg` o `Penguin-cpp-0.6.0-COMPLETE-UNSIGNED.dmg` |
| macOS, solo IDE nativo | `Penguin-cpp-0.6.0-arm64.dmg` |
| Linux amd64, Ubuntu 24.04 / base Mint 22 | APT recomendado; para instalación manual, instalar juntos los dos `.deb` adjuntos |
| Ejemplos Pong, Tetris y Snake | `Penguin-cpp-0.6.0-EXAMPLES.zip` |
| Código completo del IDE | `Penguin-cpp-0.6.0-SOURCES.tar.gz` |
| Integridad | `SHA256SUMS.txt` y `SHA256SUMS-COMPLETE.txt` |

Los instaladores macOS completos contienen LLVM-MinGW/UCRT, GNU Make y Wine
ARM64/FEX. Siguen siendo experimentales y sin Developer ID/notarización.
Las fuentes de las dependencias conservan el nombre
`Penguin-cpp-0.5.0-COMPAT-SOURCES.tar.gz` porque el perfil revisado no cambió;
las fuentes del IDE corresponden a 0.6.0.

La etiqueta v0.6.0 corresponde a `5de57198d9f0db5a88d1b9be9a3d17182ead931a`.
Aprobaron [Linux y Qt5](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996119477),
[Cocoa](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996119490),
[consola, shaders, WinMM y matrices Windows](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996119467),
[DEB/APT](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996119469) y
[PKG/DMG completos](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996867900).
Los hashes de los instaladores completos coinciden con el manifiesto adjunto.

La [página del proyecto](https://juanfrang.github.io/Penguin-cpp/) incorpora
0.5.8 y 0.6.0, indicador de versión actual y capturas reales de los juegos.
