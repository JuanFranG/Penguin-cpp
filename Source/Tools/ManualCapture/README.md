# Manual window captures (macOS)

Build `manualcapture.lpi` with the same Lazarus/FPC Cocoa toolchain as the IDE. This documentation utility is not part of the production executable. The main project must have generated `Source/penguin-cpp.res` first.

Run from the repository root, with `PENGUIN_MANUAL_WORK` pointing to a disposable, private folder and `PENGUIN_MANUAL_OUTPUT` to `Manual/assets/windows`. Do not use a folder containing personal work. The helper creates `config.ini`, `main.cpp`, `Tutorial.dev` and profiling output in the work folder.

The fixture uses English and a light application palette. Captures use the native `screencapture` utility because Cocoa's `GetFormImage` omits some native controls. macOS must allow screen capture. It reads the released `/Applications/Penguin cpp.app` resource directory to illustrate its included Windows environment and can find its bundled astyle when that app's `Contents/MacOS` is on PATH.

The helper opens actual forms without saving settings to the user's normal configuration. It does not exercise every feature shown in the images. Read `Manual/assets/README.md` for capture limits. Update the editable `Manual/windows.json`, then run `python3 packaging/build-manual.py` to refresh the HTML reference.

After building, capture both the form reference and the main application views:

```sh
# Run from the repository root. Use a new disposable directory.
export PENGUIN_MANUAL_WORK="$(mktemp -d /tmp/penguin-manual.XXXXXX)"
export PENGUIN_MANUAL_OUTPUT="$PWD/Manual/assets/windows"
export PATH="/Applications/Penguin cpp.app/Contents/MacOS:$PATH"
Source/Tools/ManualCapture/build/manualcapture
python3 packaging/build-manual.py
python3 packaging/check-manual.py
```

The scenes of the step-by-step guide need the included Windows environment, so run the helper from a copy of the installed app, with a disposable home folder:

```sh
cp -cR "/Applications/Penguin cpp.app" /tmp/ # a clone; delete it afterwards
APP="/tmp/Penguin cpp.app/Contents"
cp Source/Tools/ManualCapture/build/manualcapture "$APP/MacOS/"
cp Lang/*.lng "$APP/Resources/Lang/"; cp -R Manual/examples "$APP/Resources/Manual/"
mkdir -p /tmp/penguin-docs /tmp/penguin-home "$PWD/build/guide"
(OUT="$PWD/build/guide"; cd "$APP/Resources"; HOME=/tmp/penguin-home PENGUIN_MANUAL_WORK=/tmp/penguin-docs \
  PENGUIN_MANUAL_OUTPUT="$OUT" PENGUIN_MANUAL_GUIDE=1 caffeinate -d "$APP/MacOS/manualcapture")
```

`PENGUIN_MANUAL_PARTS=basics,windows,project,dialogs,dark` limits that run. Crop the two `terminal-*` pictures to the program output before publishing them: Terminal shows the user, the host and temporary paths. Keep the display awake: captures fail while it sleeps.

The first-use setup screenshots run a real Windows compiler/runtime smoke test against a **private disposable prefix** below the work directory. Keep the included runtime available and allow time for prefix creation. The tool requires macOS screen capture permission. It is not run by Linux CI. The checked-in images let CI validate the manual without screen access or a GUI.

The expanded fixture comes from `Manual/examples/header-project/`. It compiles both source files, records a real LLDB breakpoint with watches, and captures the CPU registers/call stack. The helper uses the production Cocoa widgetset, not mocked window controls. Unexpected form or debugger failures return a nonzero exit code.

For a targeted refresh, `PENGUIN_MANUAL_VIEWS=incremental-find,project-flags` limits which images are saved. `PENGUIN_MANUAL_SKIP_SETUP=1` skips the separate Windows-prefix smoke test; retain its existing provenance records when merging such a capture. Refresh all views for the default complete inventory.


For development layout checks, PENGUIN_MANUAL_LANGUAGE selects a bundled language filename, PENGUIN_MANUAL_FONT_SIZE selects the interface size, and PENGUIN_MANUAL_DARK=1 selects the dark appearance in this disposable fixture. Defaults remain English, 10 points and light appearance. PENGUIN_MANUAL_VIEWS=new-project now captures that dialog and exits before the other views and debugger session. Use a separate output folder for each combination and inspect the native screenshot before recording visual coverage.
