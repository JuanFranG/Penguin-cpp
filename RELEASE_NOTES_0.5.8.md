# Penguin cpp 0.5.8

## Cambios y adiciones

Actualización QoL centrada en facilitar la lectura, revisión y mantenimiento del código por personas.

- Guía de arquitectura con recorridos desde las acciones del IDE hasta sus implementaciones, índice de unidades e instrucciones de revisión manual.
- Tabla persistente de pendientes con estado, evidencia y límites de las verificaciones.
- Preparación de compilación compartida y generación del Makefile concentrada en un recorrido común para ejecutables y bibliotecas.
- Apertura y compilación de proyectos con rutas resueltas desde el archivo .dev, conservando el directorio de trabajo del IDE.
- Pertenencia coherente al añadir, cerrar, reabrir, retirar o renombrar archivos. F11 elige el destino correspondiente.
- Cambio de prioridad de compilación que conserva las pestañas abiertas y sus ediciones sin guardar.
- Búsqueda de cabeceras del proyecto con includes angulares, respaldo a las rutas del compilador y limpieza de rutas al pasar a archivos independientes.
- Selector de iconos cargado desde archivos reales, con liberación de las imágenes y omisión de iconos dañados.
- Herramientas de impresión con plazo de diez segundos y salida limitada a 64 KiB. PDF con fecha de creación inicializada.
- Regresiones de proyectos, cabeceras, iconos, impresión y recuperación del actualizador.

## Validación

En la revisión local previa al cambio de número pasaron 247 comprobaciones de integración Cocoa y 287 de Qt5. Qt5 incluyó LLVM-MinGW/UCRT y Wine 11 privados. La consola Windows pasó seis combinaciones de C/C++ y páginas de códigos UTF-8, 437 y 1252, con caracteres, colores, teclado, cursor y restauración del terminal.

Las suites de analizador, preferencias, transacciones, comandos, Makefiles y actualización se ejecutaron durante la revisión. LLDB pasó sus sesiones reales en macOS. Las herramientas simuladas de impresión pasaron en macOS y Linux. La exportación generó un PDF de tres páginas A4. Los recursos de formularios pasaron 9.394 comprobaciones estructurales. Los validadores del manual y la web comprobaron sus enlaces, recursos y tema automático.

La aplicación con el número 0.5.8 se recompiló en Cocoa y pasó 247 comprobaciones de integración. La corrección final de la fecha del PDF se verificó también en Linux.

La evidencia y el estado posterior se mantienen en PENDIENTES.md y docs/architecture/AUDIT.md. La publicación requiere comprobar los artefactos de esta versión y la CI de la revisión que se entregue.

Los artefactos locales 0.5.8 incluyen DMG nativo, PKG y DMG completos, DEB y fuentes. Pasaron la integridad de las imágenes, la firma ad hoc de la app extraída, su self-test Windows y la actualización sobre copias temporales 0.5.7. El DEB se instaló en el contenedor y arrancó sin privilegios. Lintian terminó con cero errores y 34 advertencias. Véase [QA de empaquetado](packaging/QA-0.5.8.md).

## Límites y pendientes

La auditoría completa continúa. La instalación en Mac limpio, la impresión física, la revisión visual de todas las combinaciones de idioma, fuente y resolución y el recorrido completo del botón de actualización siguen pendientes. El perfilador aún espera sin plazo a su herramienta externa. GDB no pudo leer registros en el Linux amd64 emulado sobre Apple Silicon utilizado en la revisión y requiere comprobación en Linux nativo.

La compatibilidad Windows continúa experimental. WinBGIm, depuración y perfilado Windows permanecen en la tabla de trabajo. Los paquetes macOS requieren 26+ y Apple Silicon. El PKG público 0.5.7 inspeccionado carece de firma de instalador y Gatekeeper lo rechaza. Developer ID y notarización siguen pendientes.
