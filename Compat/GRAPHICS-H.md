# `graphics.h`

Estado: en modo Windows desde la 0.6.2; también nativo en macOS y Linux desde la 0.6.3 (en preparación). Implementación propia con licencia MIT. El dibujo es común a todos, en [bgi.h](common/include/penguin/bgi.h); la ventana, las letras, las imágenes y los diálogos son de cada sistema: [Windows](windows/include/graphics.h) y [macOS y Linux](native/graphics/bgi.c). El código no contiene partes de WinBGIm ni de Borland. Se usa con `#include <graphics.h>`, sin `-lbgi`. Penguin recomienda el sistema en el que estás; si el programa usa también `windows.h`, Windows.

## Cobertura

Están las 114 funciones de la [referencia](API-AUDIT.md). Primero se hicieron las 38 más usadas (el 33 %) y `getimage` e `imagesize`; después, las 74 restantes. El uso se midió el 2026-12-23 con la búsqueda de código de GitHub: 482 archivos C/C++ de 358 repositorios que incluyen `graphics.h`. No es una muestra aleatoria: la búsqueda pedía `initgraph`, `initwindow` o `closegraph`.

Tres existen solo para avisar: `registerbgidriver`, `registerbgifont` e `installuserdriver` devuelven un código de error, porque los controladores de pantalla y los archivos de letras de DOS enlazados en el programa no pueden funcionar aquí. El compilador lo avisa en la línea que las use. Hay que borrar esas llamadas: `initgraph` y `settextstyle` funcionan sin ellas.

Los casos `graphics`, `graphics_more` y `graphics_c` de la [matriz](../Source/Tests/WindowsCompatMatrix/README.md) hacen 96 comprobaciones, las mismas en Windows, macOS y Linux. `printimage` se comprobó guardando la página en un archivo, sin enviarla a una impresora: respeta el tamaño y los márgenes en nativo y en Windows. No están comprobados los cuadros de diálogo: el de imprimir y los de elegir archivo de `readimagefile` y `writeimagefile` sin nombre.

También se puede incluir como `<winbgim.h>`.

## Diferencias con WinBGIm

- `initgraph` sustituye las ventanas abiertas; `initwindow` abre una más, hasta 16.
- `setbkcolor` se aplica en el siguiente `cleardevice` o `clearviewport`; no recolorea lo ya dibujado.
- `initgraph` abre 640×480; con `VGA` respeta 640×200 y 640×350. No usa archivos `.BGI`.
- El texto usa Liberation (Mono, Sans y Serif), no las fuentes `.CHR`. La fuente por defecto usa celdas de 8×16 y no de 8×8. Gótica, tríplex y compleja se ven iguales. `installuserfont` recibe el nombre de una fuente del sistema.
- Con la ventana abierta, `getch` y `kbhit` leen de ella; `_getch` y `cin` siguen en la consola.
- Cerrar la ventana termina el programa, salvo con el último argumento de `initwindow` en `false`. No se ejecutan los destructores globales.
- Al agrandar la ventana, el dibujo conserva su tamaño y el resto queda en negro.
- La función de `registermousehandler` se ejecuta en el hilo de la ventana, a la vez que el programa.
- `writeimagefile` guarda siempre BMP. `readimagefile` lee BMP, GIF, JPEG y PNG; en Windows solo se ha probado BMP; en nativo, los cuatro.
- `setrgbpalette` toma valores de 0 a 255.
- `imagesize` y `getimage` usan cuatro bytes por píxel: hay que reservar lo que diga `imagesize`.
- Desde C, `initwindow` recibe tres argumentos, `getmouseclick` recibe punteros y no existen `bgiout` ni los argumentos por defecto.
- No existe la biblioteca `-lbgi`: hay que quitar esa opción de los proyectos antiguos.

## Diferencias entre Windows y nativo

- El dibujo es idéntico. En el texto cambian algunos píxeles sueltos.
- En nativo la ventana se abre centrada si no se le da posición, porque la esquina queda bajo la barra de menús.
- `printimage` nativo crea una página A4 en PDF, con el tamaño y los márgenes pedidos, y la abre en el visor del sistema, desde donde se imprime.
- Los nombres de Windows no existen, salvo los mensajes del ratón, como `WM_LBUTTONDOWN`.
- En macOS el `main` del programa corre en un segundo hilo, porque el sistema reserva el primero para las ventanas.
- En Linux usa X11. Los escritorios Wayland lo ofrecen con XWayland; sin él, `initgraph` devuelve un error.
- Quita de los proyectos antiguos `-lbgi`, `-lgdi32`, `-lcomdlg32`, `-luuid`, `-loleaut32` y `-lole32`: aquí no existen y no hacen falta.
