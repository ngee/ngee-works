#!/bin/bash
# Builds "ngee Works.app" in ~/Library/Caches/ngee-works-build
set -euo pipefail
cd "$(dirname "$0")"
# Set ARCHS="--arch arm64 --arch x86_64" for a build that also runs on Intel Macs.
swift build -c release ${ARCHS:-}
# Assembled outside Documents: macOS tags files there, and codesign rejects the tags.
OUT="$HOME/Library/Caches/ngee-works-build"
APP="$OUT/ngee Works.app"
rm -rf "$OUT"
mkdir -p "$OUT"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$(swift build -c release ${ARCHS:-} --show-bin-path)/Works" "$APP/Contents/MacOS/"
swift Icon/make_icon.swift "$OUT/AppIcon.iconset"
iconutil -c icns "$OUT/AppIcon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>ngee Works</string>
  <key>CFBundleIdentifier</key><string>local.ngee.works</string>
  <key>CFBundleExecutable</key><string>Works</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.2</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
</dict></plist>
PLIST
IDENTITY=${SIGN:-$(security find-identity -v -p codesigning | awk '/Apple Development/ {print $2; exit}')}
codesign --force --options runtime --sign "${IDENTITY:--}" "$APP"
echo "Built $APP"
