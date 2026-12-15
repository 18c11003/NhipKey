#!/bin/bash
# Copyright (C) 2026 18c11003 and NhipKey contributors
# SPDX-License-Identifier: GPL-3.0-only

# Make the first-install disk image from the same verified ZIP as the updater.
set -euo pipefail
cd "$(dirname "$0")/../dist"
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' ../Resources/InputMethod.plist)
name="NhipKey-$version-macOS"
shasum -a 256 -c "$name.zip.sha256"
work=$(mktemp -d)
ditto -x -k "$name.zip" "$work"
root="$work/$name"
test "$(cat "$root/REVISION.txt")" = "$(git rev-parse HEAD)"
codesign --verify --deep --strict --all-architectures "$root/NhipKey Studio.app"
cat > "$root/BẮT ĐẦU.txt" <<'TXT'
Mở NhipKey Studio, chọn Bắt đầu → Đặt vào Applications.
Thoát Studio, mở lại bản trong ~/Applications rồi bấm Cài bộ gõ.
Xem README.md và Source/docs/GUIDE.md để biết cách cập nhật và gỡ.

Open NhipKey Studio, choose Bắt đầu → Đặt vào Applications.
Quit Studio, reopen it from ~/Applications and choose Cài bộ gõ.
See Source/docs/EN.md for the English guide.
TXT
hdiutil create -quiet -srcfolder "$root" -volname "NhipKey $version" -format UDZO -fs HFS+ "$work/$name.dmg"
hdiutil verify -quiet "$work/$name.dmg"
mv "$work/$name.dmg" .
shasum -a 256 "$name.dmg" > "$name.dmg.sha256"
shasum -a 256 -c "$name.dmg.sha256"
