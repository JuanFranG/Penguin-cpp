# Revisión BGI y conio — 12 de diciembre de 2026

> Actualización del 2026-12-24: Penguin ya incluye un `graphics.h` propio con las 114 funciones, en Windows, macOS y Linux. Estado en [GRAPHICS-H.md](GRAPHICS-H.md). Lo que sigue describe la revisión del día 12. El prototipo que menciona se borró el 24; está en el historial de git hasta la etiqueta v0.6.2, en `Compat/native`.

## Qué usa realmente Penguin

El código libre de compatibilidad del repositorio es una implementación **propia con licencia MIT**, no una copia del SDK de Borland ni una integración completa de WinBGIm:

- `native/`: prototipo optativo para macOS/Linux, con SDL3 y Metal obligatorio en macOS. No está conectado automáticamente al compilador del IDE ni incluido como entorno gráfico listo en los instaladores.
- `windows/include/conio2.h`: extensión propia y opcional sobre la conio de MinGW (`#include <conio2.h>`). `windows/include/conio.h` solo reenvía a la de MinGW y añade los alias `cputs`/`cgets`, para no romper el código que define su propio `gotoxy` o usa `RED`.
- El entorno Windows **no tiene `graphics.h` ni `libbgi`**. La prueba correspondiente sigue fallando por cabecera ausente. Los juegos de Pong/Tetris de la 0.6.0 utilizan Win32/WGL, no BGI.

