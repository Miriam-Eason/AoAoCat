#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
xcodebuild -quiet -project AoAo.xcodeproj -scheme AoAo -configuration Release -derivedDataPath "$PWD/build" build
app=build/Build/Products/Release/AoAo.app
codesign --verify --strict "$app"
for pose in idle happy blink tail face; do
  test -s "$app/Contents/Resources/Characters/AoAo/PixelDetailed/$pose.png"
done
echo "$PWD/$app"
art="$app/Contents/Resources/Characters/AoAo/PixelDetailed"
for name in pet sleep rise wash stand side sun belly nap; do
  for i in {0..7}; do test -s "$art/$name$i.png"; done
done
for asset in bed.png hello.wav answer.wav chirp.wav; do test -s "$art/$asset"; done
for i in {0..23}; do test -s "$art/stride$i.png"; done
