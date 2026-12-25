# Windows compatibility matrix

These tests use the reviewed LLVM-MinGW/UCRT compiler and Wine runtime. They compile real Windows programs, execute them in a PTY and record individual checks. A documented missing capability is reported as an expected compilation failure, not as working library support.

```sh
python3 Source/Tests/WindowsCompatMatrix/run.py \
  --toolchain /path/to/toolchain --runner /path/to/runtime/bin/wine \
  --prefix /absolute/path/to/new/disposable-prefix --label my-test
```

The console build mirrors the IDE: startup object, `-static`, GDI/WinMM/Winsock import libraries and `PENGUIN_MANAGED_RUN=1`. `system` always reaches cmd.exe; the startup object keeps the console input awake so its `pause` returns.

`--toolchain` also accepts GCC MinGW-w64 (for example `/usr/bin` on Linux) when the folder has no LLVM compiler. All cases build with both compilers.

The prefix must be new/empty or marked as belonging to this matrix. Existing user prefixes, symlinks and labels containing directory components are refused. Results under `build/<label>` are replaced on each run. Only reuse disposable test environments. Stop the server for that test prefix after use; never stop an unrelated Wine server.

## Process ownership regression

```sh
python3 Source/Tests/WindowsCompatMatrix/process_lifetime.py \
  --toolchain /path/to/toolchain --runner /path/to/runtime/bin/wine \
  --output /tmp/process-lifetime-results.json
```

This test creates its own temporary prefix and builds a helper with the actual console startup source. It first reproduces an orphan with management disabled. With management enabled it checks SIGKILL/SIGTERM of the parent, SIGTERM of its Unix group, cmd.exe and its Windows grandchild, and an unrelated program in the same prefix. Normal return from main must preserve an intentional background child. The test cleans only its own prefix in a finally block.

The IDE opts target programs into an anonymous Windows job using `PENGUIN_MANAGED_RUN=1`. The startup object arms `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE`; Windows child membership is inherited without inheriting the job handle. On normal CRT exit the job is disarmed. On abrupt termination the handle closes with the limit still armed, so Wine can retire children that escaped the Unix process tree. Processes already in a job retain the existing ownership.

Coverage is limited to programs rebuilt with this console object and a runtime supporting the job APIs. Program-controlled profiles, GUI targets and old/precompiled root executables do not acquire this guard automatically. Precompiled children of a managed root are covered by inherited job membership. Explicit ExitProcess/abort/crash paths bypass CRT cleanup and are treated as abrupt exits. Programs using custom jobs or requesting breakaway need specific compatibility checks. This is not a test of every terminal application's close behavior or the complete F11 UI flow.

Linux GUI cases need a display, such as `xvfb-run -a -s "-screen 0 1280x1024x24"`. Sound API checks do not certify audible hardware output. `graphics`, `graphics_more` and `graphics_c` cover [`graphics.h`](../../../Compat/GRAPHICS-H.md) except `printimage` and the file dialogs. `graphics_more` needs the Liberation fonts in the Wine runtime, as the packages install them. The local opt-in `<conio2.h>` implements `clrscr`, `gotoxy`, `wherex`, `wherey`, `textcolor`, `textbackground` and the 16 `COLORS` names; MinGW still provides the CRT/keyboard functions. This is not the complete Borland API: `window`, `textmode`, `getch` extended-key equivalence, blinking and direct video-memory operations are not certified. CI integration is prepared in `windows-console.yml`; local changes are not a new published release.

## Local review results (12 December 2026)

Before the conio extension, the IDE integration passed 422 checks on Cocoa and 422 on Qt5 with these sources. Process ownership passed 19 checks on each system. The matrix completed 101 checks across 11 running cases; two additional cases document missing graphics.h and Borland conio support. GDI, WinMM and Winsock now link without extra per-case flags.

Successful Linux Docker passes are retained, but a later repeat aborted the Winsock case with exit 133 and `ThreadContextSignals.cpp:414 rt_sigreturn` / `x86_avx_state_ptr` assertion in the x86-emulated environment; its cause needs native Linux confirmation. That result remains a failure, not a skipped or passed check. Validate native amd64 Linux before treating this as a stable platform-wide result. Physical audio/GPU and the complete F11 terminal interaction are outside these automated checks.

## Windows conio extension (local, 12 December 2026)

`Compat/windows/include/conio2.h` is an MIT-licensed, opt-in header over MinGW's conio. `Compat/windows/include/conio.h` only forwards to MinGW's header with `include_next` and adds the `cputs`/`cgets` aliases, so user-defined `gotoxy`/`clrscr` and `RED`/`GREEN` names keep compiling; `conio_user_code` checks that. The Windows compiler profile adds this directory for C and C++; native builds keep their own headers. The extension uses Win32 console APIs, 1-based coordinates relative to the visible viewport and a 0–15 color palette. Invalid coordinates/colors are ignored; position queries return zero when stdout is not a console. `clrscr` clears the visible viewport with the current attributes and moves the cursor to its top-left, without erasing scrollback.

The `borland_conio` and `borland_conio_c` cases exercise the first operations in C++ and C. `borland_screen` (24 December 2026) compiles the program that checks the native `conio2.h`, `Compat/native/tests/screen.cpp`, and compares the console with the same `screen_expected.py`: windows, wrapping, scrolling, lines, pieces of the screen, attributes and passwords. Existing `conio` remains a separate keyboard regression. The packaging scripts copy the extension header as well as the startup source; a published 0.6.0 installer does not gain it until rebuilt and released.

Final targeted results: 9 C++ + 9 C extension checks and 7 existing keyboard checks passed on macOS ARM64/FEX and Linux amd64 Wine 11 in Docker. IDE integration passed 429 checks on each of Cocoa and Qt5, including the relocated header, combined Windows C++ project/standalone builds and an independent C build. The test build wait is bounded at 30 seconds: the previous five-second deadline was exceeded compiling SDK/STL under Linux emulation. This does not change the IDE cancellation behavior. The earlier full-matrix Winsock failure still needs native Linux investigation; these targeted results do not close it.

## BGI/conio audit follow-up

This section describes the review of 12 December; the prototype it mentions no longer exists. See `Compat/API-AUDIT.md` and the per-function `Compat/API-COVERAGE.json`. The shared palette header must accompany the Windows conio extension when relocating resources. IDE integration with the shared header passed 430 checks per backend.

Conio now checks the old CRT names as well: 11 base checks plus one bounded cgets input check, and 9 extension checks each in C++ and C. The bundled UCRT declares `cputs`/`cgets` without linkable old-name aliases; the extension forwards those two spellings to their CRT equivalents when old names are enabled.

`conio_scan` was a **known runtime gap** until 0.6.2 (Wine aborts in `ucrtbase.dll.__conio_common_vcscanf`). `Compat/windows/include/conio.h` now reads `cscanf` itself, and the case checks types, literals, sets, widths, several lines, backspace and the pending character. The harness keeps the `known_runtime_gap` status for future cases; it is never reported as `pass`.
