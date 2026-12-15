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
for app in "NhipKey" "NhipKey Studio"; do
    bundle="dist/$app.app"
    [[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$bundle/Contents/Info.plist")" == "$version" ]]
    ditto --norsrc --noextattr "$bundle" "$work/$name/$app.app"
    codesign --verify --strict --all-architectures "$work/$name/$app.app"
done
cp README.md LICENSE NOTICE.txt "$work/$name/"
git archive --prefix=Source/ HEAD | tar -x -C "$work/$name"
git rev-parse HEAD > "$work/$name/REVISION.txt"
ditto -c -k --norsrc --noextattr --keepParent "$work/$name" "dist/$name.zip"
cd dist
shasum -a 256 "$name.zip" > "$name.zip.sha256"
shasum -a 256 -c "$name.zip.sha256"
