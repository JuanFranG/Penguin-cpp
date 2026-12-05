# Revisar Penguin con un proyecto desechable

Usa una copia del [proyecto de ejemplo](../../Manual/examples/header-project/Tutorial.dev). Para aislar preferencias, el ejecutable del IDE admite `-c <carpeta-temporal>`. Anota versión, plataforma y compilador. Haz los fallos deliberados en la copia. Las filas describen resultados esperados para la revisión, no pruebas ya ejecutadas por el lector.

| Recorrido | Acción y fallo que interesa provocar | Qué observar |
|---|---|---|
| Arranque e idiomas | Abrir con preferencias nuevas. Seleccionar español y volver a abrir con la misma carpeta de configuración. | Idioma persistente, menús legibles y ausencia de marcadores de ID. |
| Guardado | Modificar un archivo, cancelar Guardar como y cerrar el proyecto eligiendo cancelar. | Se conserva la pestaña, la ruta original y el texto pendiente. |
| Pertenencia | Abrir calculator.cpp desde Archivo y después desde el árbol. Ejecutar F11 en ambos casos. | Un solo editor del archivo. Ambos .cpp participan y la consola muestra Result: 5. |
| Cabeceras y análisis | Renombrar temporalmente calculator.h en la copia, reconstruir y restaurar el nombre. | Compile Log identifica la cabecera ausente. Al restaurarla la compilación se recupera. Revisar aparte si el navegador de símbolos se actualiza. |
| Fallo tras éxito | Tras una compilación correcta introducir un error de sintaxis y pulsar F11. | El IDE muestra el diagnóstico y no abre otra ejecución del binario anterior. |
| Depurador | Compilar con símbolos, detenerse en return total y observar la variable. Detener la sesión y comenzar otra. | El valor es 5 en la línea indicada. El editor y los controles recuperan su estado al detenerse. |
| Interfaz y formato | Abrir las opciones en una ventana pequeña y cambiar de pestaña. Probar una configuración de formateador inválida en las preferencias temporales. | Los botones siguen siendo accesibles. Un error de la vista previa no reemplaza el código del editor. |
| Impresión | Exportar un documento de varias páginas a un PDF temporal. Abrir el archivo generado. | Saltos de página, márgenes y caracteres correctos. Registrar la impresión física como prueba independiente. |
| Compatibilidad | Abrir un ejemplo de consola con windows.h. Compilar, ejecutar y cambiar el perfil antes de reconstruir. | Anotar qué compilador aparece en el log, qué ejecutable se abre y cómo se presentan los caracteres en cada perfil. |
| Actualización | En una copia de prueba abrir Buscar actualizaciones y cerrar el diálogo. Para probar instalación o recuperación usar una máquina o instalación desechable. | Cerrar la consulta no instala nada. Registrar por separado el canal de la instalación, versión anterior y versión resultante. |

Para cada anomalía guardar la secuencia más corta que la reproduce, resultado esperado y observado, mensaje exacto y punto de entrada del código. Si solo se leyó el código, marcar la fila como «lectura». Marcar «reproducido» únicamente después de observarlo.
