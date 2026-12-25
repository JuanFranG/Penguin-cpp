#!/bin/bash
# Builds Penguin cpp for macOS (Apple Silicon):
#   build/macos/Penguin cpp.app
#   build/macos/Penguin-cpp-<version>-arm64.dmg
# usage: packaging/build-macos.sh [--no-build] [--app-only]
#   --no-build  package the ./penguin-cpp already built (Release, Cocoa)
# The build needs Lazarus 3.8 and Free Pascal 3.2.4 (3.2.2 cannot link
# Cocoa programs with the current linker); LAZBUILD is the lazbuild to run,
# with its options, e.g.
#   LAZBUILD="$HOME/lazarus/lazbuild --lazarusdir=$HOME/lazarus --compiler=$HOME/fpc/bin/fpc"
# The app is not signed by a developer: it is sealed ad hoc, with no
# identity ("LEEME - README.txt" in the disk image tells how to open it the
# first time).
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT"

VERSION=$(sed -n "s/^ *DEVCPP_VERSION *= *'\([^']*\)'.*/\1/p" Source/Version.pas | tr -d '\r')
[ -n "$VERSION" ] || { echo "No version in Source/Version.pas" >&2; exit 1; }

BUILD=true
APP_ONLY=false
for ARG in "$@"; do
  case "$ARG" in
    --no-build) BUILD=false ;;
    --app-only) APP_ONLY=true ;;
    *) echo "Unknown option: $ARG" >&2; exit 1 ;;
  esac
done
if [ "$BUILD" = true ]; then
  ${LAZBUILD:-lazbuild} -B --ws=cocoa Source/penguin-cpp.lpi
fi
[ -x penguin-cpp ] || { echo "Build penguin-cpp first" >&2; exit 1; }
[ "$(lipo -archs penguin-cpp)" = arm64 ] || { echo "penguin-cpp is not an arm64 program" >&2; exit 1; }
MINOS=$(otool -arch arm64 -l penguin-cpp | awk '/minos / {print $2; exit}')
[ "$MINOS" = 27.0 ] || { echo "Rebuild Penguin with its macOS 27 deployment target" >&2; exit 1; }

OUT=${MACOS_OUTPUT_DIR:-$ROOT/build/macos}
APP=$OUT/Penguin\ cpp.app
DMG=$OUT/Penguin-cpp-$VERSION-arm64.dmg
rm -rf "$APP" "$DMG" "$OUT/dmg"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

# The program, without its local symbols (strip signs it again, as the
# linker did)
install -m 755 penguin-cpp "$APP/Contents/MacOS/penguin-cpp"
/usr/bin/strip -x "$APP/Contents/MacOS/penguin-cpp"
codesign --force --sign - "$APP/Contents/MacOS/penguin-cpp"
codesign --verify "$APP/Contents/MacOS/penguin-cpp"

# Its files, in Contents/Resources (where the program looks
# for them): only what git tracks, nothing left over from a build
RES=$APP/Contents/Resources
for DIR in Lang Templates Icons AStyle/doc ClangFormat/doc Compat/common Compat/windows Compat/native/include Compat/native/src \
    Compat/native/graphics Compat/native/build-library.sh Compat/native/build-graphics.sh; do
  git ls-files -z -- "$DIR" | while IFS= read -r -d '' FILE; do
    install -d "$RES/$(dirname "$FILE")"
    install -m 644 "$FILE" "$RES/$FILE"
  done
done
# conio.h, system() and graphics.h for the programs compiled for this system
Compat/native/build-library.sh "$RES/Compat/native/lib"
Compat/native/build-graphics.sh "$RES/Compat/native/lib"
install -m 644 Compat/native/LICENSE "$RES/Compat/native/LICENSE"
# "Export for another computer" sends their sources, with the fonts they need
chmod 755 "$RES/Compat/native/"build-*.sh
install -d "$RES/Fonts/Liberation"
install -m 644 Fonts/Liberation/LICENSE Fonts/Liberation/Liberation*-Regular.ttf "$RES/Fonts/Liberation/"
# The documentation without its pictures, which are on the website
python3 packaging/build-offline-manual.py "$RES/Manual"
install -m 644 COPYING.txt LICENSE "$RES/"
install -d "$RES/packaging"
install -m 644 packaging/install-macos.sh "$RES/packaging/"

