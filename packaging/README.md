# Paquete `.deb` y repositorio APT

Esta carpeta tiene todo lo que hace falta para el paquete de Linux:

| Archivo | Qué es |
|---|---|
| `build-deb.sh` | Compila el IDE y arma `build/deb/penguin-cpp_<versión>_amd64.deb`; lo revisa con lintian |
| `build-linux-runtime.py` | Reempaqueta WineHQ 11 privado para APT y reúne sus fuentes exactas |
| `prepare-linux-toolchain.sh` | Integra LLVM-MinGW/UCRT 20261104 oficial, verificado por SHA-256; amd64 |
| `control.in`, `copyright`, `changelog`, `lintian-overrides` | Datos del paquete |
| `penguin-cpp.desktop`, `penguin-cpp.xml`, `icons/` | Entrada del menú y tipo de archivo `.dev` |
| `penguin-cpp.1`, `penguin-cpp.es.1` | Páginas de manual |
| `update-apt-repo.sh`, `apt-repo-index.html` | Arman y firman el repositorio APT |
| `guide/*.md`, `build-guide.py` | Textos de la documentación paso a paso y su generador (`Manual/guide/`) |
| `build-offline-manual.py` | Copia el manual sin imágenes para los paquetes; las capturas quedan en la web |

El CI arma el paquete en cada cambio, lo instala, lo desinstala y prueba el
repositorio APT con una clave desechable. Publicar una versión lo hace
`.github/workflows/release.yml`.

## Preparación (una sola vez)

Lo hace el responsable del paquete en su equipo con Linux.

1. **Crear la clave que firma el repositorio.** `apt` comprueba con ella que
   los paquetes vienen de este proyecto:

   ```bash
   gpg --batch --pinentry-mode loopback --passphrase '' --quick-gen-key "Penguin cpp <jfgonzalez@unimagdalena.edu.co>" ed25519 sign never
   gpg --list-secret-keys --keyid-format long
   ```

   La segunda orden muestra la huella de la clave (40 caracteres). En lo que
   sigue, `HUELLA` es esa huella.

2. **Guardar una copia de la clave privada** fuera del equipo (una memoria
   USB, un gestor de contraseñas). Si se pierde, hay que crear otra y cada
   usuario tendría que volver a agregar la clave nueva:

   ```bash
   gpg --armor --export-secret-keys HUELLA > penguin-cpp-clave-privada.asc
   ```

   Ese archivo no se sube nunca al repositorio.

3. **Dársela al CI como secreto.** En GitHub: *Settings → Secrets and
   variables → Actions → New repository secret*, con el nombre
   `APT_SIGNING_KEY` y como valor todo el contenido de
   `penguin-cpp-clave-privada.asc`. Con la herramienta `gh` es:

   ```bash
   gh secret set APT_SIGNING_KEY --repo JuanFranG/Penguin-cpp < penguin-cpp-clave-privada.asc
   ```

## Publicar una versión

1. Poner el número de versión en `Source/Version.pas` (`DEVCPP_VERSION`) y
   una entrada nueva al principio de `packaging/changelog`.
2. Subir esos cambios a `main` y crear la etiqueta de la versión:

   ```bash
   git tag v0.1.0
   git push origin v0.1.0
   ```

3. El flujo *Release* compila y crea un **borrador** con el `.deb` y el programa
   con sus símbolos. Agrega el paquete firmado a APT en `gh-pages`.
   Adjuntar los paquetes macOS, fuentes, avisos y sumas SHA-256; publicar el
   borrador solo después de comprobar todos los artefactos y los workflows.
   Cada versión necesita `RELEASE_NOTES_<versión>.md` con cambios, validación
   y límites; `check-release.py` verifica esa política.
4. **Solo la primera vez:** en GitHub, *Settings → Pages → Build and
   deployment*, elegir *Deploy from a branch*, la rama `gh-pages` y la
   carpeta `/ (root)`. Al rato el repositorio queda en
   <https://juanfrang.github.io/Penguin-cpp/>.

## Leer un informe de errores

El `.deb` lleva el programa sin símbolos, así que las trazas de
`penguin-cpp-errores.txt` son direcciones. Con el archivo
`penguin-cpp_<versión>_amd64_symbols` del Release de esa versión:

