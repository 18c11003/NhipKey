#!/bin/bash
# Copyright (C) 2026 18c11003 and NhipKey contributors
# SPDX-License-Identifier: GPL-3.0-only

set -euo pipefail
cd "$(dirname "$0")/.."
if ! git diff --quiet HEAD -- || [[ -n "$(git ls-files --others --exclude-standard)" ]]; then
    echo "Commit or move pending changes before packaging." >&2
    exit 1
fi
./scripts/build.sh
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' Resources/InputMethod.plist)
name="NhipKey-$version-macOS"
work=$(mktemp -d)
mkdir "$work/$name"
bundle="NhipKey Studio.app"
studio="$work/$name/$bundle"
ditto --norsrc --noextattr "dist/$bundle" "$studio"
codesign --verify --deep --strict --all-architectures "$studio"
for app in "$studio" "$studio/Contents/Helpers/NhipKey.app"; do
    [[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")" == "$version" ]]
    archs=$(lipo -archs "$app"/Contents/MacOS/*)
    [[ " $archs " == *" arm64 "* && " $archs " == *" x86_64 "* ]]
done
cp README.md LICENSE NOTICE.txt "$work/$name/"
git archive --prefix=Source/ HEAD | tar -x -C "$work/$name"
git rev-parse HEAD > "$work/$name/REVISION.txt"
ditto -c -k --norsrc --noextattr --keepParent "$work/$name" "dist/$name.zip"
cd dist
shasum -a 256 "$name.zip" > "$name.zip.sha256"
shasum -a 256 -c "$name.zip.sha256"
