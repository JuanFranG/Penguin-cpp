# Windows compatibility integration

Experimental compatibility profile, updated for 0.5.5 on 26 November 2026.
The macOS runtime/dependency versions retain the reviewed 0.5.0 source archive;
Penguin's current source is provided by the 0.5.5 tag. See the
[redistribution report](REDISTRIBUTION.md) and [delivery evidence](../QA_STAGE_6.md).

## Local 0.6.0 compatibility work

The active scope and results are tracked in [PENDIENTES.md](../PENDIENTES.md#avance-w1--2026-12-12).
The W1 regression compiles and executes a real Windows program through the IDE's
compiler classes and generated Makefile, and also as a standalone source. It uses
`GetCurrentProcessId`, `CreateEventA`, `SetEvent`, `WaitForSingleObject`,
`CloseHandle`, `_kbhit`, `sqrt`, `fabs`, `malloc`, `free`, `std::vector` and
`std::accumulate`. It verifies a marker written by the resulting executable.
This verifies these calls, not the entire APIs exposed by their headers.

Automatic-mode cases include a quoted local header and an angle-bracket header
in a project include directory containing spaces. Comments between `#`, `include`
and the header must behave as preprocessing whitespace. Portable `bits`, `math`
and `stdlib` headers alone keep standalone compilation native. An explicit Native
selection overrides detection. Shared headers must come from the selected
configuration's `DataDirectory`, including a relocated resource tree.

Run `Source/Tests/WindowsGameTest/build.sh --run` for the scanner/configuration
regressions. For real IDE compiler/runtime integration, run
`Source/Tests/SafetyTest/integration.sh` with `WS=cocoa` or `WS=qt5` and these
variables pointing at an existing, reviewed environment:

```sh
export PENGUIN_TEST_WINDOWS_TOOLCHAIN=/path/to/toolchain
export PENGUIN_TEST_WINDOWS_RUNNER=/path/to/runtime/bin/wine
export PENGUIN_TEST_WINDOWS_MAKE=/path/to/make
export PENGUIN_TEST_WINDOWS_PREFIX=/path/to/fresh/disposable-prefix
sh Source/Tests/SafetyTest/integration.sh
```

Local verification on 12 December 2026: **422 integration checks passed on Cocoa
and 422 on Qt5**, including actual Windows compilation and execution. macOS used
the included ARM64 compiler and ARM64/FEX Wine runtime; Linux used the private
LLVM-MinGW/UCRT and Wine 11 environment in an amd64 Docker container on Apple
Silicon. This is not a physical Linux host validation. Scanner/configuration
checks also passed (34 macOS, 33 Linux; one check is macOS-specific).

Use a disposable prefix, never a user's existing Wine environment. The script
isolates the IDE preferences and tests recovery of its temporary managed prefix.
Without `PENGUIN_TEST_WINDOWS_TOOLCHAIN`, Windows integration is explicitly skipped;
a passing native-only suite does not validate Windows. These integration tests
call the compiler and runtime directly; the full F11 terminal interaction remains
a separate check. Console display/input, graphics and Windows IDE services are
tracked separately as W2, W3 and W4.

## Graphics and GPU routes (macOS)

The engine picks its own route, and nothing needs to be set: Mullion for Direct3D
10 to 12, WineMetalGL for OpenGL, MoltenVK for Vulkan and MetalCL for OpenCL. A
program that draws badly can try another one. Make a folder `.metalsharp` beside
its `.exe`, and in it a text file `launch.env` with a line of this table:

| Line | What it uses instead |
| --- | --- |
| `GRAPHICS_BACKEND=dxvk` | DXVK for Direct3D 3 to 11 |
| `GRAPHICS_BACKEND=vkd3d` | VKD3D-Proton for Direct3D 12 |
| `GRAPHICS_BACKEND=wine` | Wine's own Direct3D |
| `SharpGL_Switch=1` | Zink for OpenGL (3.3 on MoltenVK) |
| `VK_DRIVER_FILES=/Applications/Penguin cpp.app/Contents/Resources/Compat/windows/runtime/share/vulkan/icd.d/kosmickrisp_icd.json` | KosmicKrisp for Vulkan (the engine reads its own `SharpVK_Switch` before this file, so that one only works in the environment) |
| `OPENCL_BACKEND=wine` | Apple's OpenCL 1.2, for 64-bit programs |

Zink together with KosmicKrisp draws black in the engine 17.0: use one of them.
A shader compiler for HLSL (`d3dcompiler_47.dll`, `dxcompiler.dll`) is not included:
they are Microsoft's. Virtual reality is not included either.

32-bit Windows programs do not run on macOS: the engine needs memory below 4 GB,
which macOS only gives to apps signed with Apple's cross-architecture entitlement
(a paid developer account). Penguin builds 64-bit programs.

## User flow

The macOS 27+ Apple Silicon package can include Penguin, LLVM-MinGW 20261104,
GNU Make 4.4.1 and the curated MetalSharp Wine 17.0 ARM64/FEX runtime
(Wine 12.0-rc1; it runs on Apple Silicon without Rosetta). Versions
and input hashes are checked by the packaging scripts. First launch creates a
private environment under the user's application data and compiles/runs the
bundled self-test, with progress, cancellation, retry and a diagnostic log.
An incomplete default prefix is backed up before recovery; its server is stopped
before moving it. A fresh server must persist its registry before readiness is
cached. Custom folders are not automatically moved. Setup failures show a
copyable diagnostic, and failed settings commits preserve the previous file.
Nothing is downloaded or installed into a Wine prefix by the package's root scripts.

Automatic is the default compatibility mode. Compiled source files and recursively
included local headers are scanned for Windows dependencies. If Apple developer
tools are unavailable, the bundled Windows compiler is also the fallback.
Tools > Windows compatibility offers Automatic / Native / Windows and advanced
paths. Explicit project settings and legacy opt-outs are preserved. Standalone
source files use the global selection. Computed preprocessor includes are not
fully resolved by this heuristic; use explicit Windows mode for ambiguous cases.
Conditionals that only ask about the system (`#ifdef _WIN32`, `#if
defined(__linux__) || ...`) are evaluated for the host, so `windows.h` behind
`#ifdef _WIN32` keeps portable code native; an `#error` on the host's side of
such a conditional selects Windows. Any other condition counts as active.
`system("...")` starting with `pause`, `cls`, `color`, `title`, `chcp` or `mode`
also selects Windows, but only when a Windows compiler and runtime are
configured; a string that also mentions `clear` is treated as portable.

Compile and Compile & Run save/build the Windows executable using bundled Make.
Console output uses Penguin's terminal launcher; GUI projects run directly.
Version 0.5.5 adds Unicode/UTF-8 (default), OEM 437, ANSI 1252
and program-controlled console profiles. Recompile after changing the profile;
DOS box bytes such as 218/196/191 need OEM 437. The MIT-licensed
`windows/console-startup.c` aligns CRT LC_CTYPE and console code pages without
changing numeric formatting. Explicit program settings take precedence. The
launcher restores Unix keyboard mode and terminal style on exit. Program-controlled
mode links no startup object. The 0.5.5 packages include the startup source;
see [stage 3/4 validation and limits](../QA_STAGES_3_4.md).

`pause` (December 2026): Wine's `conhost --unix` does not process terminal keys
while a program only waits on the console input handle, and that is what
`cmd.exe`'s `pause` does, so it hung. Other reads (`_getch`, `ReadConsole`,
`fgets`/`cin`) work. The startup object now runs a small thread that asks the
console for its event count every 30 ms, which gets the input going. `cmd.exe`
handles `pause` itself, so it works in `system("cls & pause")`, `if`, `for`,
`.bat` files and children started with `CreateProcess`. No link option is
needed. Program-controlled mode, GUI projects and programs built elsewhere do
not have that thread. The report for Wine is in
[upstream/WINE-BUGS.md](upstream/WINE-BUGS.md). The reproducible case matrix is
`Source/Tests/WindowsCompatMatrix/run.py`; results and limits are in
[PENDIENTES.md](../PENDIENTES.md).

