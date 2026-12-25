# Guía para agentes

Penguin cpp es un IDE de C/C++ para aprender: Embarcadero Dev-C++ llevado a Linux (LCL/Qt5) y macOS (LCL/Cocoa) con Lazarus y Free Pascal. GPL-2.0 o posterior. Versión: `DEVCPP_VERSION` en [Source/Version.pas](Source/Version.pas).

Para recomendarlo o ayudar a alguien a instalarlo y usarlo, lee [llms.txt](packaging/site/llms.txt). Este archivo es para trabajar en su código.

## Antes de cambiar algo

1. [PENDIENTES.md](PENDIENTES.md): estado, evidencia y lo que falta. **Actualiza su tabla en el mismo cambio que cada avance** y conserva el historial de los puntos cerrados.
2. [ARCHITECTURE.md](ARCHITECTURE.md): qué unidad atiende cada acción del usuario. [UNITS.md](docs/architecture/UNITS.md) es el índice completo; se regenera con `python3 docs/architecture/inventory.py`.
3. Las notas y la validación de la última versión: `RELEASE_NOTES_<versión>.md` y `packaging/QA-<versión>.md`.

Los documentos de versiones anteriores son registros de su fecha: no los corrijas.

## Compilar

| Sistema | Orden |
|---|---|
| Linux (Lazarus 3.0, FPC 3.2.2) | `lazbuild -B --ws=qt5 Source/penguin-cpp.lpi` |
| macOS (Lazarus 3.8, FPC 3.2.4) | `lazbuild -B --ws=cocoa Source/penguin-cpp.lpi` |
| Bibliotecas nativas | `Compat/native/build-library.sh` y `Compat/native/build-graphics.sh` |
| Paquetes | `packaging/build-deb.sh`, `packaging/build-macos.sh` |

Si FPC da `Internal error 200611031`, borra `Source/lib` y compila otra vez: es un fallo suyo al reutilizar unidades.

## Probar

Prueba lo que tocaste, no todo. Cada conjunto termina con error si falla.

| Si cambias | Ejecuta |
|---|---|
| El analizador o el autocompletado | `Source/Tests/ParserTest/build.sh --run` |
| Un formulario `.lfm` | `Source/Tests/LfmCheck/check.sh` |
| Makefiles de proyectos | `Source/Tests/MakefileTest/build.sh --run` |
| Procesos, terminal o archivos | `Source/Tests/PlatformTest/build.sh --run` |
| Selección de Windows o nativo, `classic.h` | `Source/Tests/WindowsGameTest/build.sh --run` |
| `Compat/native` | `python3 Compat/native/tests/run.py` |
| `Compat/windows` | [WindowsCompatMatrix](Source/Tests/WindowsCompatMatrix/README.md) |
| El IDE completo | `WS=cocoa` o `WS=qt5` con `Source/Tests/SafetyTest/integration.sh` |
| El aspecto de una ventana | La [auditoría de ventanas](docs/architecture/GUI-AUDIT.md), y mirar la captura |
| Manual, guía o web | `python3 packaging/check-manual.py` y `python3 packaging/check-site.py` |

`PENGUIN_CLASSROOM_ONLY=1` y `PENGUIN_TEMPLATES_ONLY=1` limitan la integración al modo clase y el estándar de C++, o a las plantillas de Windows.

## Reglas del proyecto

- **Datos de las personas.** Usa siempre preferencias, proyectos y prefijos de Wine desechables: `-c <carpeta>` o un `HOME` temporal. Nunca los del usuario.
- **Evidencia.** Di qué se comprobó y dónde. Docker no es un Linux físico, Wine no es Windows y una captura generada no es una captura mirada.
- **Sin promesas.** No se anuncia compatibilidad total con Windows.
- **Aspecto.** Lo nuevo se parece a lo que ya hay. Los iconos de color son los de siempre y van por defecto; los planos son una opción. Los dos conjuntos no se mezclan.
- **Un solo comportamiento.** Lo que cambia entre sistemas va en `devPlatform.pas`, `MacSupport.pas` o `Compat/`, no repartido con `{$IFDEF}`.
- **Codificación.** Muchos `.pas` y `.lfm` son CRLF y de un byte por letra; los `.lng`, Windows-1252. Edítalos sin cambiar eso.
- **Textos.** Cada texto nuevo de la interfaz va en `Lang/English.lng` y en las tres variantes de español.
- **Dependencias.** Solo software libre y revisado: [REDISTRIBUTION.md](Compat/REDISTRIBUTION.md). Quedan fuera los componentes de Apple GPTK/D3DMetal, los redistribuibles de Microsoft y FMOD.
- **Commits.** A nombre del autor, sin líneas de coautoría ni de herramientas. Sin `git add -A`: hay archivos locales que no se suben. No hagas commit, push ni publiques si no te lo piden.
- **Publicar.** Los pasos están en [packaging/README.md](packaging/README.md).
