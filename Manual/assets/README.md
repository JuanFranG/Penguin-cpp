# Screenshot provenance

The window reference documents Penguin cpp **0.5.6 and the interface fixes included in 0.5.7**, with its interface in **English**, on macOS / Cocoa. These are native window captures, not mockups or AI-generated images. macOS window frames are included; its global menu bar is outside the captured window.

`windows/captures.tsv` records view name, form class, caption and PNG dimensions. The capture utility is `Source/Tools/ManualCapture/`. It opens the real application forms with disposable preferences and a small `Tutorial` project, then uses the native window capture API. No private projects or recent-file lists are used. The welcome/editor/header views are captured from an isolated instance of the released application using the same sample files. The refreshed dialogs, debugger and CPU views use the patched source; these fixes are included in 0.5.7, and are absent from the older 0.5.6 installers.

The preparation/ready screenshots run the included Windows compiler and runtime against a disposable private environment. The profiler screenshot uses actual LLVM-instrumented output from the sample program. The original CPU view is idle. The additional debugger/CPU views are an actual LLDB session stopped in calculator.cpp: left=2, right=3 and total=5, with real registers, instructions and call frames. ClangFormat is optional and was unavailable in this environment; its view must not be read as a verified live formatter preview. The update dialog shows the real published release check at capture time. Linux window decoration and platform-specific controls can differ.

The legacy icon-library form could not be constructed (`IconView.Items.ItemData` is not recognised by the Lazarus list view); no image has been invented for it. Open/Save and native printer dialogs are OS-provided and not represented as a fixed cross-platform UI.

Images are part of the Penguin cpp documentation, under the repository's licence. `penguin.png`, `Heebo.ttf` and `OFL.txt` are copied from the existing website assets; the font retains its SIL Open Font License notice. See `packaging/site/assets/README.md` for their upstream provenance.

## Windows compatibility page (`compat/`)

`compat/ide-pausa.png` and the `consola-*.png` views are real captures of a local Penguin cpp 0.6.1 build on macOS 26 / Apple Silicon, taken on 12 December 2026: the IDE compiling `examples/windows-basics/pausa.cpp` with the bundled LLVM-MinGW compiler, and Terminal running `pausa.cpp`, `colores.cpp`, `mi_gotoxy.cpp` and the Snake matrix through the bundled Wine engine with F11. Terminal captures are cropped to the program output, so the login line, user, host and temporary paths are not shown; the IDE capture omits its title bar. The programs were captured while waiting for a key; the key press itself is not shown. `pong.png` and `tetris.png` are the 0.6.0 website captures of the Windows shader games.

`compat/graphics-rebote.png` is the real window of `examples/windows-graphics/rebote.cpp`, compiled and run from a local Penguin cpp 0.6.2 build on macOS 26 / Apple Silicon on 24 December 2026.