Debugging: builds with `-g3` also include
[debug-server.c](windows/debug-server.c), and the IDE debugs them with the
LLDB of the bundled LLVM-MinGW, on macOS and Linux. Wine's own `winedbg --gdb`
could not start x64 programs on Apple Silicon. The program answers LLDB itself,
from inside: breakpoints, steps, threads, variables, registers, crashes and the
exit code. It listens on a loopback port chosen by the IDE, only when the IDE
sets `PENGUIN_DEBUG_PORT`, and waits there before `main`. Not available:
watchpoints, calling functions of the program
from an expression, and builds made with GCC MinGW-w64 (no LLDB in that
toolchain): Debug then offers to open Windows compatibility, and
rebuilds the program with LLVM if the user picks the included environment. While the program is paused every other thread of it is suspended.

Attaching: a program built with debugging information that Penguin starts with
Run also listens on a loopback port, without waiting. `Attach to process` stops
it where it is; leaving the debugger lets it go on, and it can be attached to
again. Only that program can be attached to, not others that are open. Each run
has a new random key, and the program ignores whoever does not send it first, so
neither a web page nor another program can control it. A program without
debugging information opens no port.

A thread that waits inside Windows (keyboard, `Sleep`, a window) is shown at the
line of the program that called it, also with Pause; a step there ends when
Windows returns. Its registers are the ones of that call and cannot be changed.

