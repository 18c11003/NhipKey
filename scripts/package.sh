#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/InputMethod.plist)
name="NhipKey-$version-macOS"
work=$(mktemp -d)
mkdir "$work/$name"
for app in "NhipKey" "NhipKey Studio"; do
    bundle="dist/$app.app"
    [[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$bundle/Contents/Info.plist")" == "$version" ]]
    ditto --norsrc --noextattr "$bundle" "$work/$name/$app.app"
    codesign --verify --strict --all-architectures "$work/$name/$app.app"
done
cp README.md "$work/$name/README.md"
ditto -c -k --norsrc --noextattr --keepParent "$work/$name" "dist/$name.zip"
cd dist
shasum -a 256 "$name.zip" > "$name.zip.sha256"
shasum -a 256 -c "$name.zip.sha256"
