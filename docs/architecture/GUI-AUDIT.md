# Revisión de ventanas

La auditoría ejecuta los formularios reales de Lazarus con Cocoa y Qt5. No sustituye los widgets por simulaciones. `GuiAudit.pas` contiene el inventario explícito de 33 clases: incluye las ventanas de proyectos, las opciones, el perfilador, CPU, procesos, autocompletado y el editor de atajos. Recorre las pestañas y los selectores de categorías del compilador y de directorios, además del selector de operación de búsqueda.

La ventana principal, la configuración Windows, su preparación, el actualizador y el progreso de herramientas tienen recorridos propios en `integrationtest.lpr`. Estos últimos prueban estados de error, cancelación y recuperación. El módulo de datos no es una ventana; el frame del compilador se verifica dentro de sus dos formularios consumidores.

## Reproducir

Desde la raíz, con Lazarus y Free Pascal configurados:

```sh
WS=cocoa PENGUIN_GUI_AUDIT=1 PENGUIN_GUI_AUDIT_ALL_LANGUAGES=1 \
  sh Source/Tests/SafetyTest/integration.sh

xvfb-run -a -s '-screen 0 1600x1000x24' env WS=qt5 \
  PENGUIN_GUI_AUDIT=1 PENGUIN_GUI_AUDIT_ALL_LANGUAGES=1 \
  sh Source/Tests/SafetyTest/integration.sh
```

El recorrido completo combina los 32 catálogos con los temas claro y oscuro y fuentes de 10 y 14 puntos. Para repetir los cuatro perfiles ingleses en un área de trabajo de 1024 × 768, omitir `PENGUIN_GUI_AUDIT_ALL_LANGUAGES` y añadir `PENGUIN_GUI_AUDIT_SMALL_SCREEN=1`. La regresión `DialogViewportTest` comprueba además que el botón de aceptación es accesible con desplazamiento en 640 × 480 y que reabrir no acumula escalados.

`build/screenshots/audit/views.tsv` identifica cada vista y sus dimensiones; `issues.tsv` registra controles fuera de su contenedor, solapamientos y excepciones al abrir o navegar. Una incidencia hace fallar la ejecución. `PENGUIN_GUI_AUDIT_REPORT_ONLY=1` sirve para una exploración que conserve todos los diagnósticos sin ese fallo final.

Para obtener capturas, añadir `PENGUIN_GUI_AUDIT_IMAGES=1`. En Cocoa se necesita además `PENGUIN_NATIVE_CAPTURE=1` y permiso de captura de pantalla: `GetFormImage` no dibuja todos los controles nativos. `PENGUIN_GUI_AUDIT_BASELINE=1` selecciona únicamente el perfil claro de 10 puntos; `PENGUIN_GUI_AUDIT_FORMS=TNewProjectForm,TEditorOptForm` permite repetir un subconjunto.

## Responsabilidades del diseño

`DialogLayout.pas` ajusta el espaciado después de crear los controles nativos y conserva el `OnShow` del formulario. Recuerda idioma y tamaño para evitar escalados acumulados al reabrir. Los formularios con distribución medida propia, como Nuevo proyecto, búsqueda y ClangFormat, conservan su cálculo específico.

Si un diálogo no cabe, `FitDialogToWorkArea` conserva su contenido en un panel dentro de un área desplazable; reduce la ventana, sin reducir los controles ni ocultar sus botones. Las opciones de directorios comparten una distribución que mide los textos y distribuye sus botones en filas.

En Cocoa, cada ventana de prueba tiene su propio bloque de objetos temporales nativos. Esto permite recorrer miles de vistas dentro del mismo evento de Lazarus sin acumular esos temporales hasta el final de la matriz.

Desde la 0.6.4 se comprueban también los controles que se tocan, los bordes que casi coinciden y los botones con solo un dibujo y sin viñeta. `PENGUIN_GUI_AUDIT_FLAT=1` repite el recorrido con los iconos planos y `PENGUIN_GUI_AUDIT_LANGUAGES=Spanish.lng` elige idiomas. El tamaño de la ventana principal (1900, 1280 y 900 puntos) se comprueba en `classroom.inc`.

La geometría automática comprueba un alcance finito y reproducible; no certifica la calidad de cada traducción, todos los valores posibles de DPI o cualquier resolución. Una captura generada tampoco equivale a una captura inspeccionada. Los resultados finales y los límites del entorno se registran en `AUDIT.md` y `PENDIENTES.md`.

## Publicación de la CI en 0.6.0

Los pasos de geometría preparados durante esta auditoría se publicaron y aprobaron en [Cocoa](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996119490) y [Linux/Qt5](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996119477) sobre la etiqueta v0.6.0. La matriz extensa de 32 idiomas conserva su evidencia local; el resultado de CI no amplía ese alcance a otras fuentes o resoluciones. Véase [QA 0.6.0](../../packaging/QA-0.6.0.md).
