#!/bin/bash
# Builds dist/ngee-Works-<version>.dmg with the app, a shortcut to Applications and a Read Me.
set -euo pipefail
cd "$(dirname "$0")"
# SIGN=- : no personal certificate (it contains an email address) in what gets shared.
SIGN=- ARCHS="--arch arm64 --arch x86_64" ./build.sh
OUT="$HOME/Library/Caches/ngee-works-build"
APP="$OUT/ngee Works.app"
VERSION=$(plutil -extract CFBundleShortVersionString raw "$APP/Contents/Info.plist")
rm -rf "$OUT/dmg"
mkdir -p "$OUT/dmg" dist
ditto "$APP" "$OUT/dmg/ngee Works.app"
ln -s /Applications "$OUT/dmg/Applications"
# The same text as the README on GitHub.
python3 make_readme.py "$OUT/dmg/Read Me.html"
hdiutil create -quiet -volname "ngee Works" -srcfolder "$OUT/dmg" -ov -format UDZO "dist/ngee-Works-$VERSION.dmg"
hdiutil verify -quiet "dist/ngee-Works-$VERSION.dmg"
echo "Wrote dist/ngee-Works-$VERSION.dmg"
