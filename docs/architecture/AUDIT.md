# Revisión técnica hacia Penguin cpp 0.5.8

Base: commit `aaccd622`. El inventario abarca las unidades Pascal del producto, incluidos los controles portados en VCL. El mapa funcional también incluye los recursos, las pruebas, el empaquetado y la entrega. La lectura detallada de esta revisión se concentró en arranque, apertura de archivos, selección del destino y preparación de compilación, ejecución y limpieza. Una unidad inventariada no cuenta como revisada línea por línea.

| Prioridad | Evidencia | Consecuencia y decisión |
|---|---|---|
| Corregida | Project.OpenUnit cambiaba el directorio de trabajo de todo el IDE para abrir una unidad. | Ahora resuelve la ruta desde el archivo de proyecto y busca primero el editor abierto. Si un miembro existente desapareció, muestra su ruta y devuelve un fallo. Las unidades nuevas se pueden seguir editando antes de guardarlas. |
| Corregida | La generación del Makefile cambiaba el directorio de trabajo del IDE. | BuildMakeFile resuelve desde el archivo de proyecto las carpetas de salida e inclusión y el Makefile personalizado. El ejecutable y las bibliotecas comparten la escritura del archivo. La regresión compila desde otra carpeta, comprueba el destino de los archivos y provoca un fallo de creación del directorio de objetos. |
| Corregida | Añadir una pestaña abierta al proyecto dejaba F11 en modo archivo. Reordenar por prioridad copiaba la referencia al editor en una unidad temporal cuyo destructor cerraba la pestaña. | La unidad actualiza la pertenencia del editor cuando se vincula o se separa. El orden cambia moviendo unidades en la lista. La regresión comprueba el destino de compilación al añadir, retirar, cancelar la retirada, reabrir y renombrar, y conserva dos pestañas al cambiar la prioridad. |
| Media | PrepareForCompile y PrepareForClean repetían la selección de herramientas y la configuración del destino. PrepareForRun contenía otra copia. | Consolidado en esta revisión. Compilar sigue guardando, limpiar y ejecutar no adquieren ese efecto lateral. Se conserva la selección explícita de archivo para los llamadores que la requieren. |
| Media | Un recuento textual de las cláusulas uses de 96 archivos de producción encuentra referencias a main en 32 y a devCFG en 46. Incluye referencias condicionales. | Mover carpetas no rompe esas dependencias. Revisar primero la interacción de Compiler, Project y Editor con MainForm. Extraer una decisión solo cuando pueda describirse sin términos visuales. |
| Corregida | IconFrm.lfm conservaba Items.ItemData y un bitmap heredado que se borraban al arrancar. AddItem filtraba imágenes sin liberar TIcon. | Se cargan los archivos ICO en una lista nativa con columnas, se liberan las imágenes temporales y se omiten archivos dañados. La regresión verifica el formulario y la ruta seleccionada en Cocoa y Qt5. |
| Media | UpdateInstall encapsula excepciones del lanzamiento como False. | Al revisar las actualizaciones, seguir ese resultado hasta el mensaje visible. Comprobar si el usuario puede distinguir un fallo al iniciar el instalador de un fallo posterior dentro del instalador. |

El [seguimiento de pendientes](../../PENDIENTES.md) registra el estado de cada recorrido y los resultados posteriores a la primera pasada.

## Orden para la lectura humana

Primero revisar guardado y pertenencia de archivos por su impacto en el trabajo del usuario. Después seguir la compilación desde la acción hasta la salida del proceso. Revisar a continuación las preferencias y la compatibilidad con proyectos antiguos, seguidas de los motores de depuración y compatibilidad. Terminar con los diálogos, recursos, paquetes y actualización. El mapa principal identifica el código de entrada de cada recorrido.

Para aceptar una modificación, registrar una entrada real, qué estado se modifica, un fallo provocado y el resultado observado. Conservar los nombres de claves INI, formatos de proyecto, eventos publicados de formularios y contratos de la línea de comandos al reorganizar unidades. Separar los movimientos de archivos de los cambios de lógica para que el historial sea legible.

