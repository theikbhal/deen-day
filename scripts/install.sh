#!/usr/bin/env bash
# Builds Deen Day, makes the .app + icon, installs to /Applications, adds a Desktop shortcut.
set -euo pipefail
cd "$(dirname "$0")/.."
swift build -c release
BIN="$(swift build -c release --show-bin-path)/DeenDay"
APP="build/DeenDay.app"
rm -rf build && mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/DeenDay"
cp scripts/Info.plist "$APP/Contents/Info.plist"
swift scripts/make_icon.swift build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
codesign --force --deep -s - "$APP"
DEST=/Applications
[ -w "$DEST" ] || { DEST="$HOME/Applications"; mkdir -p "$DEST"; }
rm -rf "$DEST/DeenDay.app" && cp -R "$APP" "$DEST/"
rm -f "$HOME/Desktop/DeenDay"
osascript -e "tell application \"Finder\" to make new alias file to POSIX file \"$DEST/DeenDay.app\" at desktop" >/dev/null
echo "Installed: $DEST/DeenDay.app (+ Desktop shortcut)"
open "$DEST/DeenDay.app"
