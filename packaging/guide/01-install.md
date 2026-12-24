=== es
Instalar y abrir por primera vez | Elige el instalador, abre el programa y confirma que todo está listo.
Penguin cpp es un entorno para escribir, compilar y depurar programas en C y C++. Funciona en macOS y en Linux.

## En macOS
Necesitas macOS 26 o posterior y un Mac con Apple Silicon.

1. Abre la [página de descargas](https://github.com/JuanFranG/Penguin-cpp/releases/latest) y baja el **PKG completo**. Incluye el compilador y el motor para programas Windows.
2. Ábrelo y sigue los pasos. El paquete no tiene firma de desarrollador de Apple: si macOS lo bloquea, comprueba que lo bajaste de la página oficial y autorízalo en Ajustes del Sistema → Privacidad y seguridad.
3. Instala las herramientas de Apple si aún no las tienes. Son las que compilan los programas nativos:

```
xcode-select --install
```

## En Linux
Para Ubuntu 24.04 y Linux Mint 22, usa el repositorio APT. Los comandos exactos están en [la página del proyecto](https://juanfrang.github.io/Penguin-cpp/#descargas).

## Elige el idioma
La primera vez, Penguin pregunta en qué idioma quieres los menús. Este tutorial nombra los menús en inglés, tal como aparecen en el programa recién instalado.

@shot windows/first-run | La primera ventana: elige un idioma y pulsa Next.
@shot guide/start | La pantalla de bienvenida, con los atajos más usados.

@check Abre **Help → About Penguin cpp**. Debe aparecer la versión 0.6.2.
@check En la barra superior aparece un compilador, por ejemplo «Clang … Release». Si está vacía, faltan las herramientas del sistema.
=== en
Install and open for the first time | Choose the installer, open the program and confirm that everything is ready.
Penguin cpp is an environment to write, compile and debug C and C++ programs. It runs on macOS and Linux.

## On macOS
You need macOS 26 or later and a Mac with Apple Silicon.

1. Open the [downloads page](https://github.com/JuanFranG/Penguin-cpp/releases/latest) and get the **complete PKG**. It includes the compiler and the runtime for Windows programs.
2. Open it and follow the steps. The package has no Apple developer signature: if macOS blocks it, check that it came from the official page and allow it in System Settings → Privacy & Security.
3. Install Apple's tools if you do not have them yet. They compile the native programs:

```
xcode-select --install
```

## On Linux
For Ubuntu 24.04 and Linux Mint 22, use the APT repository. The exact commands are on [the project page](https://juanfrang.github.io/Penguin-cpp/#descargas).

## Choose the language
The first time, Penguin asks for the language of the menus. This tutorial names the menus in English.

@shot windows/first-run | The first window: choose a language and press Next.
@shot guide/start | The welcome screen, with the most used shortcuts.

@check Open **Help → About Penguin cpp**. It must show version 0.6.2.
@check The bar at the top shows a compiler, such as “Clang … Release”. If it is empty, the system's tools are missing.