## Límites de la evidencia

Las pruebas de la release publicada constituyen una referencia histórica. Esta revisión no repitió la instalación en un equipo limpio, la impresión física, la inspección visual de cada traducción ni un examen de todo el código de terceros de LLVM, Wine y FEX. La documentación del perfil redistribuido está en Compat/REDISTRIBUTION.md. El inventario incluye código del producto y no convierte esas dependencias en código mantenido por Penguin.

## Contratos observados en otras áreas

- **Guardado.** En Editor.SaveAs se selecciona el destino antes de suspender el monitor. La escritura precede al cambio de identidad. La excepción de escritura restablece la codificación. FileTransactions.AtomicWriteFile distingue enlaces simbólicos y enlaces físicos múltiples. La revisión manual debe conservar estas diferencias al extraer una operación de guardado.
- **Depuración.** El lector DAP acumula mensajes parciales, valida la longitud y solo entrega objetos JSON al motor. En caso de JSON inválido descarta el mensaje. Para revisar una incidencia de «depurador detenido», comprobar por separado la recepción del mensaje, su encolado y el aviso de fin del lector.
- **Actualizador.** UpdateCheckCore limita el tiempo de conexión y de consulta, restringe los protocolos y devuelve un estado distinto para cancelación. UpdateInstall lanza el instalador. La recuperación de archivos en macOS pertenece al script install-macos.sh. Un único botón oculta tres operaciones que conviene probar por separado.
- **Arranque.** penguin-cpp.lpr decide el archivo INI antes de intentar enviar los documentos a una instancia abierta. El orden importa: dos instancias con configuraciones diferentes no deberían intercambiar documentos.
- **Traducciones.** MultiLangSupport separa apertura, selección, detección de codificación y resolución de cadenas por ID. Una etiqueta inglesa visible por respaldo no demuestra por sí sola que se haya cargado el idioma elegido.
- **Dependencias de compilación.** El índice enlaza cada unidad de producción con las otras que menciona en sus cláusulas uses. Incluye ambas ramas de compilación condicional. Sirve para elegir qué consumidores leer antes de editar una unidad compartida.

## Recursos y entrega

Lang contiene los catálogos que consume el IDE. Templates aporta material de proyectos nuevos. Icons y Fonts son recursos distribuidos. AStyle y ClangFormat tienen documentación de herramientas externas. Manual y packaging/site cubren el contenido para usuarios. Source/Tools contiene utilidades de mantenimiento y captura. Los scripts de packaging y los workflows de .github/workflows construyen y validan los paquetes. El contenido de build es resultado local y no debe usarse como definición de la arquitectura.

Para revisar una release, empezar por Version.pas, RELEASE_NOTES de esa versión y packaging/changelog. Seguir build.yml y macos.yml hasta sus pruebas y artefactos. Después leer release.yml para APT y macos-complete.yml para el entorno completo. Distinguir un paquete generado, uno extraído y comprobado, y uno realmente instalado sobre una versión anterior.

- **Impresión.** PdfPrint.RunTool lee la salida hasta que termina el proceso externo. La revisión añadió un plazo de diez segundos y un límite de salida de 64 KiB. Tres pruebas de lp simulado cubren éxito, bloqueo y salida continua. El llamador sigue esperando de forma síncrona hasta el plazo. Quedan Linux, impresora física y cancelación interactiva.
- **Cabeceras.** CppPreprocessor.HandleInclude consulta la rama condicional actual antes de resolver el nombre con las rutas globales y del proyecto. Al revisar un fallo de autocompletado, distinguir lo que ve este analizador de lo que compila la herramienta externa.
- **Preparación Windows.** WindowsSetupFrm contiene plazos de espera y una unión del hilo protegida contra llamadas repetidas. Al simplificar el diálogo, conservar el orden de cancelación, espera y liberación del trabajador.

## Validación de la refactorización

