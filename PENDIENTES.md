# Seguimiento de Penguin cpp

Última revisión: 2026-12-04. La versión publicada es 0.5.8 QoL. La etiqueta v0.5.8 corresponde al commit 9b0317cafc4698e24267c58e8fd18623bc329626.

## Trabajo abierto

El orden propuesto da prioridad a los fallos que pueden bloquear el IDE, perder trabajo o impedir una actualización. «Por revisar» identifica una pregunta de auditoría. «Por verificar» indica que falta una prueba en el entorno indicado.

| ID | Área | Estado | Qué falta y cómo comprobarlo |
|---|---|---|---|
| 01 | Impresión y PDF | Verificado con herramientas simuladas | Tres pruebas correctas en macOS y Linux, incluido proceso que ignora SIGTERM y salida continua. Plazo de diez segundos y salida limitada a 64 KiB. Falta impresión física y cancelación interactiva. La llamada sigue siendo síncrona hasta el plazo. |
| 02 | Actualización desde el IDE | Verificación parcial | Consulta y nueve regresiones de recuperación correctas, incluido fallo de descarga. El instalador descargó el DMG nativo 0.5.7 real de GitHub y lo instaló en una carpeta temporal. Falta el clic completo desde una app instalada y la actualización descargada del canal completo. |
| 03 | Compatibilidad Windows en Linux | Verificación local realizada | LLVM-MinGW/UCRT y Wine 11 privados compilan y ejecutan C/C++. Los seis casos de consola UTF-8/437/1252 pasan con caracteres, colores, teclado, cursor y restauración del terminal. La preparación y recuperación del prefijo también pasan. Entorno Linux amd64 en Docker sobre Apple Silicon. Falta ampliar la cobertura por biblioteca y verificar en Linux amd64 físico. |
| 04 | Preferencias, guardado y proyectos antiguos | Revisión y regresiones parciales | Pasan las regresiones macOS de transacciones, preferencias, guardado y proyectos antiguos. Linux verifica las transacciones y preferencias. La cancelación de descendientes pasa bajo init, que recoge los procesos zombi. Quedan revisión manual de los recorridos restantes y permisos de usuarios en instalaciones reales. |
| 05 | Depurador y perfilador nativos | Revisado con límites del entorno | La suite LLDB/DAP real pasa en macOS, incluida pausa y attach. LLVM cuenta siete llamadas en un programa conocido. GDB entrega el evento de terminación, pero falla al leer registros y avanzar bajo Linux x86_64 emulado; repetir en Linux nativo. ProfileAnalysisFrm llama a RunAndGetOutput sin cancelación ni plazo, pendiente de corregir. Falta verificación visual completa del perfilador y desconexión abrupta. |
| 06 | Analizador y dependencias internas | Corrección local verificada | Las cabeceras del proyecto se resuelven desde el .dev. Al pasar a un archivo independiente se limpian las rutas del proyecto anterior. Se corrigió la búsqueda de includes angulares en rutas de proyecto y el respaldo de includes entre comillas a las rutas del compilador. La suite del analizador pasa en macOS y Linux. La regresión del IDE comprueba resolución desde otra carpeta y limpieza del estado. Queda revisar las dependencias internas restantes del índice. |
| 07 | Selector de iconos heredado | Corregido y verificado | Se retiraron Items.ItemData y el bitmap heredado del formulario. La lista carga archivos reales, resuelve su carpeta, libera cada TIcon y omite los iconos dañados. La selección devuelve la ruta usada por Nuevo template. Regresión y captura inspeccionadas en Cocoa y Qt5. |
| 08 | Cobertura visual y funcional | Verificación ampliada | Recursos de formularios: 9.394 comprobaciones estructurales en Cocoa y Qt5. Capturas del selector de iconos inspeccionadas. PDF real de tres páginas A4 generado y fecha corregida. Validadores de las 47 vistas del manual y web correctos. Sigue pendiente la inspección visual de todas las combinaciones de idioma, fuente, tema, resolución, plantillas y exportaciones, y la impresión física. |
| 09 | Instalación y firma macOS | Paquete existente inspeccionado | La app extraída del PKG 0.5.7 pasa codesign --verify --deep --strict. pkgutil informa ausencia de firma del PKG y spctl lo rechaza por no tener firma utilizable. Falta Developer ID/notarización, Mac limpio, usuario estándar y fallos durante Installer. Estos resultados corresponden a 0.5.7; el paquete final 0.5.8 requiere otra validación. |
| 10 | Ampliaciones de compatibilidad Windows | Pendiente de desarrollo | Definir y probar por separado el alcance de graphics.h/WinBGIm, autocompletado de cabeceras Windows, depuración y perfilado. Registrar un programa reproducible por capacidad. |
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
