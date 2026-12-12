# Windows shader games

Two playable compatibility examples for Penguin cpp. Both use **windows.h,
Win32/WGL, OpenGL/GLSL and WinMM**, including original synthesized music.
No SDL, `graphics.h`, external music files or proprietary SDK is required.

Open **Pong.dev** or **Tetris.dev** in Penguin with its Windows environment
available, then choose **Compile & Run (F11)**. Keep the `.frag` files beside the
executable: they are loaded relative to the `.exe`, not the working directory.
The projects select Automatic mode and the Windows GUI target.

| Game | Controls | Features |
|---|---|---|
| Pong | W/S or arrows; Space to serve/pause; Enter to reset | CPU opponent, paddle angle changes, accelerating ball, first to seven, GLSL glow, trails and animated court |
| Tetris | Left/right; Down for soft drop; Up/X clockwise; Z counterclockwise; Space for start/hard drop; P to pause; Enter to reset | Seven-bag pieces, ghost, next preview, wall kicks, levels and line scoring; GLSL beveled blocks, glow and line-clear flash |
| Both | M to mute/resume; Escape to close | Resizable letterboxed window, pause on focus loss, WinMM PCM synth soundtrack |

The music is generated in memory from an original melody. `win32_game.h` owns the
window, OpenGL context, GLSL compilation, bitmap-font HUD and audio resources.
`pong.cpp` / `tetris.cpp` contain game logic; `.frag` files contain the fragment
shaders. The soundtrack loops without a media player or downloaded assets.

Tetris uses small horizontal wall kicks, not full tournament SRS. Its fixed
random seed makes compatibility failures reproducible. Glow is calculated in
the fragment shader; these examples do not implement HDR or multipass bloom.

## Build outside Penguin

Use the included LLVM-MinGW compiler (substitute its absolute path for `CXX`):

```sh
CXX=x86_64-w64-mingw32-clang++
"$CXX" -std=c++17 -O2 -Wall -Wextra -Werror -static -mwindows pong.cpp -o Pong.exe -luser32 -lgdi32 -lopengl32 -lwinmm
"$CXX" -std=c++17 -O2 -Wall -Wextra -Werror -static -mwindows tetris.cpp -o Tetris.exe -luser32 -lgdi32 -lopengl32 -lwinmm
```

On Windows, launch the executables directly. On macOS/Linux, use Penguin's
Windows runtime, not the native Clang target. The shaders require GLSL 1.20 or
newer. Missing functions or shader compilation errors are reported explicitly;
there is no silent replacement with a GDI-only renderer.

## Checks

Run each executable through the Windows runtime with `--self-test` for game
logic, or `--smoke-test` for a real WGL window, compiled shaders, scripted Win32
key events, resize, framebuffer readback and WinMM mute/resume.

Smoke tests write `Pong-test.txt` / `Tetris-test.txt` and `*-frame.bmp` beside the
executable. Logs record the actual GL vendor, renderer, OpenGL and GLSL versions,
shader result, music device and playback position. A successful graphics test
does not imply working audio: `WINMM_AUDIO_UNAVAILABLE` is recorded separately.

Local checks on 12 December 2026:

| Environment | Graphics | Music |
|---|---|---|
| macOS, Wine ARM64/FEX | Both games pass on `M1 (WineMetalGL)`, OpenGL 4.6 / GLSL 4.60; real framebuffer captures inspected | WinMM opens, playback position advances and mute/resume succeeds |
| Linux amd64 container, Wine 11 | Both pass on Mesa llvmpipe, OpenGL 4.5 / GLSL 4.50 | WinMM opens, playback advances and mute/resume succeeds with an isolated ALSA null sink; audible output is not verified |

The Linux run verifies software rendering, not a physical Linux GPU. Automatic
checks do not replace manual playtesting or listening on each user's hardware.
See also [the terminal matrix example](../windows-console-matrix/README.md).
