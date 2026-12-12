#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
root="$PWD"
out="$PWD/build/distribution"
mkdir -p "$out"
xcodebuild -quiet -project AoAo.xcodeproj -scheme AoAo -configuration Release \
  -destination 'generic/platform=macOS' -derivedDataPath "$PWD/build/universal" \
  ONLY_ACTIVE_ARCH=NO 'ARCHS=arm64 x86_64' COPY_PHASE_STRIP=YES build
app="$PWD/build/universal/Build/Products/Release/AoAo.app"
/usr/bin/lipo "$app/Contents/MacOS/AoAo" -verify_arch arm64 x86_64
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")
name="AoAo-$version-macOS-universal.zip"
codesign --verify --deep --strict "$app"
ditto -c -k --norsrc --noextattr --keepParent "$app" "$out/$name"
cd "$out"
unzip -tq "$name"
check=$(mktemp -d "$PWD/verify.XXXXXX")
ditto -x -k "$name" "$check"
codesign --verify --deep --strict "$check/AoAo.app"
test -x "$check/AoAo.app/Contents/MacOS/AoAo"
shasum -a 256 "$name" > "$name.sha256"
cat "$name.sha256"
cd "$root"
./scripts/dmg/package.sh "$out/$name"
