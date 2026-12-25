=== es
Proyectos con varios archivos | Reúne tus archivos y compílalos juntos.
Un archivo suelto basta para un ejercicio. Cuando el programa crece, un proyecto guarda la lista de archivos y sus opciones en un archivo `.dev`.

## Crea uno
1. Elige **File → New → Project**.
2. Selecciona *Console Application*, marca *C++ Project* y escribe un nombre.
3. Guárdalo en una carpeta nueva, solo para él.

@shot windows/new-project | Una aplicación de consola en C++ llamada Tutorial.

## Añade archivos
Usa **Project → New File** para uno nuevo y **Project → Add To Project** para uno que ya existe. Tener un archivo abierto en una pestaña no lo añade al proyecto.

El [proyecto de ejemplo](../../examples/header-project.zip) tiene tres archivos: `calculator.h` anuncia la función, `calculator.cpp` contiene su código y `main.cpp` la usa.

@shot guide/project-built | El proyecto de ejemplo, compilado sin errores.

## Compila todo
{{F11}} compila solo lo que cambió. {{F12}} lo rehace todo; úsalo después de cambiar opciones.

## Opciones del proyecto
**Project → Project Options** solo afecta a este proyecto:

- *Files*: qué archivos se compilan.
- *Parameters*: opciones extra, como `-std=c++17 -Wall`.
- *Directories*: carpetas donde buscar cabeceras y bibliotecas.
- *Output*: dónde se guarda el programa creado.
- *Windows program*: el icono, la versión y el aspecto del `.exe`. Solo cuenta si el destino es *Windows*.

@shot windows/project-flags | Las opciones extra de C, de C++ y del enlazador van por separado.

@check Descarga el ejemplo, descomprímelo, abre `Tutorial.dev` y pulsa {{F11}}. Debe mostrar `Result: 5`.
@check En *Compile Log* aparecen `main.cpp` y `calculator.cpp`, no solo el archivo que tienes a la vista.
=== en
Projects with several files | Gather your files and compile them together.
A single file is enough for an exercise. When the program grows, a project keeps the list of files and their options in a `.dev` file.

## Create one
1. Choose **File → New → Project**.
2. Select *Console Application*, tick *C++ Project* and type a name.
3. Save it in a new folder, just for it.

@shot windows/new-project | A C++ console application called Tutorial.

## Add files
Use **Project → New File** for a new one and **Project → Add To Project** for an existing one. Having a file open in a tab does not add it to the project.

The [sample project](../../examples/header-project.zip) has three files: `calculator.h` announces the function, `calculator.cpp` holds its code and `main.cpp` uses it.

@shot guide/project-built | The sample project, compiled without errors.

## Compile everything
{{F11}} compiles only what changed. {{F12}} builds everything again; use it after changing options.

## Project options
**Project → Project Options** affects only this project:

- *Files*: which files are compiled.
- *Parameters*: extra options, such as `-std=c++17 -Wall`.
- *Directories*: folders to look for headers and libraries.
- *Output*: where the finished program is saved.
- *Windows program*: the icon, the version and the look of the `.exe`. It only matters when the target is *Windows*.

@shot windows/project-flags | The extra options of C, C++ and the linker are separate.

@check Download the sample, unzip it, open `Tutorial.dev` and press {{F11}}. It must show `Result: 5`.
@check *Compile Log* lists `main.cpp` and `calculator.cpp`, not only the file in front of you.
