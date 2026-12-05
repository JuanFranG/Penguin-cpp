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
