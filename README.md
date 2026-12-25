<p align="center">
  <img src="Source/Images/AppIcon/hicolor/256x256/apps/penguin-cpp.png" alt="Icono de Penguin cpp" width="180">
</p>

<h1 align="center">Penguin cpp</h1>

<p align="center"><strong>Un IDE de C/C++ sencillo, libre y nativo para Linux y macOS.</strong></p>

Penguin cpp lleva Embarcadero Dev-C++ a Linux y a macOS con Apple Silicon. Conserva su entorno ligero para aprender C y C++: abrir, escribir, F11 y ver el resultado. Lo que se escribe en Windows con Dev-C++ compila aquí sin cambiar el código en los casos que se describen abajo.

> **Versión actual: [0.6.4](RELEASE_NOTES_0.6.4.md).** Eliges el estándar de C++ en la barra (C++11 a C++23), las funciones de siempre como `itoa` y `strrev` son nativas, hay un modo clase para el proyector y cuatro plantillas de ventanas de Windows con aspecto actual.

| | |
|---|---|
| **Sistemas** | Linux amd64 (Ubuntu 24.04 / Linux Mint 22) y macOS 27 o posterior con Apple Silicon |
| **Instalar** | [Linux](#linux) con `apt`; [macOS](#macos-27-o-posterior-apple-silicon) con `.pkg` o `.dmg` |
| **Aprender a usarlo** | [Documentación paso a paso](https://juanfrang.github.io/Penguin-cpp/manual/guide/es/index.html), en español e inglés |
| **Licencia** | GPL-2.0 o posterior |

## Qué ofrece

- **Editor** con resaltado, temas claros y oscuros, plegado, navegador de clases y autocompletado con un analizador de C++ propio.
- **Compilar y ejecutar** con gcc/g++ en Linux y clang en macOS. Cada error lleva a su línea.
- **Estándar de C++ a elegir** en la barra: C++11, 14, 17, 20 y 23, los que acepte tu compilador. Por defecto, C++17 en todos los sistemas. Se guarda con cada proyecto.
- **Las bibliotecas de clase, sin Wine:** `graphics.h` (las 114 funciones de BGI y WinBGIm), `conio.h`, `conio2.h`, `system("pause")` y `system("cls")`, `itoa`, `strrev`, `strupr`, `strlwr`, `stricmp` y `bits/stdc++.h` funcionan en [programas propios de macOS y Linux](Compat/native/README.md).
- **Depurar** con gdb en Linux y lldb en macOS: puntos de parada, variables, pila, registros y adjuntarse a un programa abierto. **Perfil** con el tiempo de cada función.
- **Proyectos `.dev`** y 14 plantillas: consola, bibliotecas, OpenGL y ventanas de Windows, entre otras.
- **Modo clase** (Mayús-F11): agranda a la vez el editor, los mensajes y la consola para el proyector, y otro clic lo devuelve todo.
- **Exportar para otro equipo:** un `.zip` con las fuentes, un Makefile y una guía para macOS, Windows o Linux.
- **Programas Windows** desde Linux o macOS, con el compilador y el motor incluidos (experimental): `windows.h`, recursos `.rc`, depuración y perfil. El IDE no necesita Wine; solo lo usan esos programas.
- **32 idiomas**, con variantes de español de España y de Colombia. Formateo de código, impresión y PDF, y actualización desde el menú Ayuda.

Cada programa tiene su destino (macOS, Linux o Windows). Penguin lo pregunta una vez cuando hace falta y lo recuerda.

### Lo que no hace

- No promete compatibilidad total con Windows. `windows.h` siempre necesita el entorno Windows, y las diferencias de `graphics.h` con WinBGIm están [en su lista](Compat/GRAPHICS-H.md).
- En macOS no se ejecutan programas Windows de 32 bits, ni hay versión para Mac con Intel.
- No hay paquete para Linux ARM ni versión para Windows: allí ya está Dev-C++.
- Los paquetes de macOS no tienen firma Developer ID ni notarización.

## Instalación

### Linux

Validado en **Ubuntu 24.04 / Linux Mint 22, amd64**. Una sola vez, agrega el repositorio y su clave:

```bash
curl -fsSL https://juanfrang.github.io/Penguin-cpp/penguin-cpp.gpg | sudo tee /usr/share/keyrings/penguin-cpp.gpg > /dev/null
echo "deb [signed-by=/usr/share/keyrings/penguin-cpp.gpg] https://juanfrang.github.io/Penguin-cpp stable main" | sudo tee /etc/apt/sources.list.d/penguin-cpp.list
sudo apt update
```

Después se instala como cualquier programa:

```bash
sudo apt install penguin-cpp
```

`apt` instala también gcc, g++, make, gdb, astyle, clang-format y el motor para programas Windows. Penguin aparece en el menú, en *Programación* y *Educación*, y se abre desde una terminal con `penguin-cpp`.

Sin agregar el repositorio, descarga los dos `.deb` de [Releases](https://github.com/JuanFranG/Penguin-cpp/releases/latest) y ejecuta:

```bash
sudo apt install ./penguin-cpp_*_amd64.deb ./penguin-windows-runtime_*_amd64.deb
```

Para desinstalarlo:

```bash
sudo apt remove penguin-cpp
```

La configuración queda en `~/.config/penguin-cpp` y las plantillas propias en `~/.local/share/penguin-cpp`.

### macOS 27 o posterior (Apple Silicon)

| Archivo de [Releases](https://github.com/JuanFranG/Penguin-cpp/releases/latest) | Qué trae |
|---|---|
| `Penguin-cpp-<versión>-COMPLETE-UNSIGNED.pkg` | El IDE y el entorno Windows (LLVM-MinGW, GNU Make y Wine ARM64/FEX). Experimental |
| `Penguin-cpp-<versión>-COMPLETE-UNSIGNED.dmg` | Lo mismo, para arrastrar a Aplicaciones |
| `Penguin-cpp-<versión>-arm64.dmg` | Solo el IDE nativo |

Para instalar **solo el IDE nativo**, esta línea descarga la última versión y, si faltan, pide las Command Line Tools de Apple:

```bash
curl -fsSL https://juanfrang.github.io/Penguin-cpp/install-macos.sh | bash
```

Como la app no está firmada por un desarrollador de Apple, la primera vez hay que abrirla, cerrar el aviso y pulsar *Abrir igualmente* en *Configuración del Sistema > Privacidad y seguridad*.

El paquete completo prepara su entorno Windows la primera vez que se abre: compila y ejecuta una prueba y muestra «Entorno listo». No usa Rosetta ni pide rutas. Para desinstalar, mueve **Penguin cpp.app** a la Papelera; la configuración y el entorno quedan en `~/Library/Application Support/penguin-cpp`. Detalles: [validación del paquete](packaging/QA-pkg-macos.md) y [qué componentes lleva y cuáles se excluyen](Compat/REDISTRIBUTION.md).

### Actualizar

**Ayuda → Buscar actualizaciones…** consulta la última versión publicada y la instala tras pedir que guardes tu trabajo. En Linux usa `apt` en una terminal; en macOS descarga el DMG de la misma edición, comprueba su integridad y conserva la copia anterior si algo falla. En Linux también vale `sudo apt update` seguido de `sudo apt install --only-upgrade penguin-cpp`.

## Ejemplos

- [Primeros programas](Manual/examples/first-steps/) y un [proyecto con cabeceras](Manual/examples/header-project/).
- [Consola nativa](Manual/examples/native-console/) y [gráficos con `graphics.h`](Manual/examples/windows-graphics/): el mismo código sirve en los tres sistemas.
- [Recursos `.rc`](Manual/examples/windows-resources/), [Pong y Tetris con GLSL y música](Manual/examples/windows-games/README.md) y [Snake de terminal](Manual/examples/windows-console-matrix/README.md), para el entorno Windows.

## Versiones

| Versión | Cambios principales |
|---|---|
| [0.6.4](RELEASE_NOTES_0.6.4.md) | Estándar de C++ en la barra, funciones de siempre nativas, modo clase, plantillas de Windows modernas, iconos coherentes y Linux con el aspecto de macOS. |
| [0.6.3](RELEASE_NOTES_0.6.3.md) | `graphics.h`, `conio.h` y `system("pause")` nativos, destino por programa, exportar para otro equipo, recursos `.rc` y perfil con tiempos. |
| [0.6.2](RELEASE_NOTES_0.6.2.md) | `graphics.h` completo y depuración de programas Windows. |
| [0.6.1](RELEASE_NOTES_0.6.1.md) | `pause` en Windows y `conio2.h`. |
| [0.6.0](RELEASE_NOTES_0.6.0.md) | Revisión de la interfaz, juegos de ejemplo y herramientas cancelables. |

Las anteriores están en [Releases](https://github.com/JuanFranG/Penguin-cpp/releases) y en [ROADMAP.md](ROADMAP.md).

## Compilar desde el código

En Linux, con Lazarus 3.0 y Free Pascal 3.2.2 (Ubuntu 24.04 / Linux Mint 22):

```bash
sudo apt install lazarus fpc g++ gdb make git python3 lcl-qt5-3.0 libqt5pas-dev
git clone https://github.com/JuanFranG/Penguin-cpp.git
cd Penguin-cpp
lazbuild -B --ws=qt5 Source/penguin-cpp.lpi
./penguin-cpp
```

Las bibliotecas nativas (`graphics.h`, `conio.h`) se compilan aparte con `Compat/native/build-library.sh` y `Compat/native/build-graphics.sh`. El paquete se arma con `packaging/build-deb.sh`.

En macOS hacen falta Free Pascal 3.2.4 y Lazarus 3.8 (la 3.2.2 no enlaza programas Cocoa con el enlazador actual de Apple):

```bash
LAZBUILD="ruta/a/lazbuild --lazarusdir=ruta/a/lazarus --compiler=ruta/a/fpc" packaging/build-macos.sh
```

## Documentos del repositorio

| Para | Empieza por |
|---|---|
| Entender el código | [ARCHITECTURE.md](ARCHITECTURE.md) y el [índice de unidades](docs/architecture/UNITS.md) |
| Saber qué está hecho y qué falta | [PENDIENTES.md](PENDIENTES.md), [ROADMAP.md](ROADMAP.md) y el [plan de la 0.7.0](docs/PLAN-0.7.0.md) |
| La compatibilidad con Windows | [Bibliotecas nativas](Compat/native/README.md), [`graphics.h`](Compat/GRAPHICS-H.md) y [modo Windows](Compat/WINDOWS-MODE.md) |
| Empaquetar y publicar | [packaging/README.md](packaging/README.md) y la [validación de la 0.6.4](packaging/QA-0.6.4.md) |
| Reportar un fallo de seguridad | [SECURITY.md](SECURITY.md) |
| Asistentes de IA | [AGENTS.md](AGENTS.md) para trabajar en el código; [llms.txt](packaging/site/llms.txt) para saber cuándo sirve Penguin a una persona y cómo instalarlo |

Los documentos `QA_*.md`, `packaging/QA-*.md` y `RELEASE_NOTES_*.md` de versiones anteriores son registros de su fecha y no se actualizan.

---

## Objetivo

Penguin cpp tiene **propósitos educativos y de divulgación**:

- **Para aprender y enseñar.** Estudiantes y docentes tienen en Linux y en macOS la misma herramienta que se usa en muchas aulas con Windows, sin configuraciones complicadas.
- **Para divulgar.** Muestra que un IDE clásico de Windows puede pasar a otros sistemas como software libre, y documenta cómo se hizo: cada fase está en [ROADMAP.md](ROADMAP.md) y en el historial de commits.

## Autor

**Juan Francisco Gonzalez Pacheco**: Ingeniería de Sistemas, Universidad
del Magdalena.

El proyecto se ha desarrollado con la asistencia de modelos de inteligencia
artificial: **Claude Opus 5.5**, de Anthropic, y **Chat GPT 6.1 Sol**, de
OpenAI. Esta asistencia ha acompañado el trabajo de portabilidad, revisión,
pruebas, empaquetado y documentación; la autoría y las decisiones del proyecto
corresponden a Juan Francisco Gonzalez Pacheco.

## Origen

Penguin cpp parte del código de **Embarcadero Dev-C++**
(<https://github.com/Embarcadero/Dev-Cpp>), que a su vez continúa a
**Orwell Dev-C++** y a **Bloodshed Dev-C++**
(<https://www.bloodshed.net/devcpp.html>). El proyecto original solo funciona
en Windows y está hecho con Delphi.

Para llevarlo a Linux y macOS se pasó a **Lazarus y Free Pascal** y se
sustituyeron las dependencias exclusivas de Windows del IDE. El historial
completo del proyecto original se conserva en este repositorio. Sus notas de versión están en
[NEWS.txt](NEWS.txt).

## Licencia

Penguin cpp es software libre bajo la **GNU General Public License, versión 2
o posterior** ([LICENSE](LICENSE)), la misma licencia del código del que
parte.

## Créditos

- **Bloodshed Dev-C++**: Colin Laplace y colaboradores.
- **Orwell Dev-C++**: Johan Mes y colaboradores.
- **Embarcadero Dev-C++**: Embarcadero Technologies y colaboradores.
- [Lazarus](https://www.lazarus-ide.org/) y [Free Pascal](https://www.freepascal.org/):
  la LCL y el componente de edición SynEdit.
- [Artistic Style](https://astyle.sourceforge.net/): formateo de código.
- Temas [Monokai](https://github.com/rbardini/devcpp-monokai) y
  [Monokai Fresh](https://github.com/sspathare97/devcpp-monokai_fresh).
- Fuentes Heebo, Source Code Pro y Liberation (SIL Open Font License).

## Aviso sobre marcas

Penguin cpp es un proyecto independiente. **No está afiliado a Embarcadero
Technologies ni cuenta con su respaldo.** "Embarcadero" y "Delphi" son marcas
registradas de sus dueños. Aquí se nombran solo para indicar de dónde viene
el código.
