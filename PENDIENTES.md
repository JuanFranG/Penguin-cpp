# Seguimiento de Penguin cpp

Última revisión: 2026-12-25. La última publicada es la 0.6.4 (estándar de C++, funciones de siempre nativas, modo clase, plantillas de Windows y aspecto coherente); su evidencia está en [QA 0.6.4](packaging/QA-0.6.4.md). Antes, la 0.6.3 (`graphics.h` nativo, destino por programa y motor nuevo en macOS); su evidencia está en [QA 0.6.3](packaging/QA-0.6.3.md). La anterior es la 0.6.2, en [QA 0.6.2](packaging/QA-0.6.2.md). Antes, la 0.6.1, en [QA 0.6.1](packaging/QA-0.6.1.md). La 0.6.0 sigue documentada abajo; su etiqueta v0.6.0 corresponde al commit 5de57198d9f0db5a88d1b9be9a3d17182ead931a. La anterior 0.5.8 QoL queda conservada en el historial.

## Plan de la 0.6.4 — 2026-12-24 (publicada)

Petición del usuario: bloques 1, 2, 4 y 5 del [plan de la 0.7.0](docs/PLAN-0.7.0.md) como 0.6.4, sobre la 0.6.3 publicada. El resto lo decidirá con programas hechos en clase. Durante el trabajo pidió además: separar bien las listas de la barra, viñetas que digan para qué sirve cada una, la misma revisión en todas las ventanas e iconos sin mezclar, con los de color por defecto.

| Bloque | Estado | Evidencia / qué falta |
|---|---|---|
| 1. Selector de C++ | Hecho, publicado en la 0.6.4 | Lista en la barra con C++11 a C++23; cada compilador responde qué acepta (`AcceptsCppStandard`). C++17 por defecto en los tres. En un proyecto se guarda en el `.dev`, en la posición que ya usaba Embarcadero; C++23 va al final. Un `-std=` escrito a mano gana y se muestra. Los `.c` ya no reciben la opción de C++. Falta: el autocompletado sigue leyendo como C++11. |
| 2. Funciones de siempre nativas | Hecho, publicado en la 0.6.4 | `Compat/common/include/penguin/classic.h`, solo si el programa las llama y no las define. En C y C++, proyectos y exportación. ASan/UBSan en C90, C17, C++98 y C++17. **Corrección al plan:** `bits/stdc++.h` ya funcionaba dentro de Penguin en macOS y en el destino Windows; se midió con el compilador suelto. Se completó con las cabeceras que faltaban. |
| 4. Plantillas de Windows | Hecho, publicado en la 0.6.4 | `WinApp`, `WinAnim`, `FileEditor` y `MDIEditor`, en C y en C++, con LLVM en macOS y GCC en Linux. Las cuatro abren su ventana en el Wine de Penguin. La de `WinApp` salía vacía en Linux por las mayúsculas de un nombre: corregido. Nacen con destino Windows. Rediseñadas el 2026-12-25: estilos visuales, Segoe UI, alta resolución, UTF-8 y pestañas en lugar de ventanas interiores. |
| 5. Modo clase | Hecho, publicado en la 0.6.4 | Editor a 22, mensajes a 16 y consola a 22; vuelve al tamaño exacto y no se guarda. En macOS hubo que dar la letra a las tablas (`SetListLetters`): el LCL no lo hace. Terminal cambia solo esa ventana, no el perfil. Falta: verlo una persona en las terminales de Linux. |
| Barras y ventanas | Hecho, publicado en la 0.6.4 | `GuiAudit` mide también controles que se tocan, bordes casi alineados y botones sin viñeta: 744 vistas en macOS (español e inglés, claro y oscuro, letra 10 y 14) y 752 en Linux, sin incidencias. Las listas de macOS se dibujaban 3 puntos más anchas que los campos. |
| Iconos | Hecho, publicado en la 0.6.4 | Dos conjuntos completos, de color (por defecto) y planos, desde las mismas listas: ninguna ventana puede mezclarlos. Se eligen en Appearance. Dibujados para el de color: carpeta, globo, pelota y las dos A. Se retiran `ImageTheme.pas` y las colecciones Gnome y Blue, que nadie podía elegir. |
| Linux como macOS | Hecho, publicado en la 0.6.4 | Hoja de estilo de Qt5 y paleta neutra en `PenguinTheme`; las marcas están en `Icons/controls`. Si faltan, quedan las de Qt. Comprobado con capturas en X11 virtual (Docker). Falta: verlo en el Linux Mint real. |
| Tamaños de ventana | Hecho, publicado en la 0.6.4 | El usuario vio, con la ventana grande, las tiras de pestañas de macOS cortadas a la mitad: solo se recolocaban cuando el IDE estaba libre. Ahora siguen a sus páginas (`TPageTabStrip.FollowPages`). La bienvenida de macOS (`WelcomeTiles`, con desplazamiento) sirve también en Linux. Prueba a 1900, 1280 y 900 puntos en los dos sistemas. |
| Instalación nueva | Corregido | El usuario vio «Cannot find the C++ compiler "/usr/bin/g++"». Un método nuevo, `CppCompiler`, tapaba a un parámetro con el mismo nombre dentro de un `with`. Renombrado a `CppCompilerPath`, con prueba. |
| Documentos | Hecho, publicado en la 0.6.4 | README, AGENTS, ARCHITECTURE, SECURITY, ROADMAP, Compat y empaquetado al día. `llms.txt` en la web para asistentes de IA; `check-site.py` vigila su versión. |
| Lista de funciones | Hecho, publicado en la 0.6.4 | Fallo heredado de Dev-C++: solo miraba archivos de proyectos, y con uno suelto quedaba vacía. Ahora tiene las clases y funciones del archivo en vista, cambia con la pestaña y dice qué es. |
| Textos en español | Hecho, publicado en la 0.6.4 | Más de 80 en inglés o equivocados, en las tres variantes. Los nombres y descripciones de las plantillas siguen en inglés. |
| Publicación | Hecha | 2026-12-25: `.deb`, APT, `.pkg`, `.dmg` nativo y completo, capturas y web. Falta lo que solo puede probar una persona. |

**Pruebas del 2026-12-25, con el código final:** macOS con programas Windows, 916; Linux ARM64 en Docker sin emular, 673 (sin programas Windows); Linux x64 emulado con LLVM, 833. Con GCC, 611 sin `ClassroomTests`: el emulador se atascó tres veces en el `fork` de esa parte, que sí pasó con LLVM y sin emular. Nativos, 202 de 202. Formularios, 9248 sin problemas. En una pasada con la máquina cargada falló el tiempo de «dormir» del perfil (0,1000 s, el límite es 0,1); a solas pasó.

## Plan de la 0.6.3 — 2026-12-24 (publicada)

Petición del usuario: `graphics.h`, `conio.h` y `system()` nativos, elegir el destino (macOS, Windows o Linux) al empezar un programa, recursos `.rc`, `conio` de Borland, depurador y perfil. Plan por bloques en [docs/PLAN-0.6.3.md](docs/PLAN-0.6.3.md). Comprobado: ventana SDL3 sobre Metal con el `main` del alumno en otro hilo, y `windres` del compilador incluido. Decidido: Exportar para otro equipo desde File → Export. Incluido el bloque 8 (Adjuntar).

