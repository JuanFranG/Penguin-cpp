#!/bin/sh
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$HERE/build"
fpc -vewn -Fu"$HERE/../.." -FU"$HERE/build" -FE"$HERE/build" "$HERE/pdfprinttest.lpr"
TEST_DIR=$(mktemp -d)
trap 'rm -rf "$TEST_DIR"' EXIT
printf '#!/bin/sh\nexit 0\n' > "$TEST_DIR/lp"
chmod +x "$TEST_DIR/lp"
PATH="$TEST_DIR:$PATH" "$HERE/build/pdfprinttest" 1
printf '#!/bin/sh\ntrap "" TERM\nexec sleep 60\n' > "$TEST_DIR/lp"
PATH="$TEST_DIR:$PATH" "$HERE/build/pdfprinttest" 0
printf '#!/bin/sh\nwhile :; do echo output; done\n' > "$TEST_DIR/lp"
PATH="$TEST_DIR:$PATH" "$HERE/build/pdfprinttest" 0