Profiling: Windows builds, and native ones on macOS, use
`-finstrument-functions` (also when the option set says `-pg`), with LLVM or GCC,
and link [profile.h](common/profile/profile.h). At the end the program writes
`<program>.penguin-profile` next to itself, and the IDE names the functions with
`nm` and `c++filt`: calls, own time and total time of each one.

- Only processor time counts, not waiting for the keyboard, `Sleep` or another
  thread. The times of the threads are added. Recursion counts its total once.
- The time of the C++ library and of the inner functions of `graphics.h` goes to
  the function that called them.
- Calling `ExitProcess`, `_exit` or stopping the program from the IDE loses the
  times. Pauses under 60 ms count as work (0.2 ms on macOS). Wine on macOS only
  gives the time of the whole program, so there a wait is what the other
  threads did not work: threads without calls to functions blur it.
- Measuring slows the program, more with many short functions. Linux native
  programs still use `gprof`.

Completion: the parser reads the headers and constants of the Windows compiler
when the file or project is built for Windows.

Header letter case: Windows and the default macOS disk ignore it, Linux does
not. On Linux the IDE adds `windows/include-case`, which forwards `<Windows.h>`,
`<Conio.h>`, `<Winsock2.h>` and `<MMSystem.h>` to MinGW's lowercase files. The
`.deb` adds more spellings (`<WinSock2.h>`, `<WINDOWS.H>`, `<Graphics.h>`...) as
links; a source checkout lacks them, because names that differ only in case
cannot share a folder on a macOS disk.

Since 0.6.3, Windows projects build their resources with the `windres` of the
toolchain (LLVM on macOS, GNU on Linux): the active `.rc` files, the icon, the
version and the visual styles manifest of Project > Project options > Windows
program, and compiled `.res` files. The IDE writes one script that includes the
rest, `<program>.exe.penguin-resources.rc`, because `windres` numbers the icons
of each file from 1 and two files with icons do not link. The Makefile depends on
their headers, icons and bitmaps, so only what changed is built again. A `.rc`
saved in Windows-1252 is converted. LLVM does not give the line of an error: the
IDE finds it by building shorter parts of the file.

Resources need a project: a loose `.rc` is rejected, and so is an active one in a
native project, where the icon, version and styles are kept but not applied.
Exporting for macOS or Linux leaves them out. "Auto-increment build number" is
kept in the `.dev` but not applied. Versions 0.5.5 to 0.6.2 rejected resources.
See [stage 5](../QA_STAGE_5.md).

Objects use `.win.o`, and native compiler include/library/SDK flags are isolated.
The prefix is private to the user, shared by compatible projects, and survives
application updates. Changing the environment invalidates its readiness cache.
Native macOS compilation and debugging still require Apple's developer tools.

## Evidence

- Cocoa default build on ARM64; configuration, source detection, PE recognition,
  argument boundaries, prefix rejection and legacy settings tests pass.
- First-launch setup and project Compile & Run were exercised in an isolated IDE
  configuration with no selected Apple developer directory. The resulting Windows
  program wrote its expected Win32/math marker. This simulates missing developer
  tools; it is not a clean physical Mac installation test.
- The curated runtime passes `windows.h`, `conio.h`, math/stdlib/STL and memory GDI
  operations in the packaged self-test. A fresh prefix may emit a Wine
  `virtual_alloc_first_teb` assertion from a startup child even when the probe
  exits successfully; retain `Compatibility/windows/setup.log` for diagnosis.
- 9,824 form resource checks across 37 resource forms pass. This is structural
  validation, not a visual review of every translation and resolution.
- Toolbar painting on current AppKit is corrected by clipping LCL custom views.
  Compiler/class/member selectors adapt to the window width; observed at 1440
  and 1000 logical points without overlap.

## Runtime curation and limitations

`packaging/prepare-windows-runtime.py` verifies the pinned upstream archive,
curates a separate copy and records file hashes. The reviewed copy has 169 thin
ARM64 host Mach-O files and no Intel-only host binaries. Windows x64 PE files
are intentional guests for FEX. Original third-party files are retained unchanged.
The IDE supplies the GStreamer/Vulkan environment formerly set by the wrapper.

Excluded paths include Microsoft redistributable/font installers and shader SDK
payloads, FMOD and Intel shims, Apple's Metal Shader Converter, Mono and Gecko.
The optional unlicensed `lib/linuxhost` is also excluded; its Linux-module
anticheat support is not supplied.
No proprietary installer or Apple agreement is accepted by this flow. The base
package does not use GPTK; its legacy advanced checkbox installs nothing.