```bash
addr2line -f -C -e penguin-cpp_0.1.0_amd64_symbols 0x9BA4B9 0x52EE0D
```

## Validación del paquete macOS

`build-macos-pkg.py` construye un `.pkg`, sin instalarlo ni subirlo automáticamente. El perfil completo revisado se publica en GitHub. Requiere una app enlazada y declarada para macOS 27.0/ARM64.
Acepta `--app`, `--toolchain` (LLVM-MinGW existente) y `--output`. Conserva las
licencias del compilador y rechaza una app que ya contenga un runtime Windows
sin auditar. No acepta acuerdos ni descarga componentes.

La app se prepara con `build-macos.sh --app-only`; `--no-build` reutiliza un
binario ya compilado y comprueba su destino mínimo. La opción habitual sigue
produciendo el DMG. Véanse las pruebas, límites y requisitos de redistribución
en [QA-pkg-macos.md](QA-pkg-macos.md).

### Paquete completo y configuración automática

`build-macos-pkg.py` exige por defecto el compilador LLVM-MinGW, el motor curado
y GNU Make. Busca las versiones preparadas en `build/` o acepta las rutas
explícitas `--toolchain`, `--runtime` y `--tools`. Si falta un componente,
falla antes de crear el instalador. `--native-only` permite explícitamente el
paquete de validación que solo contiene el IDE, usado por CI.

El paquete completo coloca las herramientas dentro de `Penguin cpp.app`,
con sus avisos, y crea `Compat/windows/environment.json`. La primera apertura
comprueba la compilación y ejecución; no pide rutas ni instala herramientas
globales. El diálogo muestra el estado del entorno. Las rutas personalizadas
y GPTK quedan en Opciones avanzadas; Usar entorno incluido recupera los valores
del bundle. Para distribución pública exige `--publishable --source-bundle <archivo>`: comprueba el SHA-256 de las fuentes y que el manifiesto del motor coincide con `Compat/redistribution-lock.json`. Rechaza componentes opcionales excluidos. La firma Developer ID y notarización siguen pendientes; el perfil público está etiquetado como experimental y sin firmar.

`prepare-windows-runtime.py` saca el motor de su archivo original, comprueba su huella y quita lo que no se distribuye. `collect-runtime-sources.py` recoge las fuentes que fija `runtime-sources.json`; `assemble-compat-sources.py --out <carpeta>/Penguin-cpp-<versión>-COMPAT-SOURCES` verifica sus huellas, crea ese archivo de fuentes con recetas, parches y avisos, y actualiza `Compat/redistribution-lock.json`. El archivo se sube a mano a la release en borrador antes de lanzar «Complete macOS release», que prepara el motor y lo comprueba todo. No basta volver a empaquetar el archivo upstream completo. Véase [el informe](../Compat/REDISTRIBUTION.md) y [la validación](QA-pkg-macos.md).

El mismo paquete se instala desde Terminal con:

```sh
sudo installer -pkg /ruta/al/paquete-completo.pkg -target /
open -a "Penguin cpp"
# También se puede iniciar directamente el ejecutable:
"/Applications/Penguin cpp.app/Contents/MacOS/penguin-cpp"
```

La preparación inicial se ejecuta al iniciar la aplicación, con el usuario
actual, tanto mediante Finder como desde Terminal. No se inicia Wine como
root durante Installer. Si falta un componente de un paquete completo,
Penguin lo avisa y exige reinstalar el paquete completo; no omite la
comprobación silenciosamente. La compilación Windows vuelve a comprobar
el entorno y se cancela si la preparación falla o se cancela.

## Desinstalar en macOS

Cierra Penguin y mueve `/Applications/Penguin cpp.app` a la Papelera. El
compilador y el motor incluidos se eliminan con la app, sin desinstalar paquetes
por separado. La configuración y el prefix privado se conservan en
`~/Library/Application Support/penguin-cpp`. Borrar esa carpeta es opcional y
elimina también los programas y datos guardados dentro del entorno Windows.
El recibo de Installer no ejecuta una desinstalación por sí solo.


## Notas y publicación de cada versión

