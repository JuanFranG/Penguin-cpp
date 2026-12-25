# Screenshot provenance

The window reference and the step-by-step guide document Penguin cpp **0.6.4**, with its interface in **English**, on macOS 27 / Apple Silicon (25 December 2026). These are native window captures, not mockups or AI-generated images, reduced to 256 colours. macOS window frames are included; its global menu bar is outside the captured window.

They were taken with `Source/Tools/ManualCapture/`, which opens the real application forms with disposable preferences, a disposable home folder and small sample projects. No private projects or recent-file lists are used. `windows/captures.tsv` records view name, form class, caption and PNG dimensions. The name of the printer is blanked in `windows/print.png`.

`guide/` holds the scenes of the guide: real compilations, a real run in Terminal and real Windows programs. The two Terminal pictures are from 0.6.2, whose output is the same, and are cropped to the program output, so the login line, user, host and temporary paths are not shown.

The preparation/ready screenshots run the included Windows compiler and runtime against a disposable private environment. The profiler screenshot shows the real times of `examples/first-steps/slow.cpp`. The debugger/CPU views are an actual LLDB session stopped in calculator.cpp: left=2, right=3 and total=5. ClangFormat was unavailable in this environment. The update dialog shows the real published release check at capture time. Linux window decoration and platform-specific controls can differ.

The legacy icon-library form could not be constructed (`IconView.Items.ItemData` is not recognised by the Lazarus list view); no image has been invented for it. Open/Save and native printer dialogs are OS-provided.

The packages install the manual without these pictures (`packaging/build-offline-manual.py`); they are on the website.

Images are part of the Penguin cpp documentation, under the repository's licence. `penguin.png`, `Heebo.ttf` and `OFL.txt` are copied from the existing website assets; the font retains its SIL Open Font License notice. See `packaging/site/assets/README.md` for their upstream provenance.

`guide/windows-templates.png` joins three windows of the 0.6.4 templates, run by the included Wine on macOS and reduced in size.

## Windows compatibility page (`compat/`)

`compat/ide-pausa.png` and the `consola-*.png` views are real captures of a local Penguin cpp 0.6.1 build on macOS 26 / Apple Silicon, taken on 12 December 2026: the IDE compiling `examples/windows-basics/pausa.cpp` with the bundled LLVM-MinGW compiler, and Terminal running `pausa.cpp`, `colores.cpp`, `mi_gotoxy.cpp` and the Snake matrix through the bundled Wine engine with F11. Terminal captures are cropped to the program output, so the login line, user, host and temporary paths are not shown; the IDE capture omits its title bar. The programs were captured while waiting for a key; the key press itself is not shown. `pong.png` and `tetris.png` are the 0.6.0 website captures of the Windows shader games.

`compat/graphics-rebote.png` is the real window of `examples/windows-graphics/rebote.cpp`, compiled and run from a local Penguin cpp 0.6.2 build on macOS 26 / Apple Silicon on 24 December 2026.
