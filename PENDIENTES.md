# Seguimiento de Penguin cpp

Última revisión: 2026-12-12. La versión publicada es 0.6.0. La etiqueta v0.6.0 corresponde al commit 5de57198d9f0db5a88d1b9be9a3d17182ead931a. La anterior 0.5.8 QoL queda conservada en el historial.

## Entrega 0.6.0

La 0.6.0 quedó pública y marcada como latest el 2026-12-12, con 17 adjuntos, DEB/APT, DMG nativo, PKG/DMG completos, fuentes, ejemplos y hashes. Linux, Cocoa, Windows y ensamblado completo aprobaron en Actions. Evidencia en [QA 0.6.0](packaging/QA-0.6.0.md). Los resultados siguientes conservan el alcance y los límites de cada verificación.

| Bloque | Avance | Verificado | Qué falta |
|---|---|---|---|
| 1. Proyectos y procesos | Cerrado localmente para el alcance acordado. Herramientas cancelables; retirada de carpetas propaga Cancelar; un archivo ausente no se recrea vacío; cerrar durante F11 espera la cancelación. Las plantillas C/C++ conservan rutas absolutas y comunican fallos de carga sin liberar dos veces sus editores. | 365 comprobaciones de integración finales en Cocoa y 365 en Qt5, incluidas las regresiones de proyectos e impresión. En macOS se envió un PDF retenido a CUPS, se comprobó su estado retenido y se canceló únicamente ese trabajo. | Sin pendientes de ese recorrido. Salida física en papel no verificada: el usuario indicó que la impresora estaba apagada y aceptó cerrar la comprobación del flujo. Cancelar en el IDE detiene el envío en curso; un trabajo que CUPS ya aceptó se administra desde la cola del sistema. |
| 2. Depuración nativa | Cerrado localmente. GDB completo en Linux ARM64 nativo y LLDB real en macOS. Desconectar el adaptador limpia CPU, flecha, variables y acciones; puede reiniciarse. El perfilador muestra siete llamadas reales. | 365 comprobaciones de integración correctas en Cocoa y 365 en Qt5. Se mata dos veces el adaptador del controlador real y se comprueba su recuperación y todas las acciones enlazadas. Las sesiones completas GDB y LLDB terminan con cero bloques sin liberar. | Sin pendientes del recorrido nativo acordado. La sesión GDB completa utiliza un contenedor ARM64 nativo; la interfaz Qt5 se verifica en amd64 sobre Apple Silicon. La integración Windows no forma parte de estas pasadas. |
| 3. Interfaz | Cerrado localmente para los perfiles verificados. Distribución según la fuente, selectores nativos de proyecto, directorios y búsqueda; desplazamiento cuando el diálogo no cabe. Corregidos los grupos de acceso Cocoa, los textos recortados y dos traducciones heredadas con significado incorrecto. | 33 clases de formularios, sus pestañas y categorías; 32 idiomas × dos temas × fuentes de 10/14 puntos: 11.904 vistas Cocoa y 12.032 Qt5, consolidadas tras repetir los formularios corregidos, sin incidencias. Área de 1024×768 y acceso real al botón mediante desplazamiento en 640×480. Capturas nativas inglesas inspeccionadas y 9.417 comprobaciones estructurales por backend. Las filas de opciones se miden al abrir la pestaña para conservar texto completo y separación. La búsqueda, sustitución, F3 y repetición inversa pasan en ambos sistemas. | Sin pendientes en estos recorridos y perfiles. El alcance reproducible y los límites están en [GUI-AUDIT.md](docs/architecture/GUI-AUDIT.md). La matriz extensa es local; los nuevos pasos de geometría en CI se publicaron y aprobaron en Linux y Cocoa para la etiqueta v0.6.0. |

Última pasada final: 365 comprobaciones de integración correctas en Cocoa y otras 365 en Qt5. Los tres bloques locales anteriores quedan cerrados para el alcance indicado.

Historial de la matriz inicial: 282 comprobaciones de integración correctas en Cocoa y otras 282 en Qt5. La matriz cubre 40 combinaciones por backend; Nuevo proyecto y Acerca de pasan sus verificaciones de geometría en las ocho variantes. El perfilador muestra siete llamadas reales en ambos sistemas. Los formularios pasan 9.402 comprobaciones estructurales en cada backend. La integración Windows se omitió en estas pasadas por no configurar su toolchain de prueba.