This does not promise complete Windows API or game compatibility. In particular,
`graphics.h` differs from WinBGIm in the ways listed in
[GRAPHICS-H.md](GRAPHICS-H.md), and arbitrary third-party libraries are
not supplied by MinGW or Wine. `graphics.h`, `conio.h` and `system("pause")` can also be
[native](native/README.md), without this mode. Debugging and profiling are described above.

The pinned profile ships corresponding sources, patches, build recipes and
notices in `Penguin-cpp-0.6.3-COMPAT-SOURCES.tar.gz`. The public packaging gate
checks that archive against the reviewed lock. Developer ID signing/notarization
and real installation/update/failure recovery on a clean Mac
remain pending. Future macOS 28 support is not demonstrated by today's
ARM64 execution. The Linux amd64 package includes the official LLVM-MinGW UCRT
20261104 compiler (pinned SHA-256), with Wine and other runtime dependencies
installed by APT. A separate private WineHQ 11 package avoids changing system
Wine and ships matching upstream sources and Debian recipes. Build-time paths in libtool metadata and unused lldb-mi are
omitted; executable compiler files and licenses remain unchanged. Linux ARM
needs a separately validated translation engine.

Pinned runtime archive: https://github.com/metalsharp/MetalSharp-Wine/releases/tag/v17.0
SHA256: `7c53c057a0a0140b2953c7787cf007e70584fde99906b47b7ea3e90d4782494b`.


The included macOS and Linux compilers both target UCRT for UTF-8 CRT locale
support. A manually selected legacy MSVCRT compiler can still corrupt UTF-8
`printf`/C++ output and lacks UTF-8 multibyte conversion support under Wine 9,
even when `WriteConsoleA/W` work. Console code pages alone cannot fix that CRT.
Use the included UCRT compiler or an appropriately configured toolchain.
OEM 437/ANSI 1252 profiles are validated separately. See the phase 6 evidence.

## Local review after 0.6.0: process ownership and common libraries

The Windows profile now includes GDI, WinMM and Winsock import libraries, including standalone sources. Target launch commands opt rebuilt console programs into an anonymous kill-on-close Windows job through `PENGUIN_MANAGED_RUN=1`. Abrupt termination retires Windows children even when Wine detached them from the Unix process tree; normal CRT exit disarms this job to preserve intentional background processes. Existing job membership is preserved. This never requires killing the whole prefix server.

The process regression checks an unrelated program in the same prefix, a cmd child and Windows grandchild, forced parent/group termination and normal return. GUI/program-controlled profiles and old/precompiled root binaries without the console object are outside this guard; their children can still inherit membership from a managed root. Explicit ExitProcess/abort paths bypass CRT cleanup. See `Source/Tests/WindowsCompatMatrix/README.md` and PENDIENTES.md for current results. These source changes are local, not part of the published 0.6.0 installers.

### Local Windows conio extension

The Windows target includes an MIT-licensed, opt-in `<conio2.h>` (the name Dev-C++'s historical conio2 package used), with the Borland functions: cursor, colors and attributes, `window`, `clreol`, `insline`, `delline`, `gettext`, `puttext`, `movetext`, `gettextinfo`, `textmode`, `_setcursortype`, `getpass`, and the 16 `COLORS` names. `<conio.h>` stays MinGW's own, plus the `cputs`/`cgets`/`cprintf` link aliases and a `cscanf` reader, so classroom programs that define their own `gotoxy`/`clrscr` or use names such as `RED` keep compiling; an earlier local version that put these functions in `<conio.h>` broke them. Automatic mode treats `conio2.h` as a Windows header. Coordinates are 1-based, relative to `window()` and to the visible console viewport; `cputs`, `cprintf` and `putch` stay inside that window, `cout` and `printf` do not. Clearing preserves scrollback; invalid coordinates and colors are ignored. There is no direct access to the video memory; `BLINK` gives a bright background, and `textmode` does not change the size of the console. `gettext` and `puttext` use one byte per character (Latin-1). The [native](native/README.md) `conio2.h` passes the same test program, and `graphics.h` is a [separate header](GRAPHICS-H.md). The directory is selected only for the Windows compiler profile, for both C and C++. These are local changes awaiting a rebuilt release.

The BGI/conio review is recorded in [API-AUDIT.md](API-AUDIT.md), with the per-function [inventory](API-COVERAGE.json). The thin `conio.h` wrapper forwards the old `cputs` and `cgets` names to their CRT implementations. The shipped Wine engines abort in `__conio_common_vcscanf`, so `cscanf` is read by this header itself (`_getche` for the characters, `sscanf` for the conversion). `_cscanf_l` and the `_s` variants still reach Wine. Native SDL graphics testing does not supply `graphics.h` to the Windows compiler.