| Bloque | Estado | Evidencia / qué falta |
|---|---|---|
| 1. Elegir el destino | Hecho, publicado en la 0.6.3 | Pregunta «¿Para qué equipo es este programa?» al abrir, crear o compilar; selector junto al compilador; destino guardado en el `.dev` o en las preferencias, por archivo. Los proyectos con un modo ya fijado no la reciben. La respuesta general vale solo hasta cerrar Penguin; la de cada programa sí se recuerda. Integración: 498 comprobaciones en Cocoa con el entorno Windows y 389 en Qt5 (Docker) sin él; detector y memoria de destinos, 74, sin fugas. Visto en la app real de macOS en español. Falta la prueba de una persona y las capturas de la documentación. |
| 2. `system()` y `conio.h` nativos | Hecho, publicado en la 0.6.3 | `Compat/native`: `conio.h`, las 30 funciones de Borland en `conio2.h` y `system()` con pause, cls, color, title y chcp. Se enlaza solo si el programa lo usa, en archivos sueltos y proyectos. 76 comprobaciones en un terminal simulado, iguales en macOS (Clang, también con ASan y UBSan) y en Linux x64 (GCC, Docker). El modo Windows repite sus 61 de conio y system tras compartir `cscanf`. Integración: 505 en Cocoa con el entorno Windows, 398 sin él, y sin fallos en Qt5 (Docker). El DEB se construye, pasa lintian y un programa enlaza con la biblioteca que lleva. Visto en Terminal real: colores, menú, título cambiado y cierre al detener. Falta pulsar teclas reales en Terminal y en un Linux físico, y F11 desde la app a mano. |
| 3. `graphics.h` nativo | Hecho, publicado en la 0.6.3 | Las 114 funciones en macOS y Linux, sin Wine. El dibujo es común con Windows (`bgi.h`); la ventana usa SDL3 (Metal o X11) y el texto FreeType con Liberation, todo dentro del programa. Los 96 casos de Windows pasan sin cambios en los tres sistemas; con los propios del nativo, 120 en macOS (simulado, ventanas reales en Metal, y con ASan y UBSan) y 120 en Linux x64 simulado (Docker). Con X11 virtual, 118: falta la barra de título porque ese servidor no tiene gestor de ventanas. `leaks`: 0. El depurador para en `main` y en funciones de dibujo. Integración: 513 en Cocoa con el entorno Windows, 406 sin él, y sin fallos en Qt5. App y DEB construidos, y un programa compilado con lo que llevan. Falta: verlo una persona, Linux físico y Wayland, `printimage` y los diálogos de archivo. |
| 4. IDE, instaladores y exportar | Hecho, publicado en la 0.6.3 | File → Export → «Para otro equipo…» (`ProgramExport`, `ProgramExportFrm`): `.zip` con fuentes, cabeceras, datos elegidos, partes de Penguin, Makefile, guía y, si se puede, el programa. Avisa de `windows.h`, de mayúsculas distintas y de archivos fuera de la carpeta; no deja rutas del equipo. Perfil también al cerrar la ventana con el botón, en los tres sistemas. Los `.zip` compilan en macOS sin descargar nada y en un Ubuntu 24.04 ARM64 limpio (Docker) solo con su guía; el `.exe` del `.zip` funciona en Wine. Integración: 536 en Cocoa con el entorno Windows, 429 sin él y 424 en Qt5 (Docker). Nativo: 200 comprobaciones en macOS y 200 en Linux x64. Falta: un Mac limpio, un Windows real, Fedora y otras distribuciones. |
| 5. `conio` de Borland en Windows | Hecho, publicado en la 0.6.3 | Las 15 funciones que faltaban en `conio2.h`; ya están las 30. `cputs`, `cprintf` y `putch` respetan `window()`. El mismo programa (`screen.cpp`) y los mismos resultados esperados sirven para Windows y nativo: 21 comprobaciones con LLVM en el Wine de Penguin (macOS), y las mismas con GCC en Linux x64 (Docker) con el Wine 11.0 que instala Penguin. `conio.h` sigue sin definir `gotoxy` ni colores. Integración: 536 en Cocoa con el entorno Windows. Consola nativa: 78. Falta: un Windows real. El primer intento usó el Wine 9.0 de Ubuntu, que Penguin no usa: ahí falla `conio.kbhit_after_key`; con el 11.0 pasa. |
| 6. Recursos `.rc` | Hecho, publicado en la 0.6.3 | Los proyectos Windows compilan sus `.rc` y `.res`, el icono, la versión y los estilos visuales con `windres`, y solo se rehace lo que cambia. Pestaña nueva «Programa Windows» en las opciones del proyecto. Los errores salen en Compiler con su archivo y línea. Exportar para Windows los incluye; macOS y Linux, no. Ejemplo `Manual/examples/windows-resources`, manejado desde otro programa: menú, diálogo con tildes, icono y salida. Mismas pruebas con LLVM en macOS y con GCC y Wine 11.0 en Linux x64 (Docker, Qt5), donde salieron cuatro fallos ya corregidos. Lo exportado se construye también con GCC. Integración: 571 en Cocoa con el entorno Windows y 427 sin él (dos comprobaban el rechazo antiguo); 418 en Qt5, sin las de `graphics.h`, cuya biblioteca no se construyó esta vez. Flujo de trabajo repetido sin fallos. Falta: verlo una persona, un Windows real y el Explorador. |
| 7. Perfil con tiempos | Hecho, publicado en la 0.6.3 | Tiempo propio, total y llamadas de cada función en programas Windows (LLVM y ahora también GCC) y nativos de macOS, con la misma tabla. Los mide `Compat/common/profile/profile.h`, que se enlaza solo al perfilar; `ProfileData` los lee. La función lenta conocida sale primera; dos hilos, la recursión, las excepciones y una pausa no falsean la suma; el tiempo de la biblioteca de C++ y de las piezas internas de `graphics.h` va a la función que las usa. Integración: 588 en Cocoa con el entorno Windows (LLVM y su Wine) y 549 en Qt5 con GCC y Wine 11.0 en Linux x64 (Docker), sin las de `graphics.h` nativo ni el depurador, que ahí no hay. Flujo de trabajo repetido sin fallos. Sin errores con ASan, UBSan ni TSan en macOS. Falta: verlo una persona y un Windows real. |
| 8. Depurar un programa Windows ya abierto | Hecho, publicado en la 0.6.3 | «Adjuntar a proceso» para el programa Windows que Penguin lanzó con Ejecutar, compilado con `-g3` y LLVM. Para donde está, enseña línea y variables, permite avanzar, seguir, soltar y volver a adjuntar. Un hilo que espera dentro de Windows se enseña en la línea que lo llamó, también con Pausa. Clave nueva en cada ejecución: sin ella el programa no hace caso. Probado en macOS y en Linux amd64 con núcleo propio (máquina virtual). Falta: verlo una persona, F10 y F11 en consola real y un Windows real. |
| 9. Revisión y publicación | Hecho, publicado en la 0.6.3 | Motor MetalSharp Wine 17.0 y macOS 27, fuentes reunidas, documentación, capturas, notas, web y Actions. Pruebas finales en [QA 0.6.3](packaging/QA-0.6.3.md): todas pasan en macOS y Linux. Publicada el 2026-12-24. Falta lo que solo puede probar una persona. |

**Límites del perfil:** medir alarga el programa; en el peor caso probado (fibonacci recursivo, 78 millones de llamadas) pasó de 0,14 a 2,7 s en macOS. Se pierden los tiempos si el programa se detiene desde el IDE o termina con `_exit` o `ExitProcess`. Los programas nativos de Linux siguen con `gprof`. Los tiempos anteriores al programa compilado ya no se muestran: se vuelve a ejecutar.

**Pruebas de Linux y macOS repetidas enteras el 2026-12-24, a petición del usuario.** En los bloques 6 y 7 faltaban en Linux la biblioteca gráfica y el depurador. Al hacerlas aparecieron fallos que no eran de esos bloques; salvo el último, están en la 0.6.2 publicada:

