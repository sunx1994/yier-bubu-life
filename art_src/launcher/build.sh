#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
src=art_src/launcher
app=打工熊的一天.app
dest="$app/Contents"
mkdir -p "$dest/MacOS" "$dest/Resources"
touch "$dest/Resources/.gdignore"
cp "$src/Info.plist" "$dest/Info.plist"
clang -arch x86_64 -mmacosx-version-min=10.15 -fobjc-arc -Os -Wall -Wextra -framework Cocoa "$src/main.m" -o "$dest/MacOS/BearDay"

# Package the game's existing bear rendering at Finder icon resolutions.
sips -s format icns -z 512 512 assets/bear/front.png --out "$dest/Resources/Bear.icns" >/dev/null
codesign -s - --force "$app"
codesign --verify --strict "$app"
"$dest/MacOS/BearDay" --check
