# Cómo leer Penguin cpp

El [manual de usuario](Manual/es/index.html) explica qué hacer en el IDE. Esta guía sigue esas mismas acciones desde el código. El punto de partida es la versión 0.5.7. Los nombres de métodos sirven para buscarlos aunque cambien los números de línea.

## Primer recorrido: compilar y ejecutar

1. Abre [main.pas](Source/main.pas) y busca `actCompRunExecute`. F11 pide a `StartCompilation` la acción posterior `csaRun`. F9 usa el mismo método con `csaNone`.
2. En `PrepareForCompile`, sigue `PrepareBuildEnvironment` para ver cómo se comprueban el compilador y sus carpetas. Después, `SelectCompilerTarget` limpia el archivo y el proyecto del intento anterior. Usa el destino explícito si el llamador lo pide. En otro caso consulta `GetCompileTarget`.
3. Lee la regla de destino: un miembro del proyecto o su Makefile se construye como proyecto. Un editor independiente se construye como archivo. Sin editor, un proyecto abierto sigue siendo el destino. Sin ninguno de los dos, la operación termina.
4. Vuelve a `PrepareForCompile`. Para un archivo se guarda el editor y se toma su nombre después de guardar. Para un proyecto se llama a `SaveUnits` y se comprueba si quedan editores del proyecto modificados. Un fallo detiene el recorrido antes de armar la ejecución posterior.
5. Sigue `Compile` o `RebuildAll` en [Compiler.pas](Source/Compiler.pas). De vuelta en la ventana, busca los usos de `fCompSuccessAction`. Si el compilador comunica un fallo se descarta la acción pendiente. El manejador que la consume la copia y la restablece antes de actuar.
6. Para comprobarlo, abre el [ejemplo con cabecera](Manual/examples/header-project/Tutorial.dev), pulsa F11 y comprueba que imprime `Result: 5`. Introduce después un error de sintaxis en la segunda fuente y repite. Debe aparecer el error y no debe abrirse el ejecutable anterior. Para leer la prueba automatizada de pertenencia, busca `File Open recognises a project member` en [integrationtest.lpr](Source/Tests/SafetyTest/integrationtest.lpr).

## Mapa de responsabilidades

| Acción del usuario | Dónde empezar a leer | Qué revisar cuando falla |
|---|---|---|
| Abrir el IDE y elegir idioma | [Programa principal](Source/penguin-cpp.lpr), [preferencias](Source/devCFG.pas), [idiomas](Source/MultiLangSupport.pas) | Selección de carpeta con `-c`, segunda instancia y recuperación de configuración antigua. |
| Usar un menú, una pestaña o un diálogo | [Formulario principal](Source/main.lfm), su unidad Pascal, [adaptaciones Cocoa](Source/MacSupport.pas) | Seguir el evento del recurso hasta su método. Comprobar el estado del control y la disposición en ambos sistemas. |
| Abrir, editar y guardar | [Lista de editores](Source/EditorList.pas), [editor](Source/Editor.pas), [escritura de archivos](Source/FileTransactions.pas) | Cancelar Guardar como o escribir en una carpeta sin permisos. Comparar el texto en memoria y el archivo previo. |
| Abrir un proyecto o crear uno desde una plantilla | [Proyecto](Source/Project.pas), [plantillas](Source/Templates.pas), [diálogo de creación](Source/NewProjectFrm.pas) | Comparar la pertenencia de un archivo abierto desde el árbol y desde Archivo. Revisar rutas relativas al mover un proyecto. |
| Navegar por clases y completar código | [Analizador](Source/VCL/ClassBrowsing/CppParser.pas), preprocesador y tokenizador en la misma carpeta | Seguir una declaración desde la cabecera hasta el símbolo mostrado. Consultar ParserTest y FoldTest. |
| Ejecutar y leer la consola | [Compilador](Source/Compiler.pas), [ejecución](Source/devRun.pas), [plataforma](Source/devPlatform.pas) | Comprobar argumentos, directorio, código de salida y cancelación. |
| Depurar y perfilar | [Control de depuración](Source/Debugger.pas), [GDB](Source/GdbEngine.pas), [LLDB/DAP](Source/DapEngine.pas), [perfilador](Source/ProfileAnalysisFrm.pas), [sus tiempos](Source/ProfileData.pas), [quien los mide](Compat/common/profile/profile.h) | Seguir la parada, la respuesta del motor y el cierre de sesión. Los tiempos son de procesador y medir los alarga: sirven para comparar funciones. |
| Formatear, exportar e imprimir | [Opciones ClangFormat](Source/ClangFormatterOptionsFrm.pas), [exportación](Source/CodeExport.pas), [impresión](Source/EditorPrint.pas), [PDF](Source/PdfPrint.pas) | Distinguir código del usuario, muestra temporal y diagnóstico externo. Revisar destino de salida y cancelación. |
| Compilar para Windows | [Selección del entorno](Source/WindowsGameCore.pas), [preparación](Source/WindowsSetupFrm.pas), [recursos y fuentes](Compat/) | Separar compilador cruzado, prefijo privado y proceso Wine. Verificar qué componente ha fallado antes de reintentar. |
| Actualizar e instalar | [Consulta](Source/UpdateCheckCore.pas), [lanzador](Source/UpdateInstall.pas), [instalador macOS](packaging/install-macos.sh), [workflows](.github/workflows/) | Comprobar versión, canal, recuperación del paquete anterior y publicación APT. |
| Consultar la ayuda | [Manual](Manual/), [generador](packaging/build-manual.py), [validación](packaging/check-manual.py) | Modificar las fuentes de la referencia y regenerar ambas versiones. Comprobar también la copia incluida en el paquete. |

La [revisión técnica](docs/architecture/AUDIT.md) recoge los hallazgos y el alcance. El [índice de unidades](docs/architecture/UNITS.md) permite encontrar los componentes restantes y sus formularios.

Para contrastar lo que has leído con el IDE, sigue la [revisión manual sobre una copia del proyecto](docs/architecture/REVISION-MANUAL.md).


## Herramientas externas cancelables en el desarrollo 0.6.0

[ToolRunner](Source/ToolRunner.pas) presenta un diálogo modal y ejecuta TDevRun en un hilo. El temporizador solo comprueba su finalización. Cancelar solicita la terminación y el trabajador usa StopTree para detener su grupo de procesos. El diálogo permanece vivo hasta recoger al trabajador. Un plazo agotado o una salida truncada devuelve un diagnóstico visible. Los consumidores anteriores de TDevRun conservan la salida y los límites que tenían por defecto.

PrintFrm inyecta este ejecutor en GetPrinters y main lo usa con PrintPDF. El módulo PdfPrint conserva su ejecutor sin interfaz para los consumidores de consola y sus pruebas. ProfileAnalysisFrm usa el mismo diálogo para gprof, nm y c++filt y analiza únicamente una ejecución correcta.

La suite de integración incluye un perfil generado por un programa con siete llamadas y comprueba el recuento desde la ventana del perfilador. La matriz de interfaz y su alcance están en [PENDIENTES.md](PENDIENTES.md).


## Distribución y comprobación de diálogos

[DialogLayout](Source/DialogLayout.pas) concentra el ajuste del espaciado a la fuente y el área desplazable para ventanas que no caben. Los formularios conservan sus eventos y sus datos; los selectores de directorios guardan la categoría anterior antes de cargar la siguiente. Las [instrucciones de la auditoría visual](docs/architecture/GUI-AUDIT.md) explican el inventario, los perfiles y los informes reproducibles.