Antes de etiquetar, actualizar `DEVCPP_VERSION`, la primera entrada de
`packaging/changelog` y `RELEASE_NOTES_<version>.md`. Las notas deben incluir
cambios, validación y límites/pendientes; `python3 packaging/check-release.py`
lo comprueba en los tres workflows. En las notas de GitHub Releases, mantener cada párrafo y cada elemento de lista en una sola línea: GitHub conserva los saltos manuales y el navegador debe ajustar el texto al ancho disponible. Los enlaces de Acerca de apuntan a la
versión instalada y Actualizaciones muestra la publicación detectada.

El workflow Release prepara una publicación **en borrador**. Tras completar los
checks Linux/macOS y subir todos los paquetes y hashes, publicar ese borrador.
Así el botón de actualizar no anuncia una versión que todavía carece de DMG
completo. El artefacto macOS completo debe contener `console-startup.c`, su
licencia, toolchain, Make, runtime y manifiesto; el DMG nativo conserva su canal.

## Compilador Windows incluido en Linux

El `.deb` amd64 contiene el LLVM-MinGW UCRT oficial completo en
`/usr/lib/penguin-cpp/windows-toolchain`, con sus licencias y enlaces originales. Se omiten los metadatos libtool `.la`
con rutas de la máquina de compilación y `lldb-mi`, que no participa en la
compilación/ejecución ni en el depurador nativo de Penguin.
La ruta de recursos apunta allí y la detección automática lo prefiere al MinGW
antiguo del sistema. El SHA-256 y la versión están fijados en
`prepare-linux-toolchain.sh`. La descarga ocurre al construir el paquete,
no con privilegios de administrador al instalarlo. Wine y Make son dependencias
APT. El motor WineHQ 11 reside en un paquete privado separado, con sus fuentes
y recetas originales; no instala alternativas globales ni reemplaza el Wine del
sistema. Actualizar Penguin incorpora el compilador y las dependencias necesarias.
ARM Linux requiere validar otro motor de traducción y no recibe este binario x64.

El runtime Linux parte de los binarios oficiales WineHQ 11 para Ubuntu noble;
el lock fija cada entrada por SHA-256. Se conservan sus fuentes originales y
recetas Debian en la release. Se omiten herramientas/archivos de desarrollo y
se retiran únicamente las secciones de depuración PE para distribuir el motor
por APT; código, recursos y datos de desenrollado se conservan. No instala
alternativas globales. Las dependencias corresponden a Ubuntu 24.04/Mint 22;
otras distribuciones requieren validación independiente.

## Orden de una publicación

1. Versión, `changelog`, notas, QA, documentos, capturas y web. `check-release.py`, `check-manual.py` y `check-site.py` en verde.
2. Commit en `main` y esperar los tres flujos. No uses `[skip ci]` en el commit que se etiqueta.
3. Etiqueta `v<versión>`: *Release* compila el `.deb`, actualiza el repositorio APT y crea el borrador. La web se publica en ese mismo paso.
4. Subir al borrador `Penguin-cpp-<versión>-arm64.dmg` (del flujo Cocoa de la etiqueta), las fuentes, los ejemplos y los avisos. Si el motor cambia, también su archivo de fuentes nuevo; si no, el paso 5 toma el que nombra `Compat/redistribution-lock.json` de la release donde está.
5. Lanzar *Complete macOS release* desde `main`: añade el `.pkg` y el DMG completo.
6. `SHA256SUMS.txt`, comprobar y publicar el borrador.

## PKG y DMG completos desde Actions

`Complete macOS release` se ejecuta manualmente sobre un borrador existente.
El archivo de fuentes del entorno Windows que nombra `Compat/redistribution-lock.json`
tiene que estar en la release que dice su campo `source_release`; si es nuevo, en este borrador. Descarga el DMG nativo de la versión, el motor desde su release original,
y LLVM-MinGW y Make del PKG 0.5.0, todo verificado por SHA-256; el IDE y sus recursos salen
de la versión nueva. El constructor existente valida el perfil, ensambla el PKG,
y el flujo extrae esa misma app para el DMG. Verifica firmas, fuentes de consola
y un self-test real; sube paquetes, fuentes, manifiesto y hashes al borrador. Se lanza desde `main`.
No publica el borrador. Si cambia el perfil de dependencias, debe actualizarse
su base revisada; el archivo de fuentes antiguo no pasa un lock distinto.