Se recompilaron la aplicación y la suite de integración en Cocoa, con Lazarus 3.8 y Free Pascal 3.2.4rc2. La ejecución con las herramientas del paquete macOS 0.5.7 y un prefijo temporal terminó con código 0 y 256 comprobaciones correctas. Entre ellas figuran pertenencia al proyecto, cancelación, cambio de perfil, reenlazado y limpieza de objetos de consola. Esta ejecución cubre la ruta Windows desde un host macOS. No equivale a repetir la suite Qt5 en Linux.


## Verificación de los puntos 01 a 06

La impresión se probó con herramientas simuladas en macOS y Linux, incluida una que ignora SIGTERM y otra que escribe continuamente. El límite sigue dejando una espera síncrona de hasta diez segundos. La consulta del actualizador pasó 14 comprobaciones y su instalador nueve regresiones de recuperación. Se descargó el DMG nativo 0.5.7 real a una instalación temporal y se verificó su firma. El botón de la app instalada y la descarga completa siguen pendientes.

La consola Windows pasó en Linux con Wine 11 privado y LLVM-MinGW/UCRT, en seis combinaciones de lenguaje y página de códigos. La máquina anfitriona es Apple Silicon y el contenedor es amd64. GDB no pudo leer registros durante su sesión real en ese entorno, aunque recibió la terminación del motor. Esa limitación requiere repetir la sesión en Linux nativo. La prueba de cancelación de procesos falló por un descendiente zombi cuando el contenedor carecía de init y pasó al ejecutarla bajo init.

La revisión de preferencias y transacciones ejecutó sus suites existentes. LLDB pasó sus sesiones reales y el perfil LLVM contó siete llamadas en un programa conocido. El perfilador aún espera sin plazo al proceso externo. El analizador conservaba rutas de un proyecto anterior y omitía las rutas del proyecto al resolver includes angulares. Las rutas se resuelven ahora desde el proyecto y se limpian al pasar al modo independiente. La prueba del IDE contrasta esta búsqueda con una compilación real que usa el mismo header.


## Revisión de los puntos 07 a 09

El selector de iconos se comprobó con un archivo válido y otro dañado y se inspeccionaron capturas reales en Cocoa y Qt5. Los formularios pasaron 9.394 comprobaciones estructurales en cada backend. El PDF de prueba tiene tres páginas A4 y fecha de creación explícita. Los validadores de la web y del manual pasan. La cobertura visual completa continúa abierta.

Se consultaron las firmas del PKG público 0.5.7 y de su app extraída. La app pasa codesign y el paquete carece de firma de instalador. Gatekeeper rechaza el paquete con «no usable signature». La actualización QoL 0.5.8 se prepara en el código y requiere construir y verificar sus propios paquetes antes de publicar.


## Primer avance local hacia 0.6.0

La ejecución de herramientas del perfilador y CUPS tiene ahora un diálogo cancelable sobre el trabajador existente TDevRun. El resultado distingue cancelación, error del proceso, plazo y truncado de salida. Las pruebas de integración comprueban la respuesta del diálogo y un recuento real de siete llamadas desde la ventana del perfilador. Las pruebas de adaptador cubren fin inesperado y reinicio en GDB y LLDB; la sesión real LLDB pasa localmente.

La matriz inicial contiene cuarenta combinaciones por backend para Acerca de, Nuevo proyecto, opciones del editor, entorno e iconos. Sus comprobaciones de geometría señalan que los controles caben, sin acreditar por sí solas legibilidad ni cobertura de todas las pestañas. La matriz detectó y motivó la corrección de las filas de Nuevo proyecto y de los créditos grandes en Qt5. La captura nativa final de Cocoa falló y sigue pendiente. El alcance restante se registra en PENDIENTES.md.

La pasada final local terminó con 282 comprobaciones de integración en Cocoa y 282 en Qt5, con Windows omitido en ambas. El perfilador real contó siete llamadas en ambos backends. Se verificaron las ocho variantes de Nuevo proyecto y Acerca de; la corrección de Acerca de conserva un único OnShow, que redistribuye el contenido antes de centrar sus enlaces. Las 9.402 comprobaciones estructurales de cada backend, Cocoa y Qt5, terminaron sin problemas.