| Fallo | Causa y arreglo |
|---|---|
| El IDE podía cerrarse al compilar si un archivo abierto acababa de cambiar fuera | `devFileMonitor` entregaba el aviso pendiente mientras destruía su hilo, y lo destruía dos veces. Se reproducía siempre con la prueba nueva; ya no. Explica también, probablemente, una espera infinita al compilar vista una vez en Linux. |
| Con GCC, compilar un programa Windows con `-g3` no enlazaba | `-lws2_32` iba antes del servidor de depuración, y GNU `ld` solo mira hacia atrás. |
| El completado seguía con las cabeceras de Windows antiguas al cambiar solo la carpeta de datos | Se comparaba el compilador, no la carpeta. |
| En Linux, el perfil de un programa nativo lento salía vacío | El IDE buscaba `Ts/call`, que `gprof` solo escribe si no hubo tiempo medible. Las pruebas usaban un programa que no tardaba nada. |
| El IDE podía caerse al salir | `CppPreprocessor` consultaba definiciones ya liberadas. Heredado de Dev-C++. |
| Un proyecto sin opciones guardadas no podía activar la depuración ni el perfil | `SetCompilerOption` no hacía nada si la lista era corta. Afectaba al ejemplo `Recursos.dev`. |
| `installuserfont` en la matriz de Linux | No es del código: el Linux de pruebas tenía instalado el paquete 0.5.6, sin las letras Liberation. El usuario pidió probar sobre la versión actual: se construyó el `.deb` con este árbol, se instaló en su lugar y se repitió todo. |

Resultados finales, con el `.deb` de este árbol instalado en Linux (se llama 0.6.2 hasta que se cambie el número al publicar):

| Prueba | macOS | Linux amd64 |
|---|---|---|
| Integración del IDE | 650 | LLVM: 576; GCC: 568 (Docker) |
| Depurar con F5, adjuntar y menú | Incluido arriba | F5, el menú y parar un bucle en su línea: pasan. Avanzar, soltar y volver a adjuntar: sin terminar |
| Matriz de programas Windows | 21 de 21 casos | LLVM 21 de 21; GCC 21 de 21 |
| `conio.h`, `system()` y `graphics.h` nativos | 202 de 202 | 202 de 202 |
| Flujo de trabajo | Sin fallos | Sin terminar; `gdb` nativo, sí |

La matriz con GCC agotó una vez el tiempo en `system_cmd` con tres baterías a la vez; sola, 3 de 3. `PENGUIN_TEST_SLOW=1` amplía los límites en un equipo emulado y `PENGUIN_TEST_NO_DEBUGGER=1` omite el depurador en Docker.

**Cerrado el 2026-12-24 con el `.deb` 0.6.3 y en un Linux con núcleo propio.** Era lo pendiente para el final del bloque 9:

1. La prueba completa de adjuntar (`PENGUIN_ATTACH_ONLY=1`): 224 comprobaciones, 0 fallos.
2. El flujo de trabajo de principio a fin: 10 etapas, 0 fallos.

**Explicado en la 0.6.4:** una pasada de integración con GCC en Docker se quedó parada una vez al ejecutar un programa nativo. Con la prueba corta se repite 3 de cada 9 veces en el Linux x64 emulado (Rosetta) y ninguna en 41 en Linux ARM64 sin emular: es del emulador, no de Penguin. Las pruebas nativas de Linux pasan a hacerse sin emulación.

**Depurar en Docker con Rosetta no es posible:** toda excepción de procesador (`int3`, puntero nulo) corta el programa en ese Wine, también sin código de Penguin. Hay que usar la máquina virtual con núcleo propio.

**Cierre inesperado del IDE en macOS, corregido el 2026-12-24.** Lazarus 3.8 deja para después el ajuste de tamaño de una ventana y no lo cancela si se destruye antes; usaba memoria ya liberada. Fallaba siempre con un cierre inmediato. `MacSupport` lo cancela; la prueba corta del perfil lo vigila. Probablemente también está en la 0.6.2.

**FPC 3.2.2 (Linux):** `for S in ['texto', Funcion + 'x']` lee memoria ya liberada; el 3.2.4 de macOS no. No usarlo con valores calculados.

**Límites de los recursos:** «Incrementar el número de compilación» se guarda en el `.dev`, pero no se aplica (nunca se aplicó en Penguin). Un `.rc` suelto necesita un proyecto. Con GCC, un texto ancho con tildes dentro de `RCDATA` sale mal por un defecto de `windres`; en menús, diálogos y tablas de texto sale bien. Los iconos con PNG pequeños, que Lazarus no sabía leer, ya se ven en las opciones.

**Corregido el 2026-12-24:** el aviso «cambió en el disco» espera a que se cierre la pregunta abierta y sale una sola vez por archivo. Los botones y títulos de los mensajes siguen el idioma del IDE (español e inglés).

**Motor de Windows en macOS: cambiado a MetalSharp Wine 17.0 (2026-12-24).** Wine 12.0-rc1 con FEX, sin Rosetta. macOS 27 pasa a ser el mínimo de la app; los programas que se exportan siguen sirviendo desde macOS 26.

