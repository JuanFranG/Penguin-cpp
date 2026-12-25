# graphics.h, conio.h y system() nativos

Con estas bibliotecas, un programa que usa `graphics.h`, `conio.h`, `conio2.h` o `system("pause")` se compila para macOS o Linux y corre sin Wine. Penguin las enlaza solo en los programas que las necesitan; los demás no cambian. `itoa`, `ltoa`, `ultoa`, `strrev`, `strupr`, `strlwr`, `stricmp`, `strcmpi` y `strnicmp`, también con `_`, salen de [`classic.h`](../common/include/penguin/classic.h), que Penguin añade solo si el programa las llama y no las define. Licencia MIT.

```sh
Compat/native/build-library.sh        # crea lib/libpenguin-native.a
Compat/native/build-graphics.sh       # crea lib/libpenguin-graphics.a; descarga SDL3 y FreeType la primera vez
python3 Compat/native/tests/run.py    # pruebas en un terminal y ventanas simuladas
c++ programa.cpp -ICompat/native/include Compat/native/lib/libpenguin-native.a -lpthread
```

Con `graphics.h` se añade antes `Compat/native/lib/libpenguin-graphics.a`, y en macOS `-Wl,-e,_penguin_entry`; en Linux, `-lm -ldl`. Con `PENGUIN_NATIVE_WINDOWS=1` las pruebas abren ventanas reales.

Ejemplos: [menu.cpp](../../Manual/examples/native-console/menu.cpp) y [rebote.cpp](../../Manual/examples/windows-graphics/rebote.cpp), que también compilan para Windows.

## Qué ofrece

| Parte | Contenido |
|---|---|
| `conio.h` | `getch`, `getche`, `kbhit`, `ungetch`, `putch`, `cputs`, `cprintf`, `cscanf`, `cgets` y sus formas con `_`. No define `gotoxy`, `clrscr` ni los colores: muchos programas traen los suyos |
| `conio2.h` | Lo anterior y las funciones de Borland: colores, `gotoxy`, `clrscr`, `window`, `clreol`, `insline`, `delline`, `gettext`, `puttext`, `movetext`, `gettextinfo`, `textmode`, `getpass`… |
| `graphics.h` | Las 114 funciones de BGI y WinBGIm; [cobertura y diferencias](../GRAPHICS-H.md). SDL3, FreeType y las letras van dentro: el programa no necesita instalar nada |
| `system()` | `pause`, `cls`, `color`, `title` y `chcp`, también unidas con `&`, `&&` y `\|\|`, y `> nul`. Cualquier otra orden pasa sin cambios a `/bin/sh` |

## Diferencias con Windows

- Las flechas y teclas de función llegan en dos códigos, como en Windows (224 y 72, por ejemplo). Las combinaciones raras de cada terminal pueden no reconocerse.
- `dir`, `copy`, `del` y otras órdenes de Windows no existen: solo se traducen las de la tabla.
- `gettext` y `movetext` conocen lo escrito con las funciones de `conio2.h`, no lo que sale por `cout` o `printf`.
- Los colores exactos dependen del tema del terminal.
- Esc espera un instante para distinguirse del comienzo de una flecha.
- Un programa detenido con SIGKILL no puede restaurar el terminal.

File → Export → «Para otro equipo…» envía estas fuentes dentro del `.zip`, y su Makefile las compila la primera vez.
