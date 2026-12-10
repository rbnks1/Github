#!/bin/zsh
# Builds Halo.app into ./build (optimized, ad-hoc signed). Needs Xcode or the Command Line Tools.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build .tmp
APP=build/Halo.app
TMPDIR="$PWD/.tmp" swiftc -O -swift-version 5 -target "$(uname -m)-apple-macosx14.0" \
  -module-cache-path "$PWD/.tmp/modcache" \
  -framework Carbon -framework ScreenCaptureKit -framework Speech -framework WebKit -framework AVFoundation \
  Sources/Halo/*.swift -o build/Halo
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
mv build/Halo "$APP/Contents/MacOS/Halo"
cp Resources/Info.plist "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"
echo "Built $APP"