## Cierre del primer bloque local de 0.6.0

El 2026-12-07 se terminó la revisión local de los recorridos críticos de proyectos y procesos. Las suites completas del IDE terminaron con código 0 y 281 comprobaciones en Cocoa y otras 281 en Linux/Qt5. Son 24 regresiones adicionales respecto de la pasada sin matriz de 257 comprobaciones. No se activó la matriz visual ni el toolchain Windows en estas ejecuciones. Linux corre en un contenedor amd64 sobre Apple Silicon.

| Recorrido revisado | Resultado y evidencia |
|---|---|
| Crear desde plantilla C/C++ | `NewUnit` resuelve nombres relativos respecto al proyecto. `AssignTemplate` conserva esa ruta en la unidad y el editor. Las pruebas crean y guardan `src/main.c` y `src/main.cpp` desde otra carpeta de trabajo y contrastan el contenido guardado. |
| Fallo al cargar una plantilla | Una fuente de plantilla sin permiso de lectura hace fallar la asignación. El proyecto conserva la propiedad de su editor hasta ser liberado; la prueba comprueba que el número de editores se restaura. Se eliminó la liberación interna que dejaba una referencia colgante y ocultaba el fallo. |
| Apertura, guardado y Guardar como | Se mantienen las pruebas de resolución de miembros, archivo ausente, solo lectura, cancelación, guardado vacío, nombre de destino y fallo de escritura. Guardar un miembro cerrado que falta ahora informa del error y conserva el proyecto pendiente; no crea un archivo vacío. Restaurar el archivo permite guardar de nuevo. Las unidades realmente nuevas siguen guardándose. |
| Retirar y renombrar miembros o carpetas | Cancelar la retirada de una carpeta anidada propaga el fallo hasta sus antecesores y conserva la rama y las ediciones canceladas. El éxito se devuelve correctamente y no borra fuentes del disco. Los miembros retirados antes de una cancelación posterior no se restauran automáticamente; las carpetas restantes se vuelven a registrar. Se mantienen las pruebas de renombrado fallido, sustitución y pertenencia de pestañas. |
| Compilar, reconstruir, limpiar y F11 | Se mantienen los casos de ejecutable ausente, salida no nula, diagnóstico sin salto final, compilación detenida, recursos no soportados, Makefile personalizado y limpieza selectiva. F11 fallido no ejecuta el binario anterior; F9 posterior no hereda Ejecutar. |
| Cerrar durante F11 | El IDE borra la acción posterior y espera a que termine la cancelación antes de liberar el proyecto. La regresión arranca una compilación lenta, cierra el proyecto en menos de tres segundos y comprueba que la acción Abortar queda deshabilitada y el ejecutor no arranca. Cerrar sin proyecto es inocuo. |
| Impresión y descubrimiento de impresoras | Las pruebas atraviesan `PrintPDF`/`GetPrinters` y el diálogo real con un ejecutable CUPS simulado. Cubren Cancelar ante SIGTERM ignorado, omitir la segunda consulta tras cancelar, salida truncada con código 0, error silencioso y reintento. `RunPrintTool` conserva el fallo por truncado en vez de convertirlo en éxito a partir del código 0. |

Se consultó CUPS real con acceso al sistema. Se envió un PDF de prueba con `lp -H hold`, se comprobó `job-hold-until-specified` en la cola local y se canceló exclusivamente ese trabajo. La consulta posterior confirmó que ya no estaba activo. La prueba no imprimió hojas y no modificó otros trabajos ni la configuración de la impresora.

El usuario informó de que la impresora estaba apagada y aceptó cerrar la comprobación del flujo. La salida física en papel queda expresamente **no verificada**, sin bloquear ese cierre acordado. El botón Cancelar del IDE detiene un envío CUPS en curso; no es una interfaz de administración de trabajos ya aceptados. Esos trabajos se cancelan desde la cola del sistema. No se publicaron ni instalaron estos cambios como nueva release.

