# Windows console matrix: Snake

A small game to compare actual terminal characters, using `windows.h`, `conio.h`
and a **40 x 14 integer matrix**. Open **Matrix.dev** in Penguin and choose
**Compile & Run (F11)**. The project uses the program-controlled console profile
because it deliberately switches output code pages itself.

| Key | Action |
|---|---|
| Space | Start / pause |
| WASD or arrows | Move |
| 1 | ASCII: `#`, `o`, `@`, `*` |
| 2 | Unicode: `┌─┐`, `│`, `└─┘`, `█` |
| 3 | CP437: the same box and block glyphs, sent as legacy bytes through WriteConsoleA |
| R | Restart |
| Q / Escape | Exit |

All modes show an ASCII reference and **Español: áéíóú ñ**. Unicode output uses
`WriteConsoleW`; CP437 board output uses `WideCharToMultiByte(437)` and
`WriteConsoleA` with output code page 437. The matrix dimensions and borders
must stay aligned when switching modes. Geometric wide/emoji characters are
avoided. Choose a monospaced terminal font with box-drawing glyphs.

The game starts paused. Enlarge the terminal to at least 64 columns x 23 rows.
The original Windows output page, cursor visibility and colors are restored on
exit. Penguin's launcher also restores the Unix terminal input mode and style.
Source text is not modified or re-encoded.

## Build and test

```sh
x86_64-w64-mingw32-clang++ -std=c++17 -O2 -Wall -Wextra -Werror -static matrix.cpp -o Matrix.exe
```

Run `Matrix.exe --self-test` through the Windows runtime to verify movement,
growth, collision, matrix dimensions and the CP437-to-Unicode mapping.
`--smoke-test` cycles through the three display modes and exits.

For the stronger **keyboard-driven** check, build Penguin's console command
helper with `Source/Tests/WindowsGameTest/build.sh`, then run from the repo root:

```sh
python3 Manual/examples/windows-console-matrix/check_terminal.py \
  --runner /path/to/runtime/bin/wine \
  --prefix /absolute/path/to/disposable-prefix \
  --program /absolute/path/to/Matrix.exe \
  --helper Source/Tests/WindowsGameTest/build/consolecommand \
  --output /tmp/matrix-terminal.log
```

The test uses its own 100 x 30 PTY, sends real keys to start/move/switch modes/
exit, checks each mode's borders separately, validates UTF-8 and accents,
checks cyan/style reset and compares terminal settings before/after. BSD's
PENDIN pending-input flag is treated as queue state, as in the existing console
contract tests. Never use another application's Wine prefix for this test.
