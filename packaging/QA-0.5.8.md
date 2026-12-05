# Validación local de Penguin cpp 0.5.8

Revisión del 4 de diciembre de 2026. Los artefactos se generaron en build/release-0.5.8 a partir de la copia de trabajo.

| Artefacto o recorrido | Resultado |
|---|---|
| DMG nativo | Integridad hdiutil correcta. App arm64, versión 0.5.8, mínimo macOS 26.0 y firma ad hoc verificada. |
| PKG completo | Generado con runtime-reviewed, perfil penguin-windows-foss-1 y archivo de fuentes fijado. App extraída con firma verificada. Compilación y ejecución del self-test Windows correctas con un prefijo nuevo. |
| DMG completo | Generado desde la app extraída del PKG completo. Integridad hdiutil correcta. |
| Actualización macOS | Sobre copias temporales, el instalador reemplazó 0.5.7 completa por 0.5.8 completa. Al recibir el DMG nativo conservó 0.5.7 completa. Transporte de descarga simulado, bundles y herramientas del sistema reales. |
| DEB amd64 | IDE y runtime privado construidos. Instalados con dpkg en Ubuntu 24.04 amd64 bajo Docker sobre Apple Silicon. APT comprobó las dependencias y la app instalada arrancó como usuario sin privilegios. |
| Integridad de instalación Linux | Los archivos presentes pasan dpkg -V. El contenedor excluye documentación y manpages mediante su configuración dpkg. Esos documentos sí están en los DEB. |
| Lintian | Salida 0 con --fail-on error. Cero errores y 34 advertencias, incluidas advertencias de componentes Wine/LLVM, formato del changelog upstream y una línea larga del changelog de Penguin. |
| Fuentes del IDE | Archivo con código, pruebas y documentos de arquitectura y seguimiento. Incluye los archivos nuevos de la revisión y excluye los resultados locales de compilación. |
| Documentación | Validadores de release, manual y web correctos. |

APT rechazó la instalación local con --no-download indicando un pathname no absoluto, incluso al suministrar rutas absolutas. La instalación se verificó con dpkg y apt-get check. El recorrido de actualización APT publicado requiere validar el repositorio con la nueva versión.

La primera selección del runtime macOS por defecto fue rechazada por contener lib/linuxhost. El PKG final utiliza explícitamente runtime-reviewed y supera las comprobaciones del perfil y sus fuentes.

Los instaladores macOS carecen de firma Developer ID y notarización. Continúan pendientes instalación en Mac limpio, usuario estándar macOS, fallo durante Installer y la actualización descargada mediante el botón desde una instalación real. La CI de la revisión que se publique también sigue pendiente.


## Publicación en GitHub

La release v0.5.8 quedó pública y marcada como latest. Las comprobaciones de Linux/Qt5, Cocoa y consola Windows sobre la etiqueta terminaron correctamente. El workflow Release generó los DEB, probó el repositorio APT y publicó gh-pages. El índice APT público anuncia 0.5.8.

El DMG nativo publicado procede del workflow Cocoa. Los PKG/DMG completos publicados proceden del workflow Complete macOS release 47477038927, que ensambla y valida el perfil revisado en macOS 26. Sus hashes coinciden con macOS-complete-manifest.json y SHA256SUMS-COMPLETE.txt adjuntos a la release. Los artefactos locales descritos arriba conservan su propia evidencia.
