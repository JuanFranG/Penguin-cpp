# Penguin cpp 0.6.4

## Cambios y adiciones

Lo que se escribe en un equipo compila en los otros. Un ejercicio hecho en Windows con Embarcadero Dev-C++ se abre en macOS o en Linux sin cambiar el código.

- **Eliges el estándar de C++ en la barra.** C++11, 14, 17, 20 y 23. La lista solo tiene los que acepta el compilador: se lo pregunta a Clang en macOS, a GCC en Linux y al del destino Windows. Se guarda con el proyecto.
- **El mismo C++ en los tres sistemas.** Si nadie elige, es C++17. Antes macOS usaba C++14 y fallaban `optional` y otras partes que en Linux y Windows compilan.
- **`itoa`, `strrev`, `strupr`, `strlwr` y `stricmp` nativos,** y sus formas con `_`. Un programa que define las suyas no cambia. Al exportar van con el programa.
- **`bits/stdc++.h` completo:** añade más de 50 cabeceras, entre ellas las de C++20 y C++23 que tenga cada compilador.
- **Modo clase para el proyector.** Un botón (Mayús-F11) agranda a la vez el editor, los mensajes y la consola. Otro clic lo devuelve todo a su tamaño, y no cambia tus ajustes.
- **Cuatro plantillas de Windows,** las que traía Dev-C++ con aspecto actual: una ventana con caja de texto y botón, una animación, un editor de texto y un editor con pestañas. Usan los estilos visuales de Windows, texto nítido en pantallas de alta resolución y archivos UTF-8. Se crean con el destino Windows ya puesto, en C o en C++.

### Aspecto

- **Iconos sin mezclar.** La barra usaba los de color y las ventanas otros planos. Ahora hay dos conjuntos completos: los de color de siempre, por defecto, y los planos, que se eligen en Tools → Environment Options → Appearance. «Nuevo proyecto» enseña ahora los suyos también en macOS.
- **Linux se ve como macOS.** Listas, botones, casillas, pestañas y barras con el mismo dibujo, en claro y en oscuro.
- **Todas las ventanas revisadas:** campos que se tocaban, bordes que no coincidían y marcos sueltos en Nueva clase, función y variable, Propiedades del archivo, Parámetros, formato y opciones.
- **Viñetas** en las listas de la barra y en los botones que solo tienen un dibujo.
- **Más de 80 textos en español** que salían en inglés o estaban equivocados.

### Correcciones

- La lista de funciones de la barra estaba siempre vacía con un archivo suelto: solo miraba los proyectos. Ahora tiene las funciones del archivo en vista y dice para qué sirve.
- Con un estándar de C++ elegido, los archivos `.c` no compilaban en macOS: recibían también esa opción.
- Cambiar una opción del estándar en un proyecto vuelve a compilar todos sus archivos.
- «Nuevo proyecto» mostraba las plantillas en desorden en macOS. La primera vuelve a ser la aplicación de consola.
- Al agrandar la ventana en macOS, las tiras de pestañas se quedaban con el ancho anterior hasta que Penguin estaba libre. Ahora cambian a la vez.
- La pantalla de bienvenida de Linux no tenía iconos y cortaba los textos en ventanas pequeñas, y la pestaña Debug de la izquierda quedaba escondida.
- La opción *Themes*, que en Linux ofrecía estilos de Windows que no existen, deja su sitio a la de los iconos.

## Validación

- **macOS (Apple Silicon):** prueba completa del IDE con programas Windows, 916 comprobaciones sin fallos. Se hizo antes de rediseñar las plantillas; después se repitieron solo los conjuntos afectados.
- **Linux ARM64 (Ubuntu 24.04 en Docker, sin emular):** 673 sin fallos; no incluye programas Windows.
- **Linux x64 (Ubuntu 24.04 en Docker, emulado):** 833 sin fallos con el compilador LLVM incluido y su Wine. Con GCC, 611 sin fallos: sin el bloque del modo clase, que se atasca a veces en el emulador y pasa sin emular.
- **Ventanas:** 744 vistas en macOS y 752 en Linux, en español e inglés, claro y oscuro y dos tamaños de letra, sin incidencias. Barras y pestañas, a 1900, 1280 y 900 puntos de ancho.
- **Plantillas de Windows:** las cuatro, en C y en C++, compilan con LLVM y con GCC y se han manejado en el Wine de Penguin en macOS: escribir, guardar con tildes, abrir, pestañas y avisar de cambios sin guardar.
- **Instalación nueva:** los compiladores que encuentra Penguin quedan bien configurados en macOS y en Linux.
- **`conio.h`, `system()` y `graphics.h` nativos:** 202 de 202.

Docker comprueba el programa y su aspecto en una pantalla virtual. No sustituye a un Linux físico.

## Documentación

Todos los documentos del repositorio puestos al día, capturas nuevas y un [resumen para asistentes de IA](https://juanfrang.github.io/Penguin-cpp/llms.txt): cuándo conviene Penguin, cuándo no y cómo instalarlo.

## Límites y pendientes

- El autocompletado sigue leyendo las cabeceras como C++11: no propone lo que solo existe en estándares posteriores, aunque compile.
- El modo clase agranda la consola en las terminales de GNOME, MATE, Xfce, KDE y xterm. Con otras, solo el editor y los mensajes.
- No se ha comprobado con proyectos reales creados en Embarcadero Dev-C++, ni en un Windows real, un Linux físico o un Mac limpio.
- El resto de límites de la [0.6.3](RELEASE_NOTES_0.6.3.md) sigue vigente. El motor de Windows es el mismo.