# Artistic Style, the code formatter (MIT, its license is in AStyle/doc):
# macOS has none, so it goes next to the program, built from its source,
# downloaded once and checked against the checksum Homebrew uses
ASTYLE_VERSION=3.6.20
ASTYLE_SHA256=b058f3e176334dba65477fd126105d3df4eab9e954eab1c76b568cd5370cfbe9
ASTYLE_TAR=$OUT/astyle-$ASTYLE_VERSION.tar.bz2
if [ ! -f "$ASTYLE_TAR" ]; then
  curl -fsSL -o "$ASTYLE_TAR.part" \
    "https://downloads.sourceforge.net/project/astyle/astyle/astyle%20${ASTYLE_VERSION%.*}/astyle-$ASTYLE_VERSION.tar.bz2"
  mv "$ASTYLE_TAR.part" "$ASTYLE_TAR"
fi
echo "$ASTYLE_SHA256  $ASTYLE_TAR" | shasum -a 256 -c -
ASTYLE_SRC=$OUT/astyle-$ASTYLE_VERSION
rm -rf "$ASTYLE_SRC"
tar -xjf "$ASTYLE_TAR" -C "$OUT"
clang++ -O2 -std=c++17 -mmacosx-version-min=27.0 -o "$APP/Contents/MacOS/astyle" "$ASTYLE_SRC"/src/*.cpp
rm -rf "$ASTYLE_SRC"
"$APP/Contents/MacOS/astyle" --version

# The icon, from the Linux one's sizes
ICONSET=$OUT/penguin-cpp.iconset
rm -rf "$ICONSET"
mkdir -p "$ICONSET"
PNG=Source/Images/AppIcon/hicolor
for SIZE in 16 32 128 256 512; do
  cp "$PNG/${SIZE}x$SIZE/apps/penguin-cpp.png" "$ICONSET/icon_${SIZE}x$SIZE.png"
done
cp "$PNG/32x32/apps/penguin-cpp.png" "$ICONSET/icon_16x16@2x.png"
cp "$PNG/64x64/apps/penguin-cpp.png" "$ICONSET/icon_32x32@2x.png"
cp "$PNG/256x256/apps/penguin-cpp.png" "$ICONSET/icon_128x128@2x.png"
cp "$PNG/512x512/apps/penguin-cpp.png" "$ICONSET/icon_256x256@2x.png"
cp Source/Images/AppIcon/penguin-cpp-large.png "$ICONSET/icon_512x512@2x.png" # 1024
iconutil -c icns -o "$RES/penguin-cpp.icns" "$ICONSET"
rm -rf "$ICONSET"

sed "s/@VERSION@/$VERSION/g" packaging/Info.plist.in > "$APP/Contents/Info.plist"
plutil -lint "$APP/Contents/Info.plist"
printf 'APPLpeng' > "$APP/Contents/PkgInfo"

# Sealed ad hoc (free, no Apple account): the linker's signature covers only
# the program, and an app whose files are not sealed with it is "damaged"
# for macOS once downloaded. Sealed, macOS only asks the user to allow it.
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"
echo "Built $APP"
[ "$APP_ONLY" = false ] || exit 0

# The disk image: the app, the Applications folder to drag it to, and how
# to open it the first time
STAGE=$OUT/dmg
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
install -m 644 packaging/macos-LEEME.txt "$STAGE/LEEME - README.txt"
hdiutil create -quiet -volname "Penguin cpp $VERSION" -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov "$DMG"
rm -rf "$STAGE"
hdiutil verify -quiet "$DMG"
echo "Built $DMG"
