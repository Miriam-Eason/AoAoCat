#!/bin/bash
# Build an installer from a previously verified universal ZIP.
set -euo pipefail
cd "$(dirname "$0")/../.."
archive=${1:?Pass the release ZIP path}
out="$PWD/build/distribution"
mkdir -p "$out"
work=$(mktemp -d "$PWD/build/dmg.XXXXXX")
ditto -x -k "$archive" "$work"
app="$work/AoAo.app"
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")
name="AoAo-$version-macOS-universal.dmg"
codesign --verify --deep --strict "$app"
lipo "$app/Contents/MacOS/AoAo" -verify_arch arm64 x86_64

envdir="$PWD/build/dmg-env"
if [[ ! -x "$envdir/bin/python" ]]; then
    python3 -m venv "$envdir"
fi
"$envdir/bin/python" -m pip install --disable-pip-version-check -q -r scripts/dmg/requirements.txt
swift -module-cache-path "$PWD/build/cache" scripts/dmg/Background.swift
"$envdir/bin/dmgbuild" -s scripts/dmg/layout.py -Dapp="$app" AoAo "$work/$name"

hdiutil verify "$work/$name" -quiet
mount="$work/volume"
mkdir "$mount"
hdiutil attach "$work/$name" -mountpoint "$mount" -nobrowse -readonly -quiet
trap 'hdiutil detach "$mount" -quiet' EXIT
test "$(readlink "$mount/Applications")" = /Applications
test -s "$mount/.background.tiff"
"$envdir/bin/python" scripts/dmg/verify.py "$mount/.DS_Store"
codesign --verify --deep --strict "$mount/AoAo.app"
ditto "$mount/AoAo.app" "$work/copied/AoAo.app"
codesign --verify --deep --strict "$work/copied/AoAo.app"
diff -qr "$app" "$work/copied/AoAo.app"
hdiutil detach "$mount" -quiet
trap - EXIT
mv "$work/$name" "$out/$name"
cd "$out"
shasum -a 256 "$name" > "$name.sha256"
cat "$name.sha256"
