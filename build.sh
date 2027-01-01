#!/bin/sh
# Bouwt "build/Steam Kiezer.app". Met "./build.sh test" draaien de tests.
set -e
cd "$(dirname "$0")"
mkdir -p build

if [ "$1" = "test" ]; then
    swiftc -o build/tests src/GamepadInput.swift tests/main.swift
    exec build/tests
fi

STEAM_ICON="/Applications/Steam.app/Contents/Resources/Steam.icns"
if [ ! -f "$STEAM_ICON" ]; then
    echo "Steam staat niet in Programma's. Installeer het eerst: brew install --cask steam" >&2
    exit 1
fi

APP="build/Steam Kiezer.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
swiftc -O -target arm64-apple-macos14.0 -o "$APP/Contents/MacOS/SteamKiezer" src/*.swift
# Het Dock-icoon komt van je eigen Steam en zit dus niet in deze repository.
cp "$STEAM_ICON" "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>SteamKiezer</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundleIdentifier</key><string>local.steam-kiezer</string>
    <key>CFBundleName</key><string>Steam Kiezer</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>2.1</string>
    <key>CFBundleVersion</key><string>3</string>
    <key>LSApplicationCategoryType</key><string>public.app-category.games</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>GCSupportsControllerUserInteraction</key><true/>
</dict>
</plist>
PLIST
codesign --force --sign - "$APP"
echo "Klaar: $APP"
