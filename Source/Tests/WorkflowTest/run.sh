#!/bin/sh
# One exercise from beginning to end, with the actions of the IDE: create, fix an
# error, run, change the target, debug, profile, print to PDF, export and reopen.
# usage: Source/Tests/WorkflowTest/run.sh DATA OUTPUT
#   DATA    what a package installs (Contents/Resources of the app, or
#           /usr/share/penguin-cpp); with Compat/windows/toolchain and runtime the
#           Windows steps run too
#   OUTPUT  a new folder for the .zip files, the PDFs and the drawings
# Windows are simulated and nothing reaches a printer. With PENGUIN_WORKFLOW_LINUX,
# the name of a running Docker container, the .zip for Linux is compiled there.
set -eu
ROOT=$(cd "$(dirname "$0")/../../.." && pwd)
DATA=$(cd "$1" && pwd)
mkdir "$2"
OUT=$(cd "$2" && pwd)
cd "$ROOT"
case "$(uname -s)" in Darwin) WS=${WS:-cocoa} ;; *) WS=${WS:-qt5} ;; esac
BUILD=Source/Tests/SafetyTest/build
mkdir -p "$BUILD"
[ -n "${PENGUIN_WORKFLOW_BUILT:-}" ] ||
  ${LAZBUILD:-lazbuild} -B --ws="$WS" Source/Tests/SafetyTest/integrationtest.lpi > "$BUILD/integration-build.log" 2>&1
TEST_DIR=$(mktemp -d "${TMPDIR:-/tmp}/penguin-workflow.XXXXXX")
trap 'rm -rf "$TEST_DIR"' EXIT HUP INT TERM
mkdir -p "$TEST_DIR/home"
HOME="$TEST_DIR/home" XDG_CONFIG_HOME="$TEST_DIR/home/.config" SDL_VIDEODRIVER=dummy PENGUIN_PRINT_FILE="$OUT/printimage.pdf" \
  PENGUIN_GUI_SCREENSHOTS="$OUT/pantallas" PENGUIN_WORKFLOW="$OUT" PENGUIN_WORKFLOW_DATA="$DATA" \
  "$ROOT/$BUILD/integrationtest" -c "$TEST_DIR" > "$OUT/flujo.log" 2>&1 || { tail -40 "$OUT/flujo.log"; exit 1; }
sed -n '/^== 1/,$p' "$OUT/flujo.log" | grep -E '^(==|\[(OK|SKIP|FAIL)\])'
if [ -n "${PENGUIN_WORKFLOW_LINUX:-}" ]; then
  printf '\n== 11. Compilar el .zip en un Linux limpio, solo con su guia\n'
  docker cp "$OUT/para-Linux.zip" "$PENGUIN_WORKFLOW_LINUX:/tmp/para-Linux.zip"
  docker exec -u "${PENGUIN_WORKFLOW_USER:-tester}" "$PENGUIN_WORKFLOW_LINUX" sh -c '
    set -e; rm -rf ~/flujo; mkdir ~/flujo; cd ~/flujo; unzip -q /tmp/para-Linux.zip; cd */; grep -q "sudo apt install" LEEME.txt
    $(grep -oE "sudo apt install .*" LEEME.txt) -y > apt.log 2>&1; make > make.log 2>&1 || { tail -20 make.log; exit 1; }
    status=0; SDL_VIDEODRIVER=dummy PENGUIN_PRINT_FILE=p.pdf ./figuras < /dev/null || status=$?; [ "$status" = 5 ]'
  echo '[OK] sigue la guia, compila y dibuja'
  docker exec "$PENGUIN_WORKFLOW_LINUX" sh -c 'cat /home/*/flujo/*/figuras.bmp' > "$OUT/dibujo-linux.bmp"
  cmp "$OUT/dibujo-linux.bmp" "$OUT/dibujo-nativo.bmp" && echo '[OK] el dibujo es identico al de este equipo'
fi