El cierre del bloque 1 se comprobó después con 281 pruebas por backend, sin activar la matriz visual; son ejecuciones de distinto alcance. La integración Windows vuelve a quedar omitida en esa pasada. Evidencia y límites en [la auditoría](docs/architecture/AUDIT.md#cierre-del-primer-bloque-local-de-060).

Para reproducir la matriz, ejecutar Source/Tests/SafetyTest/integration.sh con PENGUIN_GUI_MATRIX=1 y WS=cocoa o WS=qt5. La variable PENGUIN_GUI_MATRIX_ONLY=1 limita la ejecución a la matriz. Los PNG y el TSV quedan bajo Source/Tests/SafetyTest/build/screenshots. En Cocoa, GetFormImage omite controles nativos; PENGUIN_NATIVE_CAPTURE=1 solicita capturas con screencapture y requiere permiso del sistema. Una captura generada queda pendiente de inspección visual hasta registrarla como revisada.

## Prioridad actual: compatibilidad Windows

Decisión del usuario del 2026-12-12: se descartan del trabajo propuesto el **bloque 4, Actualización**, y el **bloque 5, Instalación**. No se consideran completados: sus resultados y límites anteriores se conservan como referencia. Esta decisión se refiere a los bloques propuestos para continuar hacia 0.6.0, no a los IDs 04 y 05 del inventario histórico.

El **bloque 6, Compatibilidad Windows**, pasa a ser la prioridad absoluta en macOS y Linux. El trabajo de herramientas, configuración y CI se limita a lo necesario para compilar y ejecutar los programas Windows y verificar cada capacidad.

| Orden | Trabajo activo | Criterio de cierre |
|---|---|---|
| W1 | Compilación y ejecución desde el IDE | Programas reproducibles con `windows.h`, `conio.h`, `bits/stdc++.h` y bibliotecas estándar como `math.h` y `stdlib.h`. Comprobar detección del modo Automático, compilador, cabeceras, enlazado y F11 en ambos sistemas, conservando el código del usuario. Registrar las funciones concretas usadas y los errores encontrados. |
| W2 | Consola Windows | Comparar salida esperada y real para ASCII, acentos, UTF-8, CP437/1252, colores, cursor y teclado. Verificar restauración del terminal, errores y cancelación. Ampliar las pruebas existentes y conservar una regresión por fallo corregido. |
| W3 | Gráficos y bibliotecas adicionales | Definir una matriz de funciones de `graphics.h`/WinBGIm y comprobar cada una con ejemplos: compilación, apertura de ventana, dibujo, entrada y cierre. Distinguir el entorno Windows del prototipo nativo y registrar los límites de cada ruta. |
| W4 | Integración con el IDE | Autocompletado con las cabeceras del compilador Windows, diagnósticos en el editor y revisión de depuración/perfilado Windows según las capacidades reales del motor. Cada capacidad debe tener una prueba y un estado separado para macOS y Linux. |

### Avance W1 — 2026-12-12

| Capacidad | Estado local | Evidencia / pendiente |
|---|---|---|
| Selección Automática | Corregida; regresión unitaria correcta | Se reconocen comentarios entre los tokens de `#include`. Las cabeceras portables `bits`, `math` y `stdlib` no fuerzan Windows por sí solas. Se conservan las exclusiones de comentarios y cadenas. Pasan 34 comprobaciones unitarias macOS y 33 Linux; la diferencia corresponde a una aserción específica de macOS. |
| Cabecera compartida `bits/stdc++.h` | Corregida | El compilador usa `DataDirectory` del entorno seleccionado, en vez de deducir otro directorio desde el ejecutable del IDE. Prueba con recursos reubicados, tanto en proyecto como en archivo suelto. |
| Compilar y ejecutar Windows | 422 comprobaciones correctas en Cocoa y 422 en Qt5 | Regresión real con Win32, conio, STL, math y stdlib; selección Automática mediante cabeceras locales y directorios del proyecto con espacios. Cocoa usa el compilador incluido y Wine ARM64/FEX; Linux amd64 usa LLVM-MinGW/UCRT y Wine 11 privados, en Docker sobre Apple Silicon. Se comprueban UTF-8, OEM 437, modo controlado por el programa, reenlazado y limpieza de objetos de consola. |
| F11, consola interactiva y capacidades adicionales | Abierto | Esta pasada llama al compilador real del IDE y al motor Windows, pero no acredita el recorrido completo del botón F11 ni la interacción del terminal. W2, W3 y W4 siguen abiertos. |

### Ejemplos jugables Windows — 2026-12-12

| Ejemplo | Resultado local | Alcance y pendiente |
|---|---|---|
| [Pong con shaders y música](Manual/examples/windows-games/Pong.dev) | Compila con `-Wall -Wextra -Werror`; pasan física, rebotes, marcador, GLSL, eventos Win32, redimensionamiento y lectura del framebuffer en macOS y Linux. | WGL/OpenGL y shaders reales: WineMetalGL/M1 en macOS; Mesa llvmpipe en Linux amd64 sobre Docker. Glow, estelas y cancha animada. No verifica `graphics.h`/WinBGIm. |
| [Tetris con shaders y música](Manual/examples/windows-games/Tetris.dev) | Pasan piezas/rotaciones, colisiones, borrado de línea, bolsa de siete, game over y prueba gráfica en ambos motores. | Bloques sombreados por GLSL, pieza fantasma, siguiente pieza, niveles y controles. Wall kicks simples; no SRS completo. Capturas reales macOS inspeccionadas. |
| Música de ambos juegos | WinMM abre, avanza la posición de reproducción y pasa silenciar/reanudar. | Música original PCM sintetizada; macOS usa el dispositivo disponible. Linux se verifica con un ALSA nulo privado porque el contenedor no tiene dispositivo físico: no acredita sonido audible en un PC Linux. |
| [Snake de terminal / matriz](Manual/examples/windows-console-matrix/Matrix.dev) | Pasa lógica y prueba con PTY en macOS y Linux: teclado real, inicio, movimiento, cambio entre ASCII/Unicode/CP437 y salida. | Bordes de 40 columnas comprobados por modo, bloques, `Español: áéíóú ñ`, bytes UTF-8 válidos, cian y restauración del terminal. Script reproducible `check_terminal.py`; usa el mismo criterio BSD/PENDIN que las regresiones existentes. |

Los ejemplos están incluidos en la release pública 0.6.0, en el manual instalado, en las fuentes y en un ZIP separado. Las compilaciones de esta demostración invocan LLVM-MinGW y el motor real directamente. Los `.dev` incluyen el tipo de proyecto y las bibliotecas de enlace para abrirlos en el IDE; el recorrido completo F11 sigue pendiente en W1. La prueba de teclado gráfico envía mensajes Win32; la de terminal envía bytes a un PTY real. No equivalen a una partida manual completa.

La prioridad no implica que las bibliotecas o todas las APIs de `windows.h` ya estén soportadas. La matriz identificará lo verificado, lo que falla y lo que requiere implementación; compilar por sí solo no acredita ejecución correcta. En macOS se conserva el objetivo de motor ARM64/FEX sin dependencia de Rosetta. Los cambios de dependencias deben conservar la revisión de fuentes y redistribución existente.

## Página de la 0.6.0

Petición adicional del usuario del 2026-12-12: actualizar GitHub Pages, cuyo historial visible terminaba en 0.5.7. Se añaden 0.5.8 y 0.6.0, un indicador de versión actual, descarga de ejemplos y capturas reales de Pong/Tetris. Las capturas antiguas del IDE conservan su versión real. `check-site.py` contrasta ahora la versión visible y su enlace con `Source/Version.pas` para detectar una página desactualizada. Pages confirmó el despliegue built del commit 6c3e189b407ecd6209998bc522827669ce67a160. Se comprobó mediante API el contenido publicado y la conservación del índice APT 0.6.0. La revisión visual pública quedó sin realizar porque el navegador denegó el acceso al dominio.

## Formato de las notas 0.6.0

Corrección del 2026-12-12 tras la captura del usuario: se eliminan los saltos manuales dentro de párrafos y elementos de lista de las notas, manteniendo el contenido y las tablas. GitHub Releases ajusta ahora las líneas al espacio disponible. Las notas publicadas usan enlaces absolutos a los documentos del repositorio. No se cambian los instaladores ni sus hashes.

## Trabajo abierto

El inventario siguiente conserva el historial de la auditoría; su numeración no define el orden de ejecución. El trabajo activo se rige por la prioridad Windows indicada arriba. «Por revisar» identifica una pregunta de auditoría. «Por verificar» indica que falta una prueba en el entorno indicado.

| ID | Área | Estado | Qué falta y cómo comprobarlo |
|---|---|---|---|
| 01 | Impresión y PDF | Flujo verificado y aceptado | Herramientas simuladas en macOS y Linux: cancelación de un envío que ignora SIGTERM, descubrimiento cancelado sin segunda consulta, truncado, fallo silencioso y reintento. Cola CUPS real en macOS: PDF retenido, estado comprobado y trabajo cancelado sin imprimir hojas. El usuario cerró la comprobación del flujo el 2026-12-07; salida física en papel no verificada por estar apagada la impresora. |
| 02 | Actualización desde el IDE | Fuera del plan actual por decisión del usuario | Consulta y nueve regresiones de recuperación correctas, incluido fallo de descarga. El instalador descargó el DMG nativo 0.5.7 real de GitHub y lo instaló en una carpeta temporal. Falta el clic completo desde una app instalada y la actualización descargada del canal completo. |
| 03 | Compatibilidad Windows en Linux | Prioridad absoluta: ampliar la verificación existente | LLVM-MinGW/UCRT y Wine 11 privados compilan y ejecutan C/C++. Los seis casos de consola UTF-8/437/1252 pasan con caracteres, colores, teclado, cursor y restauración del terminal. La preparación y recuperación del prefijo también pasan. Entorno Linux amd64 en Docker sobre Apple Silicon. Falta ampliar la cobertura por biblioteca y verificar en Linux amd64 físico. |
| 04 | Preferencias, guardado y proyectos antiguos | Revisión y regresiones parciales | Pasan las regresiones macOS de transacciones, preferencias, guardado y proyectos antiguos. Linux verifica las transacciones y preferencias. La cancelación de descendientes pasa bajo init, que recoge los procesos zombi. Los recorridos críticos de proyectos revisados para 0.6.0 pasan también en Cocoa y Qt5: plantillas, rutas, retirada de carpetas cancelada, archivos ausentes y cierre durante F11. Siguen pendientes los permisos de usuarios en instalaciones reales. |
| 05 | Depurador y perfilador nativos | Cerrado localmente para 0.6.0 | Sesión GDB completa verificada en Linux ARM64 nativo y LLDB/DAP real en macOS, incluida pausa y attach. La pérdida abrupta y el reinicio se prueban también desde el controlador del IDE en Cocoa y Qt5, con limpieza de CPU, variables y acciones. El perfilador incorpora cancelación y plazo y muestra siete llamadas reales. Resultados del desarrollo local; aún no publicados. |
| 06 | Analizador y dependencias internas | Corrección local verificada | Las cabeceras del proyecto se resuelven desde el .dev. Al pasar a un archivo independiente se limpian las rutas del proyecto anterior. Se corrigió la búsqueda de includes angulares en rutas de proyecto y el respaldo de includes entre comillas a las rutas del compilador. La suite del analizador pasa en macOS y Linux. La regresión del IDE comprueba resolución desde otra carpeta y limpieza del estado. Queda revisar las dependencias internas restantes del índice. |
| 07 | Selector de iconos heredado | Corregido y verificado | Se retiraron Items.ItemData y el bitmap heredado del formulario. La lista carga archivos reales, resuelve su carpeta, libera cada TIcon y omite los iconos dañados. La selección devuelve la ruta usada por Nuevo template. Regresión y captura inspeccionadas en Cocoa y Qt5. |
| 08 | Cobertura visual y funcional | Cerrado localmente para los perfiles de 0.6.0 | 33 clases de formularios con todas sus pestañas y categorías en 32 idiomas, dos temas y fuentes de 10/14 puntos, sin incidencias finales en Cocoa y Qt5. 9.417 comprobaciones estructurales por backend. Capturas nativas inglesas inspeccionadas; búsqueda y grupos de acceso contrastados en detalle. Se conserva la verificación previa de PDF y validadores del manual. El punto 01 recoge el cierre acordado de impresión sin prueba física. Alcance y límites en GUI-AUDIT.md. |
| 09 | Instalación y firma macOS | Fuera del plan actual por decisión del usuario | La app extraída del PKG 0.5.7 pasa codesign --verify --deep --strict. pkgutil informa ausencia de firma del PKG y spctl lo rechaza por no tener firma utilizable. Falta Developer ID/notarización, Mac limpio, usuario estándar y fallos durante Installer. Estos resultados corresponden a 0.5.7; el paquete final 0.5.8 requiere otra validación. |
| 10 | Ampliaciones de compatibilidad Windows | Prioridad absoluta: W1–W4 | Definir y probar por separado el alcance de graphics.h/WinBGIm, autocompletado de cabeceras Windows, depuración y perfilado. Registrar un programa reproducible por capacidad. |
| 11 | Entrega de la refactorización | Publicada y verificada | Release v0.5.8 pública y marcada como latest. CI de Linux/Qt5, Cocoa, consola Windows, Release y ensamblado completo macOS correcta. DEB y repositorio APT generados por Actions. DMG nativo de CI y PKG/DMG completos ensamblados y probados en macOS 26. Fuentes y hashes adjuntos. El índice APT público anuncia 0.5.8. Siguen abiertos los límites de los puntos 01 a 10. |

## Avances comprobados

| Avance | Evidencia |
|---|---|
| Preparación de compilación y limpieza compartida | Primera pasada en Cocoa con 256 comprobaciones y entorno Windows. |
| Apertura de archivos desde el proyecto | Dos archivos homónimos en carpetas distintas. Se abrió el miembro correcto, se reutilizó su pestaña y se informó del miembro ausente. Verificado en Cocoa y Qt5. |
| Generación de Makefiles | Ejecutable, bibliotecas estática y compartida, Makefile personalizado y carpeta de salida bloqueada. Pasaron 271 comprobaciones en Cocoa y 295 en Qt5. |
| Pertenencia de pestañas y destino de F11 | Añadir, cerrar, reabrir, retirar, cancelar y renombrar. El cambio de prioridad conservó dos pestañas y sus ediciones. Última pasada: 281 comprobaciones en Cocoa y 305 en Qt5. La integración Windows se ejecutó en macOS. |

Última verificación de las rutas de cabeceras y del estado del IDE: 243 comprobaciones en Cocoa y 283 en Qt5. Cocoa omitió en esa pasada la integración Windows, que sí se ejecutó en Qt5. Las suites del analizador se repitieron con el código final en ambos sistemas.

Los recuentos corresponden a ejecuciones sucesivas. Los recorridos y las pruebas están en la [auditoría](docs/architecture/AUDIT.md), la [suite de integración](Source/Tests/SafetyTest/integrationtest.lpr) y la [hoja de ruta](ROADMAP.md).

## Cómo mantener la tabla

En cada avance, actualizar la fila correspondiente y la fecha en el mismo cambio que el código o la prueba. Si queda una parte sin verificar, indicar la plataforma y la comprobación pendiente. Al cerrar una fila, conservar su ID en «Avances comprobados» con la prueba y el resultado. Registrar los hallazgos nuevos con otro ID. Distinguir siempre una corrección local, una verificación en CI y una versión publicada.


## Revisión acumulada para 0.5.8 QoL

Se repitieron las suites nativas de analizador, plataforma, GDB/MI, LLDB/DAP, Makefiles, actualización, entorno Windows, seguridad y herramientas de impresión. Pasaron los validadores del manual y la web, las nueve regresiones de recuperación del instalador y las comprobaciones de versión, notas y changelog. La integración anterior al cambio de número pasó 247 comprobaciones en Cocoa y 287 en Qt5, con el entorno Windows activado en Qt5. Los siguientes pasos de distribución requieren validar los nuevos artefactos 0.5.8 y la CI de la revisión que se publique.

La aplicación con el número 0.5.8 se recompiló en Cocoa y pasó 247 comprobaciones de integración. Esta pasada omite Windows; su verificación Qt5 figura arriba. La corrección final de la fecha PDF se probó también en Linux.

Los resultados de los artefactos 0.5.8 y sus límites se registran en [QA de empaquetado](packaging/QA-0.5.8.md). Se verificó el reemplazo local de una app completa 0.5.7 y la conservación de la anterior ante un DMG nativo.


## Publicación 0.5.8 verificada

- [Release pública y archivos](https://github.com/JuanFranG/Penguin-cpp/releases/tag/v0.5.8).
- [Linux/Qt5](https://github.com/JuanFranG/Penguin-cpp/actions/runs/47475679292), [macOS/Cocoa](https://github.com/JuanFranG/Penguin-cpp/actions/runs/47475679337) y [consola Windows](https://github.com/JuanFranG/Penguin-cpp/actions/runs/47475679323) correctos sobre la etiqueta.
- [Release y APT](https://github.com/JuanFranG/Penguin-cpp/actions/runs/47475679369) y [paquetes completos macOS](https://github.com/JuanFranG/Penguin-cpp/actions/runs/47477038927) correctos.
- Inventario y hashes del paquete completo contrastados con los assets subidos. API de latest e índice APT públicos comprobados.
