#!/bin/sh
# Builds Compat/native/lib/libpenguin-graphics.a: graphics.h for the programs that
# are compiled for this macOS or Linux, with the parts it uses of SDL3 (window) and
# FreeType (text) and the Liberation fonts inside. Their sources are downloaded once
# to build/native-sources (or PENGUIN_NATIVE_SOURCES) and checked by SHA-256.
# On Linux it needs the headers of X11, Xext and Xrandr.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
OUT=${1:-$HERE/lib}
SOURCES=${PENGUIN_NATIVE_SOURCES:-$ROOT/build/native-sources}
SDL=SDL3-3.4.22
SDL_SHA256=60311d7eb782ba4db8dcf29c01c25e04071973a464a31dd96016dcdbe3ec9427
FREETYPE=freetype-2.15.0
FREETYPE_SHA256=93cd47eb719c325107f2d3cf087d06299e944c3b48a40b55537302304dea1dd5

fetch() { # file, SHA-256, address
  if [ ! -f "$SOURCES/$1" ]; then
    curl -fsSL -o "$SOURCES/$1.part" "$3"
    mv "$SOURCES/$1.part" "$SOURCES/$1"
  fi
  if command -v sha256sum >/dev/null; then SUM=$(sha256sum "$SOURCES/$1"); else SUM=$(shasum -a 256 "$SOURCES/$1"); fi
  [ "${SUM%% *}" = "$2" ] || { echo "Wrong checksum: $SOURCES/$1" >&2; exit 1; }
}
mkdir -p "$SOURCES"
fetch $SDL.tar.gz $SDL_SHA256 "https://github.com/libsdl-org/SDL/releases/download/release-${SDL#SDL3-}/$SDL.tar.gz"
fetch $FREETYPE.tar.xz $FREETYPE_SHA256 "https://downloads.sourceforge.net/project/freetype/freetype2/${FREETYPE#freetype-}/$FREETYPE.tar.xz"

TMP=$(mktemp -d "${TMPDIR:-/tmp}/penguin-graphics.XXXXXX")
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
tar xzf "$SOURCES/$SDL.tar.gz" -C "$TMP"
tar xJf "$SOURCES/$FREETYPE.tar.xz" -C "$TMP"
cd "$TMP"
mv $SDL sdl
mv $FREETYPE freetype

SDL_FOLDERS="src src/atomic src/audio src/audio/dummy src/camera src/camera/dummy src/core src/cpuinfo src/dialog src/dynapi src/events src/filesystem
  src/filesystem/posix src/gpu src/haptic src/haptic/dummy src/hidapi src/io src/io/generic src/joystick src/joystick/dummy src/libm src/loadso/dlopen src/locale
  src/main src/main/generic src/misc src/power src/process src/process/posix src/render src/render/software src/sensor src/sensor/dummy src/stdlib
  src/storage src/storage/generic src/thread src/thread/pthread src/time src/time/unix src/timer src/timer/unix src/tray
  src/tray/dummy src/video src/video/dummy src/video/offscreen src/video/yuv2rgb"
case "$(uname -s)" in
  Darwin)
    FLAGS="-arch arm64 -mmacosx-version-min=26.0"
    SDL_FOLDERS="$SDL_FOLDERS src/dialog/cocoa src/filesystem/cocoa src/locale/macos src/misc/macos src/render/metal src/video/cocoa"
    JOBS=$(sysctl -n hw.ncpu) ;;
  *)
    FLAGS="-fPIC -D_GNU_SOURCE"
    SDL_FOLDERS="$SDL_FOLDERS src/core/linux src/core/unix src/dialog/unix src/filesystem/unix src/locale/unix src/misc/unix src/video/x11"
    JOBS=$(nproc) ;;
esac

# One make rule per file, to use every processor
rule() { # source, options
  OBJECT=$(echo "$1" | tr '/.' '__').o
  OBJECTS="$OBJECTS $OBJECT"
  printf '%s: %s\n\t@$(CC) $(FLAGS) -O2 %s -c $< -o $@\n' "$OBJECT" "$1" "$2" >> rules
}
OBJECTS=
: > rules
mkdir config
cp "$HERE/graphics/SDL_build_config.h" config
for FOLDER in $SDL_FOLDERS; do
  for SOURCE in "sdl/$FOLDER"/*.c "sdl/$FOLDER"/*.m; do
    case "$SOURCE" in *SDL_fcitx.c | *SDL_ibus.c | *SDL_system_theme.c) continue ;; esac # they need D-Bus
    [ -f "$SOURCE" ] || continue
    case "$SOURCE" in *.m) ARC=-fobjc-arc ;; *) ARC= ;; esac
    rule "$SOURCE" "-w $ARC -DSDL_STATIC_LIB -Iconfig -Isdl/include/build_config -Isdl/include -Isdl/src -Isdl/src/video/khronos"
  done
done
cp "$HERE/graphics/ftmodule.h" penguin-ftmodule.h
for SOURCE in base/ftsystem base/ftinit base/ftdebug base/ftbase base/ftbitmap base/ftmm gzip/ftgzip truetype/truetype sfnt/sfnt cff/cff \
    psaux/psaux pshinter/pshinter psnames/psnames raster/raster; do
  rule "freetype/src/$SOURCE.c" "-w -DFT2_BUILD_LIBRARY '-DFT_CONFIG_MODULES_H=<penguin-ftmodule.h>' -I. -Ifreetype/include"
done
cp "$HERE/graphics/bgi.c" "$HERE/graphics/fonts.S" "$ROOT"/Fonts/Liberation/Liberation*-Regular.ttf .
mkdir native common
cp -R "$HERE/include" native/include
cp -R "$HERE/../common/include" common/include
rule bgi.c "-std=gnu11 -Wall -Wextra -Werror ${CFLAGS:-} -Inative/include -isystem sdl/include -isystem sdl/src/video -isystem freetype/include"
rule fonts.S ""
{ printf 'all:%s\n' "$OBJECTS"; cat rules; } > Makefile
make -s -j "$JOBS" CC="${CC:-cc}" FLAGS="$FLAGS" all

mkdir -p "$OUT"
rm -f "$OUT/libpenguin-graphics.a"
# shellcheck disable=SC2086
${AR:-ar} rcs "$OUT/libpenguin-graphics.a" $OBJECTS 2> ar.log || { cat ar.log >&2; exit 1; }
cp sdl/LICENSE.txt "$OUT/SDL3-LICENSE.txt"
cp freetype/docs/FTL.TXT "$OUT/FreeType-LICENSE.txt"
echo "Built $OUT/libpenguin-graphics.a"
