#!/bin/sh
# Bouwt "build/Steam Kiezer.app".
set -e
cd "$(dirname "$0")"
APP="build/Steam Kiezer.app"
mkdir -p build
rm -rf "$APP"
osacompile -o "$APP" src/SteamKiezer.applescript
plutil -replace CFBundleIdentifier -string "local.steam-kiezer" "$APP/Contents/Info.plist"
plutil -replace CFBundleShortVersionString -string "1.0" "$APP/Contents/Info.plist"
plutil -replace NSAppleEventsUsageDescription -string "Nodig om Steam voor Mac netjes af te sluiten." "$APP/Contents/Info.plist"
codesign --force --sign - "$APP"
echo "Klaar: $APP"