Se compararon las declaraciones de [una cabecera de WinBGIm 6.0](https://raw.githubusercontent.com/dbautsch/winbgim/main/graphics.h) con las nuestras. Su huella y las **114 nombres de funciones** se conservan en [API-COVERAGE.json](API-COVERAGE.json). De ellas, nuestro prototipo tiene 21 funciones gráficas y otras dos de teclado mediante conio. Eso no significa equivalencia completa de firma, ABI o comportamiento. El inventario no pretende cubrir todos los SDK históricos de Borland ni todas las variantes libres de BGI.

## Todas las funciones gráficas disponibles en el prototipo

La suite `native/tests/graphics_audit.cpp` llama a cada función declarada y comprueba el contrato indicado. Se verifican también la API desde C y las cabeceras en los dos órdenes.

| Función | Contrato y resultado |
|---|---|
| `initwindow` | Dimensiones positivas hasta 8192, título opcional en C++, inicialización y rechazo de argumentos inválidos. Una sola ventana; no implementa la firma completa de WinBGIm. |
| `initgraph` | Abre 640×480 y devuelve VGA/VGAHI. Ignora el directorio y no carga drivers; no negocia otros modos. |
| `closegraph` | Limpieza y cierre repetido seguros, reinicialización posterior. Sin selección por ID. |
| `graphresult` | Devuelve y limpia el último error. |
| `grapherrormsg` | Mensajes del contrato propio, incluidos error desconocido y backend. Devuelve texto de solo lectura. |
| `getmaxx`, `getmaxy` | Máximos inclusivos; error antes de inicializar y después de cerrar. |
| `setcolor`, `getcolor` | Paleta de 16 colores, conservación del estado ante color inválido. |
| `setbkcolor`, `getbkcolor` | Fondo para el próximo borrado; no cambia retroactivamente los píxeles. |
| `setfillstyle` | Solo relleno vacío y sólido. Un estilo/color inválido conserva el anterior. |
| `cleardevice` | Cubre el lienzo con el fondo seleccionado. |
| `line` | Extremos incluidos; no hay configuración de grosor/estilo. |
| `rectangle` | Esquinas inclusivas, interior vacío, límites invertidos y desbordamientos rechazados. |
| `bar` | Extremos inclusivos, relleno actual, límites invertidos y desbordamientos rechazados. |
| `circle` | Contorno, cardinales, radio cero; rechaza radio inválido y desbordamiento de coordenadas. |
| `putpixel`, `getpixel` | Ida/vuelta de los 16 colores. Lecturas fuera del lienzo y colores inválidos rechazados. No hay colores RGB arbitrarios. |
| `outtextxy` | Emite píxeles visibles y rechaza texto nulo. Usa la fuente de depuración SDL, no fuentes BGI ni equivalencia Unicode. |
| `delay` | Espera en milisegundos y atiende eventos de la ventana. La duración es unsigned; no se ofrece contrato para duraciones negativas. |

`penguin_graphics_backend` es un diagnóstico propio adicional. En macOS debe indicar `metal`. Los errores `grInvalidArgument` y `grBackendError` también son extensiones propias; la enumeración no es intercambiable con toda la de BGI.

## Lo que falta de la API de referencia

El JSON marca cada entrada ausente. Las familias sin implementar abarcan arcos/elipses/polígonos/relleno por inundación, cursor gráfico relativo, viewport, estilos y patrones, paleta modificable/RGB, imágenes y archivos, métricas/fuentes/justificación, ratón, múltiples ventanas, páginas y doble búfer, y selección de modos/controladores. No se añadieron stubs que aparenten funcionar.

WinBGIm documenta [parámetros y múltiples ventanas de initwindow](https://winbgim.codecutter.org/V6_0/doc/initwindow.html). Nuestro prototipo no ofrece esos contratos. Compilar un ejemplo básico no acredita esas funciones ausentes.

## Conio y API de Borland

Se probaron declaraciones de **30 nombres habituales de conio de Borland**. Esto es una lista explícita de revisión, no toda la biblioteca de ejecución de Borland.

| Perfil | Declaraciones encontradas | Ejecución comprobada / límites |
|---|---|---|
| Nativo | 7 de esos nombres; además `_getch` y `_kbhit` | Teclado por PTY, restauración normal, entrada gráfica ASCII y cierre. Las cuatro operaciones de pantalla de terminal usan ANSI; no ofrecen ventanas de texto DOS ni equivalencia de teclas extendidas. |
| Windows local | 15 de esos nombres: seis extensiones propias y nueve de MinGW | Las seis extensiones pasan 9 comprobaciones C++ y 9 C; conio base pasa 11 y cgets una. `cscanf` abortaba en Wine; desde la 0.6.2 la lee la cabecera propia (9 comprobaciones). |

> Actualización del 2026-12-24: las 30 funciones están en `conio2.h`, en Windows y en nativo, y pasan el mismo programa de prueba.

Quedaban ausentes operaciones de ventana y edición del texto, atributos completos, información de consola, modos, recuperación de regiones, contraseña y cursor de Borland. Los nombres exactos y su resultado de compilación están en el JSON. El acceso a vídeo DOS y otras cabeceras del SDK histórico quedan fuera de esta revisión BGI/conio. Los colores se definen una sola vez en `common/include/penguin/colors.h`: conio puede usarse sola y graphics/conio pueden incluirse en cualquier orden.

## Fallos reproducidos y cambios

1. La prueba inicial gráfica produjo **9 fallos**: aceptar teclado/cierre de una ventana ajena, cuatro fallos de teclado derivados de ese cierre y tres límites aritméticos. UBSan identificó desbordamiento con signo en rectángulos, barras y círculos. Ahora se filtra el ID de ventana y se validan los cálculos antes de operar en `int`.
2. `initwindow` podía devolver éxito después de fallar el primer borrado/presentación. Ahora devuelve fallo y libera los recursos si queda un error. Esta rama se revisó en código; no se forzó un fallo real del renderer durante su inicialización.
3. El agregador nativo `bits/stdc++.h` podía reenviar circularmente al wrapper bajo GCC y dejar sin declarar la biblioteca estándar. Se reprodujo en GCC 13.3 ARM64; el wrapper resuelve ahora el encabezado siguiente antes de usar el respaldo relativo.
4. MinGW/UCRT declaraba los nombres antiguos de `cputs` y `cgets` sin enlazarlos. La cabecera propia los dirige a `_cputs`/`_cgets` cuando están habilitados los nombres antiguos: ambas funciones se ejecutan correctamente. `cscanf` llega a `ucrtbase.dll.__conio_common_vcscanf`, que aborta por no estar implementada en los dos motores Wine. En la 0.6.2 se sustituyó por un lector propio en `conio.h`; el caso separado `conio_scan` lo comprueba.
5. Los nombres de colores no estaban disponibles al incluir solo conio nativa. Se centralizó su definición y se comprobaron ambos órdenes de inclusión desde C/C++.

## Evidencia y reproducción

- macOS ARM64, SDL3 3.4.20, renderer Metal: **83/83** de auditoría gráfica; UBSan estricto sin errores. La suite nativa completa pasa también el ejemplo, la API C y el pseudoterminal.
- Linux ARM64 nativo en Docker, GCC 13.3, SDL3 3.4.20, renderer software/dummy: **83/83**, UBSan estricto; pasan igualmente ejemplo, API C y pseudoterminal. No es una inspección visual ni una prueba de GPU física Linux.
- Windows mediante el motor incluido: 30 comprobaciones correctas de conio por plataforma. Se registran por separado el aborto conocido de cscanf y la cabecera graphics ausente. Ninguno de esos resultados es soporte funcional.
- Integración del IDE con la paleta y recursos reubicados: 430 comprobaciones correctas tanto en Cocoa como en Qt5.

```sh
python3 Compat/native/build.py --sdl-framework build/compat-prototype/vendor --run-tests
# Linux: SDL3 de desarrollo disponible por pkg-config
SDL_VIDEODRIVER=dummy CXX='g++ -fsanitize=undefined -fno-sanitize-recover=undefined' \
  python3 Compat/native/build.py --run-tests
```

Para macOS con UBSan, compilar `native/src/compat.cpp` y `native/tests/graphics_audit.cpp` con las opciones SDL del script y `-fsanitize=undefined -fno-sanitize-recover=undefined`. La fuente SDL3 usada exclusivamente dentro del contenedor de prueba tiene SHA-256 `f3bb06f55bed9557227a700af2ea62e49497ebdf58037732a731a5fb3ef8581f`. No se añadieron SDL3 ni WinBGIm al paquete Windows.

## Límites todavía abiertos

El prototipo conserva estado global, requiere el hilo principal y consume la cola global de eventos SDL; filtrar ventanas evita que sus teclas/cierre afecten al prototipo, pero no conserva los eventos ajenos para otra aplicación SDL embebida. Quedan sin verificar distribución física del teclado, puntuación con modificadores, IME/Unicode, atajos extendidos, restauración del terminal ante señales abruptas, fallos del renderer por agotamiento de recursos, fuentes BGI y precisión visual completa entre backends. Las pruebas de teclado gráfico inyectan eventos SDL; no son una prueba manual de todos los teclados.

El siguiente trabajo de integración debe elegir y fijar una implementación BGI con fuente/licencia revisada y contrato de funciones, resolver su compilación x64 y conectar biblioteca, cabeceras y ejecución al IDE. Los arreglos del prototipo no habilitan por sí solos graphics en F11. Los cambios son locales y no modifican los instaladores publicados 0.6.0.