## Cierre local de los bloques 2 y 3 de 0.6.0

El 2026-12-09 quedaron cerrados los tres primeros bloques locales para los recorridos y perfiles descritos. La versión pública sigue siendo 0.5.8; estos resultados corresponden a la copia de trabajo, sin publicación ni ejecución nueva de GitHub Actions.

| Comprobación | Resultado final |
|---|---|
| Integración del IDE | 365 comprobaciones correctas en Cocoa y 365 en Qt5. Incluyen proyectos, guardado, cancelación, opciones, búsqueda, sustitución y recuperación del depurador. La integración del compilador Windows se omitió por no configurar su toolchain de prueba. |
| Depuración nativa | LLDB/DAP real en macOS y GDB completo en Linux ARM64 nativo, con pausa, avance, variables, registros, salida y reinicio según cada suite. Ambas terminan sin bloques de memoria sin liberar. La integración del controlador mata dos veces su adaptador y comprueba flecha, CPU, variables, identificadores de puntos de parada y todas las acciones enlazadas. |
| Formularios | 9.417 comprobaciones estructurales correctas por backend, 86 clases de componentes y 36 recursos de formularios. |
| Matriz de interfaz | 33 clases de ventanas con pestañas y categorías, 32 idiomas, temas claro y oscuro, y fuentes de 10 y 14 puntos. Se ejecutó la matriz completa y se repitieron las ventanas corregidas; el resultado consolidado contiene 11.904 vistas Cocoa y 12.032 Qt5, sin incidencias pendientes. Son vistas de prueba, no ese número de capturas inspeccionadas manualmente. |
| Ventanas pequeñas | Matriz en un área de 1024 × 768. Una regresión adicional comprueba en 640 × 480 que el desplazamiento alcanza el botón de aceptación y que reabrir no acumula escalados. |
| Inspección nativa | Capturas inglesas de las 33 ventanas por defecto, más detalle de las ventanas corregidas. Se contrastaron especialmente Nuevo proyecto, opciones, grupos de acceso, categorías, formateador y búsqueda. Búsqueda se inspeccionó en claro y oscuro y con ambas fuentes. |

Las correcciones de interfaz incluyen distribución medida, un área desplazable real cuando falta espacio y selectores nativos en lugar de los contenedores heredados problemáticos. Cocoa conserva la distribución propia de los grupos de botones de acceso; el auditor incluye ahora sus controles internos. Las opciones de archivo distribuyen sus filas según la altura real y ajustan las casillas al abrir su pestaña. Búsqueda utiliza un selector de operación y un panel, de modo que las etiquetas se dibujan con contraste correcto.

La regresión funcional de búsqueda recorre sus cuatro operaciones y la repetición en ambos sentidos. Encontró y corrigió el caso de Qt que mantenía seleccionado «Todo el ámbito»: ahora se selecciona explícitamente «Desde el cursor» antes de repetir. También se corrigió el catálogo ruso que asignaba el texto de ligaduras al ID de tamaño de fuente y se aclararon dos etiquetas castellanas largas o ambiguas.

El auditor Cocoa libera sus objetos temporales nativos entre ventanas; recorrer miles de vistas dentro de un solo evento de Lazarus ya no los retiene hasta terminar la matriz. Los workflows incorporan una comprobación de geometría en ambos temas y fuentes, con área pequeña. Esos pasos se verificaron localmente; su ejecución remota requiere publicar los cambios.

Los comandos, el inventario y los límites están en [GUI-AUDIT.md](GUI-AUDIT.md). Linux/Qt5 se ejecuta en un contenedor amd64 sobre Apple Silicon; la sesión GDB completa utiliza Linux ARM64 nativo. La revisión no certifica todos los monitores, DPI, tamaños arbitrarios de fuente ni la calidad lingüística de cada traducción. La aceptación del flujo de impresión sin salida en papel se conserva en el cierre del bloque 1. No se generaron paquetes de release con estas modificaciones.