| Punto | Decisión o resultado |
|---|---|
| Qué se quita | Lo propietario de Microsoft y Apple y la caché de D3DMetal, Mono, Gecko y WebView2, el motor Linux para juegos con antitrampas y la realidad virtual. Lista en `packaging/prepare-windows-runtime.py` |
| Qué se mantiene, por decisión del usuario | DXVK, VKD3D-Proton, Zink, KosmicKrisp y OpenCL (MetalCL). Probados uno a uno con un programa que dibuja o calcula y comprueba el resultado; también al elegirlos con `launch.env` ([cómo](Compat/WINDOWS-MODE.md#graphics-and-gpu-routes-macos)) |
| Límite encontrado | Zink y KosmicKrisp a la vez dibujan en negro. Es del motor y los dos están apagados por defecto |
| Corregido en Penguin | Fijaba siempre el controlador Vulkan de MoltenVK, y KosmicKrisp no se podía elegir. El motor ya lo hace solo |
| Fuentes y licencias | 93 entradas y 548 avisos, 835 MB: `Penguin-cpp-0.6.3-COMPAT-SOURCES.tar.gz`. Subido a la release v0.6.3. Revisión en [REDISTRIBUTION.md](Compat/REDISTRIBUTION.md) |
| Publicación | «Complete macOS release» prepara el motor desde su archivo original con huella fija; ya no usa el del paquete 0.5.0 ni restaura firmas. GitHub no tiene una máquina llamada macos-27: la imagen `xcode-27` es macOS 27.0.1. Probado en Actions |

Evaluación previa:

| Punto | 6.5 (hasta 0.6.2) | 17.0 |
|---|---|---|
| Matriz completa | Pasa | Pasa: 21 casos, 270 comprobaciones |
| Integración del IDE con el entorno Windows, con depurar y perfilar | 536 | 536 |
| Velocidad de cálculo y arranque medio | 30 ms por arranque | Igual; el primer arranque baja de 0,7 a 0,3 s |
| Tamaño sin las partes que no se reparten | 2,7 GB | 1,5 GB |
| macOS mínimo según su README | 15 | 27 (desde la 16.0). El usuario acepta pasar de 26 a 27 |
| Entorno creado con la 6.5 | — | Se actualiza solo la primera vez, unos 19 s |

El controlador de impresión sigue necesitando el arreglo de Penguin.

**Fallos encontrados en el bloque 9 y corregidos:**

| Fallo | Causa y arreglo |
|---|---|
| «Nueva plantilla» daba «Bitmap with unknown compression» | Lo vio el usuario mientras se hacían las capturas. Lazarus no lee iconos con PNG en sus tamaños pequeños; el bloque 6 solo lo arregló en las opciones del proyecto. `LoadIconFile` está ahora en `IconFrm` y la usan todas las ventanas. Un icono que falta ya no impide abrir la plantilla. Prueba nueva: falla con el código anterior. |
| El flujo que publica el `.deb` no instalaba las cabeceras de X11 que ahora necesita `graphics.h` nativo | Añadidas en `release.yml`; el paquete se publicó bien. |

**Fallos encontrados por el flujo de trabajo y corregidos el 2026-12-24.** Los cuatro están en la 0.6.2 publicada:

| Fallo | Causa y arreglo |
|---|---|
| Un proyecto para Windows no compilaba si su carpeta tenía espacios | El Makefile usaba `$(MAKEFILE_LIST)`, que `make` parte por los espacios. Ahora usa su propio nombre. |
| Una carpeta de cabeceras o bibliotecas con espacios se perdía al reabrir el proyecto | Las listas se leían separando también por espacios. |
| `printimage` no imprimía en modo Windows de macOS, y no avisaba | Wine instala su controlador solo para ARM64 y los programas x64 no lo encontraban. Penguin lo copia a su sitio y la función devuelve un error si falla. |
| Los proyectos con `-lbgi` y otras bibliotecas de WinBGIm no enlazaban | Penguin las omite: no hacen falta. |

**Flujo de trabajo** (`Source/Tests/WorkflowTest/run.sh`): 36 comprobaciones en 10 etapas en macOS, con el entorno Windows y un Ubuntu limpio. El dibujo del proyecto es idéntico, byte a byte, en los tres sistemas. Las ventanas gráficas son simuladas y las órdenes se dan desde la prueba, no con el ratón.

**Borrado el 2026-12-24, con permiso del usuario:** el ensayo antiguo de `graphics.h` (`Compat/native/build.py`, `src/compat.cpp` y sus pruebas). Sigue en el historial de git.

## Documentación y revisión visual de la 0.6.2 — 2026-12-24

Petición del usuario: arreglar el cuadro negro de Buscar actualizaciones, separar la ayuda sin conexión (solo texto) de la web (con imágenes), crear una sección de documentación tipo tutorial con capturas de macOS y aprovechar el recorrido para encontrar errores.

| Punto | Estado | Evidencia / qué falta |
|---|---|---|
| Cuadros negros y texto casi invisible | Corregido | Con macOS oscuro y el IDE claro, `ColorToRGB` devolvía los colores oscuros. `SetDarkAppearance` fija también la apariencia actual. Afectaba a todos los campos de texto. Prueba de integración nueva; visto antes y después en 46 capturas. |
| Botones pegados o de 16 puntos en macOS | Corregido | El LCL suma márgenes medidos en Mac OS X 10.6. `MacSupport` los pone a cero. |
| Terminal abierta después de Detener | Corregido | El usuario vio «return value 1 … zsh: killed» y la ventana parada. El guion moría sin cerrar su ventana y el código era el del corte. Probado en Terminal real (en la pausa, en marcha y con un programa que ignora TERM) y con prueba automática. No se supo qué programa era ni si hubo otra causa para los 31 segundos. |
| Error al salir tras usar Clases | Corregido | `ClassBrowser` guardaba un lienzo propio y lo liberaba después de su ventana. Dibuja con el del árbol. |
| Fuga de memoria en chino, japonés y coreano | Corregido | `LConvEncoding` (Lazarus 3.8) pierde unos 40 KB por carácter: 158–273 MB por cada lectura completa de los textos. También cortaba 19 textos japoneses. Se usa `iconv` del sistema; prueba de integración nueva. |
| Fugas en el resto del IDE | Revisado | Sesión con `heaptrc`: proyecto, compilación, clases, puntos de parada, opciones y cambio de tema. De 15 millones de reservas quedan los bloques que se liberan al cerrar cada cuadro, que la herramienta de captura no cierra, y unas pocas fuentes de Cocoa. |
| Otros solapes | Corregido | Ir a línea, Añadir tarea, Lista de tareas, Propiedades, Atajos, registro de compilación, Clases, × de pestañas en oscuro. |
| Español | Corregido | Tildes en las sugerencias del día, «Posición de las pestañas», «Apariencia» y botones de Formato. El manual abre en español. |
| Ayuda sin conexión | Hecho | Los paquetes llevan el manual sin imágenes, 0,4 MB en lugar de 27. `check-manual.py` comprueba que no quede ninguna y que los enlaces funcionen. |
| Documentación web | Hecho | 12 capítulos en español e inglés en `packaging/guide/`. 26 páginas revisadas en escritorio y a 375 px: sin desbordes ni imágenes rotas. |
| Capturas | Rehechas | 0.6.2 en macOS, reproducibles con `Source/Tools/ManualCapture`. Rutas de prueba; sin datos personales. |

**Queda pendiente:** el estilo de los botones Debug y Stop Execution del panel de depuración, distinto del de sus vecinos; capturas de la interfaz de Linux.

## Preparación de la 0.6.2 — 2026-12-24 (publicada ese mismo día)

Reúne los cambios locales del 2026-12-22, detallados más abajo, y cierra lo que quedaba de la 0.6.1.

| Punto | Estado | Evidencia / qué falta |
|---|---|---|
| `cscanf` | Hecho | Wine aborta en `__conio_common_vcscanf`; `conio.h` lee ahora la consola. `conio_scan` 9/9 en macOS y Linux, con LLVM y GCC. `_cscanf_l` y las variantes `_s` siguen llegando a Wine. |
| `conio.h` y `conio2.h` con GCC MinGW-w64 | Hecho | Los casos compilan con GCC. La integración Qt5 completa pasaba 443/443 el 2026-12-23, antes de añadir el depurador; la comprobación del locale UTF-8 se limita a UCRT, porque MSVCRT no lo tiene. |
| `pause` en cualquier orden | Hecho | Causa hallada: `conhost --unix` no procesa las teclas mientras un programa solo espera. Un hilo del objeto de consola consulta la entrada cada 30 ms y el `pause` de `cmd` funciona en órdenes compuestas, `if`, `for` y `.bat`. Sustituye al `pause` propio y a las opciones `--wrap`. `system_cmd` 20/20. |
| `graphics.h` completo | Hecho | Las 114 funciones; tres solo devuelven error (controladores y archivos de letras de DOS) y el compilador avisa a quien las usa. 96 comprobaciones en macOS y Linux. Sin probar: `printimage` y los cuadros de elegir archivo. Ejemplo `rebote.cpp` visto en la app real de macOS. |
| Depurar programas Windows | Hecho | `Compat/windows/debug-server.c` atiende a LLDB desde dentro del programa; `winedbg` no arrancaba programas x64 en Apple Silicon. Comprobado en la app real de macOS (parada, pila, registros, ventana CPU, código de salida) y por integración en Linux. No permite adjuntarse ni funciona con GCC. |
| Aviso al depurar o perfilar con GCC | Hecho | «Llévame allí» abre Compatibilidad con Windows; al elegir el entorno incluido y guardar, recompila con LLVM y sigue. «Seguir con GCC» no cambia nada y muestra el error. Traducido al español y al inglés; los demás idiomas lo muestran en inglés. Aviso visto en Cocoa y Qt5. Los dos caminos tienen prueba de integración; el primero se siguió en la app real de macOS. El botón «Usar entorno incluido» aparece ahora también en Linux. |
| Perfilar programas Windows | Hecho | Contadores de Clang y `llvm-profdata`: llamadas por función, sin tiempos. La ventana de análisis no se ha revisado visualmente con un programa Windows. |
| Autocompletado con cabeceras Windows | Hecho | El analizador usa las cabeceras y macros del compilador Windows; `windows.h` tarda alrededor de un segundo la primera vez. |
| Autocompletado nativo incompleto | Corregido | Las carpetas con barra final formaban `//`, que el analizador tomaba por un comentario: se perdían las funciones declaradas en las cabeceras del sistema. |
| Detener un programa que acaba de terminar | Corregido | `TdevExecutor.Reset` borraba el aviso que el otro hilo iba a usar; el IDE podía cerrarse. |
| Modo Automático con condicionales | Hecho | `windows.h` dentro de `#ifdef _WIN32` ya no envía a Windows un programa portable. Un `#error` en la rama del sistema anfitrión sí lo envía. Las condiciones que no preguntan por el sistema cuentan como activas. Un programa que use funciones de Windows fuera de ese `#ifdef` hay que fijarlo en modo Windows. |
| Modo Automático con `system("pause")` y `system("cls")` sin cabeceras Windows | Hecho | Elige Windows si hay compilador y motor configurados; si no, sigue en nativo. Detector: 53 comprobaciones en macOS. |
| `<WinSock2.h>`, `<WINDOWS.H>`, `<Graphics.h>`… en Linux | Hecho en el `.deb` | Se generan al construir el paquete, porque un disco de macOS no admite nombres que solo difieran en mayúsculas. Al compilar desde las fuentes siguen faltando. |
| DEB real | Construido e instalado en Docker amd64 | Actualiza la 0.5.6 instalada. Un programa con esas cabeceras, Arial y Liberation funciona. `lintian` sin errores. |
| PKG completo real | Construido en local, no instalado | Con el motor de la app 0.5.6 y las firmas originales restauradas. Rehecho el 2026-12-24 con el código final. Extraído, la firma ad hoc es válida y los casos pasan con su compilador y su motor. |
| `winsock` en Linux emulado | Aclarado | En Docker con Rosetta, 6 cortes en 16 repeticiones, con `ThreadContextSignals.cpp:414 rt_sigreturn`. En una máquina virtual con núcleo Linux amd64 (QEMU), 12 de 12 correctas: el corte es del emulador de Docker. |
| Un arranque de Wine parado en Linux emulado | Observado una vez | En una pasada con cinco tandas a la vez, `console` y `conio` agotaron el tiempo sin llegar a arrancar. La matriz repetida sola pasó entera. |

**Queda pendiente:**

- Que una persona pruebe `pause` con una tecla real en la Terminal de macOS, y todo lo anterior en Linux Mint físico.
- Enviar a Wine el [informe](Compat/upstream/WINE-BUGS.md): requiere una cuenta en su Bugzilla.
- ~~Publicar: Actions no ha ejecutado los pasos nuevos.~~ Hecho el 2026-12-24: todos los pasos pasan en Actions y la 0.6.2 está publicada.
- Adjuntarse a un programa Windows en marcha, y depurarlo si se compila con GCC MinGW-w64.
- `printimage` con una impresora.

## Entrega 0.6.1 — 2026-12-12

Petición del usuario: publicar como 0.6.1 el arreglo de `system("pause")`, `conio2.h`, las bibliotecas por defecto, la propiedad de procesos y la matriz, con una página aparte sobre la compatibilidad Windows (capturas reales y `.cpp` descargables de los ejemplos básicos, Pong, Tetris con sus shaders y el Snake de terminal).

| Punto | Estado | Evidencia / qué falta |
|---|---|---|
| Código y pruebas | Listo en local | Matriz macOS y Linux amd64 (Docker), integración Cocoa 430, detector 35, procesos 19. Qt5 no repetido. |
| Guía `Manual/es/windows.html` | Lista en local | Capturas reales de la app 0.6.1 de prueba en macOS: compilación con LLVM-MinGW, `pause` esperando, `conio2.h` con colores, `gotoxy` propio y Snake Unicode. Pong/Tetris reutilizan las capturas de la 0.6.0. Solo en español. |
| Prueba de `pause` con tecla real | Pendiente del usuario | Las capturas muestran la espera; la tecla no se pudo enviar desde la automatización (Terminal solo admite clics). |
| Observado al capturar | Por revisar | Abrir `Matrix.dev` pasándolo por línea de órdenes mostró «¿Cerrar el proyecto…?» al arrancar; se respondió No y el proyecto quedó abierto. Corregido en local el 2026-12-22; ver «Cambios locales del 2026-12-22». |
| Publicación | Publicada 2026-12-12 | Release latest con 17 adjuntos, APT y web; ver QA 0.6.1. |

## Cambios locales del 2026-12-22 (sin publicar)

| Punto | Estado | Evidencia / qué falta |
|---|---|---|
| `_wsystem(L"pause")` se colgaba | Corregido en local | `<stdlib.h>` lo declara `dllimport`, así que el programa llama a `__imp__wsystem` y `--wrap=_wsystem` no lo intercepta. Se enlaza con `--wrap=__imp__wsystem`; las órdenes que no son `pause` siguen yendo a `cmd.exe`. Sin el arreglo, `system_cmd` termina en TIMEOUT; con él, 11/11. La comprobación va al principio del caso: detrás de otras órdenes, el `pause` de Wine puede volver y ocultar el fallo. |
| «¿Cerrar el proyecto…?» al abrir un `.dev` por línea de órdenes en macOS | Corregido en local | Cocoa entrega el argumento como archivo soltado y `FormShow` lo abre otra vez. `OpenProject` ya no hace nada si ese proyecto está abierto. Con `lldb`, la app instalada (0.5.6) llama dos veces a `OpenProject` y llega a `MessageDlg`; la compilada con el arreglo recibe las dos llamadas y no pregunta. |
| Pruebas en macOS | Correctas | Matriz completa sin fallos (`conio_scan` y `graphics` siguen como límites conocidos), integración Cocoa 431/431 con compilación Windows real, detector y `process_lifetime.py` correctos. El objeto de consola también enlaza y funciona sin `--wrap`, en C y C++. Toolchain y Wine de la app 0.5.6 instalada. |
| Pruebas en Linux amd64 (Docker con Rosetta en Apple Silicon, Xvfb, Wine 11.0 privado) | Correctas, con un corte intermitente del emulador | Integración Qt5 431/431 con compilación Windows real y usuario sin privilegios (como `root` falla la prueba de plantilla ilegible, porque `root` ignora los permisos). Matriz: `system_cmd` 11/11 y el resto correcto; `conio_scan` y `graphics` siguen como límites conocidos. `winsock` pasa 7/7, pero a veces se corta con `ThreadContextSignals.cpp … rt_sigreturn`, un error de Rosetta: en 12 repeticiones por versión, 1 corte con estos cambios y 1 sin ellos. |
| Preparar el modo Windows con GCC MinGW-w64 | Corregido en local el 2026-12-23 | El arreglo de `_wsystem` rompía el enlace de la autoprueba (`undefined reference to __real___imp__wsystem`); no llegó a publicarse. La autoprueba usa ahora las mismas opciones de enlace que los programas (`WindowsConsoleLinkOption`). |
| `system("cls")` y cualquier orden que no fuera `pause` cerraba el programa con GCC (en la 0.6.1 publicada) | Corregido en local el 2026-12-23 | GNU ld no busca en las bibliotecas los símbolos débiles y `__real_system` quedaba nulo. Las referencias ya no son débiles. `system_cmd` 11/11 con GCC. Con LLVM no fallaba. |
| `<Windows.h>`, `<Conio.h>`, `<Winsock2.h>` y `<MMSystem.h>` en Linux | Corregido en local el 2026-12-23 | Cabeceras puente en `Compat/windows/include-case`, solo fuera de macOS. Caso `header_case` 4/4 con LLVM y GCC; sin la carpeta, no compila. Otras grafías, como `<WinSock2.h>`, se añadieron después al `.deb`. |
| Pruebas del 2026-12-23 | Correctas con LLVM; GCC con límites | macOS: matriz sin fallos, integración Cocoa 432/432, `console_test.py` y `process_lifetime.py`. Linux amd64 en Docker con Rosetta: matriz sin fallos e integración Qt5 432/432 con LLVM. Con GCC: la preparación real del entorno pasa; la integración completa se detiene en la comprobación UTF-8, porque MSVCRT no tiene ese locale. En una copia sin esa comprobación avanza hasta `conio2.h`. `winsock` con GCC: 5 pases y 2 cortes en 7 ejecuciones, causa no confirmada. El paso GCC añadido a `windows-console.yml` no se ha ejecutado en Actions. |
| `conio.h` y `conio2.h` con GCC MinGW-w64 | Corregido después; ver «Preparación de la 0.6.2» | Antes: `cputs`, `cprintf`, `cgets` y `cscanf` no enlazan con MSVCRT, y `conio2.h` no compila (`LF_FACESIZE`). Con el LLVM incluido, `conio.h` y `conio2.h` funcionan salvo `cscanf`. |
| `graphics.h` en modo Windows (W3) | Parcial, en local el 2026-12-23 | Implementación propia MIT con las 38 funciones más usadas (33 % de 114) más `getimage` e `imagesize`. `graphics` 40/40 y `graphics_c` 2/2 en macOS y Linux Docker, con LLVM y GCC. Las 74 restantes se añadieron el 2026-12-24. |
| Fuentes iguales en macOS y Linux | Corregido en local el 2026-12-23 | Wine usaba las fuentes de cada sistema. Se incluye Liberation (OFL) en los dos paquetes y, en Linux, sus copias con nombre Arial, Courier New y Times New Roman para los demás programas Windows. El mismo dibujo pasa de 7.207 a 18 píxeles distintos de 307.200. En macOS, un programa que pida Arial sigue usando la del sistema. La prueba copió las fuentes al entorno de Wine: los DEB y PKG reales se comprobaron después. |
| Linux amd64 físico | Por verificar | Docker emulado no equivale a un equipo real. |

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
| W3 | Gráficos y bibliotecas adicionales | Hecho en la 0.6.2; diferencias en [GRAPHICS-H.md](Compat/GRAPHICS-H.md). Criterio original: Definir una matriz de funciones de `graphics.h`/WinBGIm y comprobar cada una con ejemplos: compilación, apertura de ventana, dibujo, entrada y cierre. Distinguir el entorno Windows del prototipo nativo y registrar los límites de cada ruta. |
| W4 | Integración con el IDE | Hecho en la 0.6.2 para LLVM. Criterio original: autocompletado con las cabeceras del compilador Windows, diagnósticos en el editor y revisión de depuración/perfilado Windows según las capacidades reales del motor. Cada capacidad debe tener una prueba y un estado separado para macOS y Linux. |

### Avance W1 — 2026-12-12

| Capacidad | Estado local | Evidencia / pendiente |
|---|---|---|
| Selección Automática | Corregida; regresión unitaria correcta | Se reconocen comentarios entre los tokens de `#include`. Las cabeceras portables `bits`, `math` y `stdlib` no fuerzan Windows por sí solas. Se conservan las exclusiones de comentarios y cadenas. Pasan 34 comprobaciones unitarias macOS y 33 Linux; la diferencia corresponde a una aserción específica de macOS. |
| Cabecera compartida `bits/stdc++.h` | Corregida | El compilador usa `DataDirectory` del entorno seleccionado, en vez de deducir otro directorio desde el ejecutable del IDE. Prueba con recursos reubicados, tanto en proyecto como en archivo suelto. |
| Compilar y ejecutar Windows | 422 comprobaciones correctas en Cocoa y 422 en Qt5 | Regresión real con Win32, conio, STL, math y stdlib; selección Automática mediante cabeceras locales y directorios del proyecto con espacios. Cocoa usa el compilador incluido y Wine ARM64/FEX; Linux amd64 usa LLVM-MinGW/UCRT y Wine 11 privados, en Docker sobre Apple Silicon. Se comprueban UTF-8, OEM 437, modo controlado por el programa, reenlazado y limpieza de objetos de consola. |
| F11, consola interactiva y capacidades adicionales | Parcial | Recorrido F11 en la app 0.6.0 real: ver [matriz y `system("pause")`](#matriz-de-compatibilidad-y-systempause--2026-12-12). Falta que el usuario confirme en Terminal real `pausa.cpp` con el arreglo y la entrada de `entrada.cpp`. W2, W3 y W4 siguen abiertos. |

### Matriz de compatibilidad y `system("pause")` — 2026-12-12

[`Source/Tests/WindowsCompatMatrix/run.py`](Source/Tests/WindowsCompatMatrix/run.py) compila cada caso como el IDE compila un archivo suelto: objeto de consola, `-static`, `-Wl,--wrap=system` y sin bibliotecas de Windows. Después lo ejecuta con el envoltorio de terminal del IDE en una PTY de 120x40 y con un prefijo desechable. Un caso que solo enlaza con bibliotecas extra se registra como tal y se vuelve a compilar con ellas para comprobar también su ejecución. Los recuentos de cada pasada no se suman entre sí.

| Caso | macOS ARM64 (entorno incluido) | Linux amd64 (Docker + Xvfb) |
|---|---|---|
| stdlib, conio, time, files, threads, registry | Correctos: 11, 7, 11, 12, 13 y 6 comprobaciones | Correctos: mismos recuentos |
| console | 18/18. Antes del arreglo: 17/17 y TIMEOUT en `system("pause")` | 18/18. Antes del arreglo: 17/17 y TIMEOUT en `system("pause")` |
| system_cmd (nuevo) | 6/6: `%OS%` lo expande `cmd`, `exit 7` devuelve 7, `pausex` no se intercepta, `PAUSE > nul` no imprime nada | 6/6 |
| gui, sound, winsock | Correctos (8, 2 y 7). En esta pasada necesitaban `-lgdi32`, `-lwinmm` y `-lws2_32`; después el perfil Windows los añade siempre (ver «Revisión posterior a Claude»). | Correctos (8, 2 y 7) con las mismas bibliotecas. `gui` necesita una pantalla X: sin Xvfb falla `CreateWindowExA`. El sonido no acredita audio audible: el contenedor no tiene dispositivo físico |
| graphics (`graphics.h`) | No compila: la cabecera no existe en el entorno incluido, aunque el modo Automático envía `graphics.h` a Windows | Igual |
| borland_conio (`clrscr`, `gotoxy`, `textcolor`) | En esta pasada no compilaba. Después se añadió la extensión, hoy opcional en `<conio2.h>` (ver «Conio de Borland en `conio2.h`»). | Igual |

macOS usó el compilador y el runtime de la app 0.5.6 instalada, que es el mismo entorno que trae la 0.6.0. Linux corrió en Docker (amd64 emulado por Docker Desktop sobre Apple Silicon), con Wine 11.0 privado, el LLVM-MinGW del paquete y Xvfb: no es hardware Linux físico.

**Causa del cuelgue de `system("pause")`.** En Wine `conhost --unix` (consola sobre terminal Unix), `WaitForSingleObject` sobre el handle de entrada de la consola nunca se activa con las teclas de la terminal: devuelve `WAIT_TIMEOUT` aunque las teclas lleguen. El `pause` de `cmd.exe` pone la entrada en modo `0x1f5`, vacía el búfer y espera sobre ese handle, así que no termina nunca. Se reprodujo en macOS, en una PTY y en Terminal real, con `cmd /c pause` directo, y también en Linux amd64. El resto de lecturas funciona en la misma consola: `_getch`, `ReadConsoleA/W`, `ReadConsoleInputW`, `ReadFile`, `fgets`/`cin` y `set /p` de `cmd`, también desde un hijo lanzado con `system`.

**Arreglo (rodeo, no corrección de fondo).** `Compat/windows/console-startup.c` define `__wrap_system`, y el IDE enlaza el objeto de consola con `-Wl,--wrap=system`, tanto en archivos sueltos como en el Makefile de proyectos de consola. `pause`, `pause>nul` y `pause > nul` (sin importar mayúsculas ni espacios) escriben "Press any key to continue . . ." (nada en la variante `>nul`), vacían la entrada pendiente como hace `cmd` y esperan una pulsación con `ReadConsoleInputW`, ignorando Mayús, Control, Alt y Bloq Mayús. Cualquier otro comando, o una entrada que no sea consola, va a `__real_system`, es decir, a `cmd.exe`. Se comprobó antes que `lld` de LLVM-MinGW acepta y aplica `--wrap=system`. Como la autoprueba de la configuración inicial compila ese archivo como C++ y lo enlaza sin el wrap (igual que `console_test.py` y el script de release de macOS), `__real_system` es una referencia débil con enlace C: sin `--wrap` se resuelve sola y `__wrap_system` no se usa. La primera pasada de integración, sin la referencia débil, falló justo ahí (`undefined symbol: __real_system(char const*)`). (Sustituido el 2026-12-23: la referencia débil rompía `system()` con GCC.) Con el código final: `lazbuild -B` (Cocoa) correcto, integración Cocoa con compilación Windows real de archivos y proyectos por Makefile 422/422, regresión de consola `console_test.py` en macOS correcta (UTF-8, 437 y 1252 en C y C++, más la autoprueba del entorno incluido) y 34 comprobaciones del detector. Qt5 no se repitió en esta pasada.

**Límites.** Solo cubre programas compilados por Penguin con el objeto de consola. No cubre el perfil «controlado por el programa» ni los proyectos GUI, que no enlazan ese objeto. Tampoco cubre `.bat`, `_wsystem` (cubierto en local desde el 2026-12-22), `CreateProcess("cmd /c pause")`, `"cls & pause"`, bibliotecas precompiladas que llamen a `system` por su cuenta ni el `pause` dentro de un `cmd` interactivo. Sigue pendiente la corrección en Wine.

**Recorrido F11 en la app 0.6.0 real** (HOME y prefijo aislados, carpeta con espacios), antes del arreglo:
- Correcto: preparación del entorno en el primer uso, compilación, salida continua en Terminal, Detener (`killed`, sin procesos restantes), cerrar Terminal con el programa en marcha (macOS pide confirmar y no quedan huérfanos) y salto de un error de compilación a su línea.
- `system("pause")`: se cuelga en Terminal real, confirmado por el usuario.
- `MessageBox` en un archivo suelto: compiló y se ejecutó, pero la ventana no se llegó a observar.
- Modo Automático: `#include <windows.h>` dentro de `#ifdef _WIN32` envía a Windows código portable, porque el detector no evalúa condicionales (comprobado en la app con el arreglo: `portable.cpp` imprime `modo WINDOWS`). `system("pause")`/`system("cls")` sin cabecera Windows se queda en modo nativo y muestra `sh: pause: command not found` (comprobado con clang directo, no desde la app).

**Pendiente, fuera de este cambio:**
- Hallazgo original: Detener dejaba huérfano el `cmd.exe` hijo, porque el árbol de procesos Unix no incluye todos los procesos de Wine. La revisión local posterior añade gestión por Job Object para los programas que enlazan el objeto de consola; los límites y pruebas se registran abajo.
- Reportar a Wine el fallo de `WaitForSingleObject` sobre la entrada de `conhost --unix`.
- Modo Automático con `system("pause")`/`system("cls")` y con `windows.h` bajo `#ifdef`: resuelto en la 0.6.2.
- Las bibliotecas comunes de GDI/WinMM/Winsock se incorporan en la revisión local posterior. Las bibliotecas externas continúan siendo explícitas.
- `graphics.h`/WinBGIm (W3).

### Revisión posterior a Claude — cambios locales del 2026-12-12

Se conservaron el arreglo de `system("pause")` y los casos de Claude. La matriz se repitió con prefijos nuevos en ambos sistemas. Se reprodujo que matar al padre Unix deja vivo un hijo Windows; no se intenta resolverlo apagando todo el prefijo.

| Pendiente revisado | Cambio local | Verificación |
|---|---|---|
| Hijos Windows huérfanos | `WindowsGameCommand` activa `PENGUIN_MANAGED_RUN=1` solo para programas de destino. El objeto de consola crea un Job Object anónimo con kill-on-close; la salida normal por CRT desarma el job para conservar hijos intencionales. | Caso base reproducido y prueba real de padre, cmd, nieto y programa ajeno del mismo prefijo. 19 comprobaciones de ciclo de vida correctas por plataforma, incluidas señales al padre/grupo y conservación del programa ajeno. |
| Bibliotecas comunes de archivos sueltos | El perfil Windows añade GDI, WinMM y Winsock: `-lgdi32 -lwinmm -lws2_32`, también para proyectos. No modifica el perfil nativo ni enlaza bibliotecas de terceros. | Regresión del IDE ampliada con llamadas reales de GDI, temporizadores WinMM y sockets, sin banderas manuales. 422 comprobaciones de integración correctas en Cocoa y 422 en Qt5, con las llamadas de las tres bibliotecas desde proyecto y archivo suelto. |
| Matriz de pruebas | Se rechazan etiquetas con rutas y prefijos ajenos no vacíos/simbólicos; los prefijos propios llevan una marca. | Etiqueta fuera de build, carpeta con datos, enlace simbólico y raíz rechazados antes de compilar/borrar; archivo testigo conservado. |
| Detección indirecta | La regresión combinada guarda todas las cabeceras Windows en la cabecera auxiliar; evita que un include Windows directo oculte un fallo del recorrido indirecto. | Incluye directorio de proyecto con espacios y cabecera local en archivo independiente. |

El Job Object cubre programas reconstruidos con el objeto de consola y ejecutados con el indicador de gestión. No cubre automáticamente el perfil controlado por el programa, GUI ni ejecutables principales antiguos/precompilados sin ese objeto; los hijos precompilados sí quedan incluidos cuando heredan el job de una raíz gestionada. Si el proceso ya pertenece a un job se conserva su gestión. No se ha repetido todavía el botón Detener/cierre de Terminal real con estos cambios: las regresiones fuerzan la terminación real del padre/grupo y consultan los procesos Windows restantes. El F11 completo sigue parcial. Los programas que gestionan sus propios Job Objects o solicitan breakaway requieren comprobaciones específicas; esta revisión no promete esa compatibilidad.

**Resultados y límite del entorno.** La matriz final ejecuta 11 casos con 101 comprobaciones y no necesita bibliotecas adicionales en `gui`, `sound` o `winsock`; `graphics.h` y la conio Borland conservan fallos de compilación esperados. Hubo pasadas completas correctas en macOS y Linux Docker. Una repetición Linux posterior abortó `winsock` tras 2/7 comprobaciones, con código 133 y `assertion failed [x86_avx_state_ptr->xsave_header.xfeatures == kSupportedXFeatureBits]` en `ThreadContextSignals.cpp:414 rt_sigreturn`. El diagnóstico aparece en el entorno x86 emulado de Docker sobre Apple Silicon; queda por confirmar su causa en Linux amd64 nativo. Se conserva como fallo y no se reclasifica como correcto ni se atribuye sin esa comprobación al IDE. Falta confirmar estabilidad en Linux amd64 nativo/CI. Las regresiones de proceso separadas pasan 19/19 en macOS y Linux; la integración final pasa 422/422 en ambos backends. Detector/configuración: 34 comprobaciones macOS y 33 Linux correctas. Los resultados quedan en `Source/Tests/WindowsCompatMatrix/build/*/results.json`; la repetición Linux fallida se conserva en `linux-reviewed-confirmed` dentro del contenedor de pruebas.

Se preparó la regresión en el workflow Windows, pero estos cambios **no están publicados** y no se han ejecutado en Actions. La release y los instaladores públicos siguen siendo la 0.6.0 ya entregada. El informe a Wine y las decisiones del detector Automático (condicionales o comandos sin cabecera Windows) permanecen pendientes; no se enviaron mensajes a terceros.

### Continuación W2 — extensión conio Windows, 2026-12-12

| Capacidad | Estado local | Evidencia / límite |
|---|---|---|
| Conio de Borland: operaciones básicas | Implementación local de `clrscr`, `gotoxy`, `wherex`, `wherey`, `textcolor`, `textbackground` y los 16 nombres de `COLORS`. | Cabecera MIT propia sobre la conio original de MinGW; usa Win32, sin descargar dependencias nuevas. El perfil Windows incorpora su carpeta tanto en C como en C++; el perfil nativo no cambia. No equivale a toda la API de Borland. |
| Posición, colores y borrado | 9 comprobaciones C++ y 9 C correctas en macOS y Linux Docker; se conservan 7 de teclado MinGW por plataforma. | Coordenadas desde 1 en el área visible, colores 0–15, límites inválidos ignorados, borrado con atributos actuales y teclado original. `clrscr` conserva scrollback; `window`, `textmode`, parpadeo y vídeo directo quedan fuera. Compilación estricta adicional con conio antes de Winsock, windows.h, PlaySound y STL. |
| Integración IDE y distribución | 429 comprobaciones correctas en Cocoa y 429 en Qt5. | La integración añade el archivo a los recursos reubicados y compila/ejecuta C++, proyectos y un archivo C independiente. DMG/DEB copian el directorio completo; el ensamblado PKG incorpora explícitamente la nueva cabecera y su verificador contrasta sus bytes. No se generaron instaladores nuevos. |

La primera integración macOS falló al inicializar un prefijo de prueba inexistente directamente bajo `/tmp`, cuyo propietario no era el usuario de Wine; se creó la carpeta privada antes de repetir. Linux alcanzó el límite de cinco segundos del arnés al compilar SDK/STL en emulación; el plazo de espera de compilación de las pruebas pasa a 30 segundos, sin alterar la cancelación del IDE. Los resultados anteriores se conservan como historial. Esta continuación no resuelve `graphics.h`, el detector condicional, la depuración Windows ni la comprobación F11 manual. Tampoco acredita Linux físico o estabilidad de la matriz Winsock que falló en la repetición anterior.

### Conio de Borland en `conio2.h` — 2026-12-12

La primera versión de la extensión, en `Compat/windows/include/conio.h`, rompía código que compilaba antes. Con el compilador incluido, `error: redefinition of 'gotoxy'` aparecía en un programa con su propio `gotoxy` (el patrón habitual en Dev-C++, cuya conio nunca lo trajo), y `redefinition of enumerator 'RED'` en un `enum` propio con `RED`/`GREEN`. Ahora:

| Cabecera | Contenido |
|---|---|
| `<conio.h>` | La de MinGW (`include_next`), más los alias `cputs`/`cgets` que la UCRT no exporta. Sin funciones de Borland ni colores. |
| `<conio2.h>` (opcional) | `clrscr`, `gotoxy`, `wherex`, `wherey`, `textcolor`, `textbackground` y los 16 `COLORS`, sobre la `<conio.h>` anterior. Es el nombre del antiguo paquete conio2 de Dev-C++. El modo Automático lo envía a Windows. |

Pruebas: el caso nuevo `conio_user_code` (un `gotoxy`/`clrscr` propio y un `enum` con `RED` usando `conio.h`); `borland_conio` y `borland_conio_c` incluyen ahora `conio2.h`; la integración compila el ejemplo C con `conio2.h`, y una regresión unitaria cubre la detección. Resultados: matriz completa correcta en macOS ARM64 y en Linux amd64 (Docker con Xvfb, no hardware físico): `conio_user_code` 2/2, `borland_conio` 9/9 en C++ y 9/9 en C, y el resto con los mismos recuentos. Integración Cocoa 430/430 (con `conio2.h` en la cabecera auxiliar y en el ejemplo C) y 35 comprobaciones del detector. Qt5 no se repitió. En Linux, `conio_scan` acababa en TIMEOUT porque Wine abre `winedbg` tras el aviso de `__conio_common_vcscanf`; `run.py` acepta ahora también ese caso como hueco conocido cuando aparece el aviso (comprobado en los dos sistemas).

### Auditoría W3 y API Borland/conio — 2026-12-12

Informe completo: [Compat/API-AUDIT.md](Compat/API-AUDIT.md). Inventario por función: [Compat/API-COVERAGE.json](Compat/API-COVERAGE.json). Se revisa BGI/conio, no todo el SDK histórico de Borland. La implementación existente es propia y MIT, sobre SDL3; WinBGIm no está integrado en el perfil Windows.

| Área revisada | Resultado local | Qué sigue abierto |
|---|---|---|
| Inventario BGI | Comparadas 114 funciones de una referencia WinBGIm con huella SHA-256 registrada. El prototipo declara 21 gráficas y ofrece otras dos de teclado al incluir conio. | El inventario no certifica firma/ABI completos, macros, estructuras ni todas las versiones de BGI. Las entradas ausentes quedan individualizadas en el JSON. |
| Todas las funciones gráficas del prototipo | 83 comprobaciones correctas en Metal/macOS ARM64 y otras 83 en Linux ARM64 nativo con SDL3 software/dummy. UBSan estricto sin errores. Pasan también el ejemplo, la API C y todas las funciones de conio nativas mediante PTY/ANSI/eco/restauración normal. | GPU física Linux, teclado físico completo, Unicode/IME, fuentes BGI y errores reales de agotamiento del renderer. El prototipo sigue siendo optativo; no habilita graphics en F11. |
| Errores de dibujo y eventos | Reproducidos y corregidos tres desbordamientos de enteros y la aceptación de teclado/cierre ajenos. La inicialización devuelve fallo si el primer borrado/presentación deja un error. | La suite inicial produjo 9 fallos (cuatro de teclado eran consecuencia del cierre ajeno). El fallo real del renderer durante la inicialización no se inyectó. La cola SDL sigue siendo global; no se ofrece integración embebida con otras aplicaciones SDL. |
| Cabeceras libres | Paleta única compartida; conio nativa puede incluirse sola, en C/C++, y ambos órdenes funcionan. Corregido el reenvío circular de bits que dejaba vacía la biblioteca estándar bajo GCC 13.3. | La API nativa no es toda la conio DOS; estilos, ventanas, vídeo directo y modos siguen ausentes. |
| Conio Windows/UCRT | Inventariados 30 nombres habituales: 15 declarados. Corregidos los alias antiguos cputs/cgets sin símbolos enlazables. La ejecución cubre 30 comprobaciones compatibles por plataforma (11 base, 1 cgets, 9 extensión C++ y 9 C). | cscanf aborta en los dos motores al llegar a `ucrtbase.dll.__conio_common_vcscanf`, sin implementar en Wine. Se conserva como `known_runtime_gap`, nunca como pass; solo se reconoce ese diagnóstico exacto con salida no nula, sin timeout, sin finalización ni aserciones fallidas. No se añadió una emulación incompleta de scanf. |
| IDE y distribución | 430 comprobaciones de integración correctas en Cocoa y 430 en Qt5, con la paleta y cabeceras en recursos reubicados, proyectos y archivos C/C++. | No se construyeron nuevos DMG/PKG/DEB ni se publicaron cambios. El perfil Windows sigue fallando al incluir graphics.h por cabecera ausente; integrar un backend BGI revisado y comprobarlo desde F11 es el siguiente trabajo W3. |

SDL3 3.4.20 se compiló solo en el contenedor de prueba Linux, con fuente y huella registradas; no se añadió una dependencia al producto. Se conserva el fallo anterior de Winsock en amd64 emulado: la pasada gráfica ARM64 nativa no lo resuelve ni lo reclasifica. Los abortos originales de entrada conio se conservaron antes de separar los casos de prueba. Los cambios siguen locales sobre la release pública 0.6.0.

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

## Ficha de transferencia a Claude

El 2026-12-12 se generó localmente la ficha técnica para Claude: arquitectura, evolución, decisiones, evidencias, distribución, ejemplos y pendientes. Es una instantánea para adjuntar al otro asistente; no se ha enviado ni se ha modificado su memoria. La ficha no cambia el código ni los instaladores publicados.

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
