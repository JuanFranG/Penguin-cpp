#!/bin/sh
# Builds Compat/native/lib/libpenguin-native.a: system() and conio.h for the
# programs that are compiled for this macOS or Linux.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
OUT=${1:-$HERE/lib}
TMP=$(mktemp -d "${TMPDIR:-/tmp}/penguin-native.XXXXXX")
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
case "$(uname -s)" in
  Darwin) FLAGS="-arch arm64 -mmacosx-version-min=26.0" ;;
  *) FLAGS="-fPIC" ;;
esac
for SOURCE in "$HERE"/src/*.c; do
  ${CC:-cc} -std=c11 -O2 -Wall -Wextra -Werror $FLAGS ${CFLAGS:-} -c "$SOURCE" -o "$TMP/$(basename "$SOURCE" .c).o"
done
mkdir -p "$OUT"
rm -f "$OUT/libpenguin-native.a"
${AR:-ar} rcs "$OUT/libpenguin-native.a" "$TMP"/*.o
echo "Built $OUT/libpenguin-native.a"
