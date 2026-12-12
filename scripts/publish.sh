#!/bin/bash
# Publish a new version only. Never replace assets of an existing release.
set -euo pipefail
cd "$(dirname "$0")/.."
notes=${1:?Usage: scripts/publish.sh path/to/release-notes.md}
test -s "$notes"
[[ -z "$(git status --porcelain)" ]] || { echo "Commit your changes first." >&2; exit 1; }
commit=$(git rev-parse HEAD)
[[ "$(git ls-remote origin refs/heads/main | cut -f1)" = "$commit" ]] || {
    echo "Push this commit to origin/main before publishing." >&2; exit 1;
}
./scripts/test.sh
./scripts/release.sh
app=build/universal/Build/Products/Release/AoAo.app
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")
tag="v$version"
base="build/distribution/AoAo-$version-macOS-universal"
if gh release view "$tag" >/dev/null 2>&1 || [[ -n "$(git ls-remote origin "refs/tags/$tag")" ]]; then
    echo "$tag already exists. Bump the version for a new release." >&2
    exit 1
fi
[[ "$(git rev-parse HEAD)" = "$commit" && -z "$(git status --porcelain)" ]]
body=$(mktemp "$PWD/build/notes.XXXXXX")
cat "$notes" > "$body"
cat >> "$body" <<TEXT

## 安装

下载 **AoAo-$version-macOS-universal.dmg**，双击打开，将左侧 AoAo 拖至右侧 Applications，然后推出磁盘映像。从「应用程序」启动 AoAo。升级前请先从菜单栏退出旧版。

另附 ZIP 备用包及两种格式的 SHA-256 校验文件。适用于 macOS 14 及以上的 Apple Silicon 和 Intel Mac。本版为本地签名，未经过 Apple 公证，首次打开请参阅 [Apple 官方说明](https://support.apple.com/zh-cn/102445)。
TEXT
gh release create "$tag" --target "$commit" --title "AoAo $tag" --notes-file "$body" --latest \
    "$base.dmg" "$base.dmg.sha256" "$base.zip" "$base.zip.sha256"
./scripts/dmg/verify-download.sh "$base.dmg"
