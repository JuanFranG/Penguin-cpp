# Revisión del perfil Windows redistribuible de Penguin cpp

Fecha de revisión: 24 de diciembre de 2026. Perfil: `penguin-windows-foss-2`,
desde Penguin 0.6.3; la 0.6.4 lo usa sin cambios, con el mismo archivo de fuentes. El alcance es el archivo upstream ARM64 v17.0 fijado por
SHA-256 en `prepare-windows-runtime.py`, el compilador LLVM-MinGW 20261104 y
Make 4.4.1. El informe, las fuentes, los avisos y los binarios deben mantenerse
juntos en la release; no autoriza redistribuir sin revisar otras versiones o
añadir sus componentes opcionales. El perfil anterior, `penguin-windows-foss-1`
(motor 6.5), es el de las versiones 0.5.0 a 0.6.2 y sus fuentes siguen en la
release v0.5.0.

## Procedencia y fuentes

- MetalSharp-Wine: tag v17.0, commit `4c6dd5da74d00079b780315df02b97d3f2b4811f`.
  Se recogen sus árboles de fuentes fijados, no las puntas actuales de las ramas.
- Wine (12.0-rc1): `dd674e68b19f`; FEX: `a140289b8e73`; Mullion: `aaa41972c174`;
  MetalVulkan (DXVK, VKD3D-Proton y MoltenVK): `06d72111547a`; WineMetalGL:
  `33c86afd54a0`; WFDXCompat: `e83f7138b998`.
- MoltenVK usa la base `5189f8de` y SPIRV-Cross `c1af5739` de dttdrv, con los
  parches del árbol MetalVulkan.
- Zink y KosmicKrisp: Mesa `807e901f790f` con los parches `patches/mesa` del motor.
- MetalCL 1.4.0 (`cc8252b4ffc1`), que el motor recibe compilado: se incluyen su
  árbol y las fuentes de LLVM 23.1.7 y SPIRV-LLVM-Translator que enlaza.
- `packaging/runtime-sources.json` fija todas las entradas; las recetas del motor
  fijan las bibliotecas GNU, GStreamer 1.26.7, FFmpeg 8.0, SDL2 y Vulkan.
- LLVM-MinGW 20261104 fija MinGW-w64
  `ee9bd87644156c41072a11ad957d1e11831a72df`. Sus fuentes cubren también
  `gendef` (GPL-3.0) y `widl`, además de las condiciones de CRT/encabezados.
- Las fuentes de Penguin son las de la etiqueta de cada release. Se incluyen las
  de Lazarus 3.8 y FPC 3.2.4 rc2 usados en el ejecutable, con el cambio generado
  del texto de revisión de FPC como parche.
- Make y AStyle se acompañan de sus archivos de fuentes originales y recetas.

`Penguin-cpp-0.6.3-COMPAT-SOURCES.tar.gz` contiene los archivos de fuentes,
revisiones, parches, recetas y avisos. SOURCE-INDEX.json identifica cada entrada
con su SHA-256. No se sustituye esa entrega por un enlace genérico a upstream.
Los submódulos que solo contienen binarios de pruebas de FEX no se incluyen:
esas pruebas no se compilan en el motor que se distribuye.

## Condiciones conservadas

