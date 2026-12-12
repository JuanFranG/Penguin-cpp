# Validación y publicación de Penguin cpp 0.6.0

Publicada el 12 de diciembre de 2026 a las 11:31 (America/Bogota), marcada como latest. La etiqueta v0.6.0 corresponde a `5de57198d9f0db5a88d1b9be9a3d17182ead931a`.

| Comprobación | Resultado |
|---|---|
| Integración local con número 0.6.0 | 422 comprobaciones Cocoa correctas, incluyendo compilación y ejecución Windows reales en un prefijo temporal. La pasada Qt5 anterior al cambio de número también obtuvo 422. |
| Linux/Qt5 sobre la etiqueta | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996119477): Release/Debug, pruebas, paquete instalado, consola Windows, retirada y repositorio APT de prueba. |
| Cocoa sobre la etiqueta | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996119490): compilación, pruebas, geometría, DMG y estructura del instalador nativo. |
| Ejemplos Windows sobre la etiqueta | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996119467): C/C++ y páginas de códigos; Pong/Tetris GLSL y WinMM con ALSA nulo; Snake con teclado real y matrices ASCII/Unicode/CP437. |
| DEB y APT de producción | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996119469): paquetes generados, repositorio firmado e instalación desde él antes de publicar gh-pages. El índice anuncia penguin-cpp 0.6.0 y su dependencia privada Wine 11. |
| DMG nativo publicado | Procede de [Cocoa del mismo commit](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48995188586). Comprobación local adicional: hdiutil válido, CFBundleVersion 0.6.0, mínimo macOS 26.0 y firma ad hoc de la app verificada. |
| PKG y DMG completos | [Correcto](https://github.com/JuanFranG/Penguin-cpp/actions/runs/48996867900): perfil revisado, fuentes exactas, app extraída con firma verificada, compilación y ejecución del self-test, integridad DMG y subida de los instaladores. |
| Integridad de los archivos completos | SHA-256 y tamaños de cada archivo subido coinciden con macOS-complete-manifest.json. SHA256SUMS-COMPLETE.txt conserva la evidencia del runner; SHA256SUMS.txt cubre los 16 adjuntos anteriores a ese mismo índice. |
| Fuentes y ejemplos | Archivos generados mediante git archive desde la revisión etiquetada; contienen las fuentes nuevas y excluyen los ejecutables locales de los ejemplos. Sus hashes y los de los documentos subidos se compararon con los digest de GitHub. |
| Página y manual | Historial 0.5.8/0.6.0, indicador de versión y capturas reales de Pong/Tetris. Pages confirma built para `6c3e189b407ecd6209998bc522827669ce67a160`; contenido de gh-pages comprobado mediante API. Validadores de web/manual y sintaxis JS correctos. Revisión visual del dominio público no realizada porque el navegador denegó su acceso. |
| Release y actualizador | [v0.6.0 pública](https://github.com/JuanFranG/Penguin-cpp/releases/tag/v0.6.0), 17 adjuntos, sin bandera prerelease. El endpoint releases/latest devuelve v0.6.0. |

La validación del prefijo nuevo conserva una aserción `virtual_alloc_first_teb` de un proceso auxiliar de Wine. El self-test terminó con código cero y `PENGUIN_WINDOWS_READY pid=32 sum=6`. El registro completo se adjunta a la release; no se interpreta como ausencia de diagnósticos del motor.

El perfil de dependencias sigue siendo penguin-windows-foss-1; sus fuentes mantienen el nombre 0.5.0 y su SHA-256 fijado. Las fuentes del IDE son 0.6.0. No se añaden GPTK/conversores Apple, redistribuibles Microsoft opcionales o FMOD.

Permanecen los límites publicados: F11 completo, WinBGIm y servicios Windows del IDE; GPU/audio Linux físicos; instalación en Mac limpio y recorrido real de actualización/Gatekeeper. Los instaladores macOS carecen de Developer ID y notarización. La matriz extensa de 32 idiomas es local; no se presenta como comprobación de todas las resoluciones, fuentes o combinaciones posibles.
