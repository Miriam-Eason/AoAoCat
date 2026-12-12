#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
file=${1:?Pass the local DMG to compare}
name=$(basename "$file")
version=${name#AoAo-}
version=${version%-macOS-universal.dmg}
url="https://github.com/Miriam-Eason/AoAoCat/releases/download/v$version"
check=$(mktemp -d "$PWD/build/download.XXXXXX")
for suffix in '' .sha256; do
    curl -q -fsSL --retry 3 --retry-all-errors --max-time 180 \
        "$url/$name$suffix" -o "$check/$name$suffix"
    cmp "$file$suffix" "$check/$name$suffix"
done
cd "$check"
shasum -a 256 -c "$name.sha256"
hdiutil verify "$name" -quiet