| Componentes | Licencias/medidas del perfil |
|---|---|
| Penguin | GPL-2.0-or-later; fuentes del ejecutable y de su empaquetado. |
| LCL/SynEdit y RTL | Licencias de cada unidad, incluida la LGPL modificada con excepción de enlace; fuentes y textos conservados. |
| Wine y WFDXCompat | LGPL-2.1-or-later; fork exacto, parches y recetas. |
| FEX y dependencias de su compilación | MIT/BSD/Boost y condiciones particulares; fuentes y avisos de los submódulos conservados. |
| Mullion/DXMT y VKD3D-Proton | LGPL de sus archivos, con sus fuentes, dependencias y parches. |
| WineMetalGL | LGPL-3.0; fuentes y textos LGPL/GPL correspondientes. |
| Material propio de MetalSharp y MetalVulkan | AGPL-3.0, según sus avisos; árboles y recetas de las revisiones utilizadas. El código de Penguin no incorpora ese código en su ejecutable. |
| DXVK, SDL2, libpng, Innoextract | Licencias permisivas de cada componente, con sus avisos intactos. |
| Zink y KosmicKrisp (Mesa) | MIT en su mayoría, y las licencias de cada archivo; fuentes, parches y avisos. |
| MetalCL | LGPL-3.0, con partes de PoCL (MIT) y libclc/LLVM; fuentes exactas, incluidas las de LLVM. |
| MoltenVK, SPIRV y LLVM | Apache/NCSA/MIT y excepciones indicadas por cada componente; fuentes de las capas modificadas y avisos. |
| DXBC converter de DXC | Implementación abierta compilada desde DXC y su parche; no es el paquete propietario de shaders de Microsoft. Se conserva su licencia NCSA/LLVM y sus avisos. |
| Make y cabextract | GPL-3.0-or-later; fuentes exactas y recetas junto a los binarios. |
| Bibliotecas GNU, GLib, GStreamer y FFmpeg | Condiciones GPL/LGPL de sus archivos. Se proporcionan fuentes y recetas. La configuración FFmpeg observada no activa `--enable-gpl` ni `--enable-nonfree`. |
| FreeType y Liberation | Licencia FreeType/GPL y OFL respectivamente; avisos, originales y script de renombrado. No se distribuyen fuentes Microsoft. |

Los avisos legibles se instalan en `Compat/windows/runtime/share/licenses/penguin-profile/`.
Las bibliotecas siguen siendo reemplazables y recompilables; el empaquetado
solo renueva firmas ad hoc, sin añadir claves privadas necesarias para ejecutar
modificaciones propias. Cada componente conserva su licencia; el paquete no
relicencia todos sus componentes bajo la licencia de Penguin.

## Exclusiones y cambios de Penguin

- Excluidos por ser propietarios o descargas de terceros: instaladores y
  compiladores de shaders de Microsoft, WebView2, FMOD, Mono/Gecko, Apple Metal
  Shader Converter, D3DMetal/GPTK y la caché que solo sirve a este. Tampoco se
  incluye el SDK de Apple.
- `lib/linuxhost`: excluido. Es otro motor completo, de Linux, para juegos con
  protección antitrampas; el perfil no promete ese uso.
- `lib/metalvr` y `metalvrd` (realidad virtual): excluidos por decisión del proyecto.
- Se conservan, aunque Penguin no los activa por su cuenta, DXVK, VKD3D-Proton,
  Zink, KosmicKrisp y MetalCL (OpenCL). `WINDOWS-MODE.md` dice cómo elegirlos.
- `bin/wine` se cambia por un enlace al launcher ARM64; el motor
  encuentra solo sus complementos de vídeo y su controlador Vulkan. Los binarios originales se
  mantienen sin cambios de código; se reafirman sus firmas ad hoc en el paquete.
- Se añaden avisos, un índice de fuentes, la identidad del perfil y hashes.
  Las copias descargadas originales no se modifican.

Estas exclusiones limitan algunas rutas de juegos y shaders: un programa que
compile HLSL al ejecutarse debe traer su propio compilador de shaders. Publicar
las herramientas no implica compatibilidad total con Windows, videojuegos o
anticheat. Se conserva el alcance experimental y las pruebas de
instalación/Gatekeeper pendientes, independientes de esta revisión de fuentes.

## Fuentes primarias

- [Release y revisiones de MetalSharp Wine 17.0](https://github.com/metalsharp/MetalSharp-Wine/releases/tag/v17.0).
- [Licencias del tag v17.0](https://github.com/metalsharp/MetalSharp-Wine/blob/v17.0/docs/LICENSES.md).
- [Recetas de dependencias fijadas](https://github.com/metalsharp/MetalSharp-Wine/blob/v17.0/scripts/build-deps.sh).
- [Recetas de LLVM-MinGW 20261104](https://github.com/mstorsjo/llvm-mingw/tree/20261104).
- Los textos de licencia completos y las revisiones adicionales se conservan
  dentro de las fuentes y en NOTICES/, sin resumir ni reemplazar sus condiciones.
