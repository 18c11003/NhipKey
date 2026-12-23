#!/bin/bash
# Copyright (C) 2026 18c11003 and NhipKey contributors
# SPDX-License-Identifier: GPL-3.0-only

set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build/cache dist
# Keep signing outside cloud-synced checkouts where Finder can add bundle metadata.
work=$(mktemp -d)
export CLANG_MODULE_CACHE_PATH="$PWD/.build/cache"
xcrun swift scripts/Icon.swift "$work"

# Build the offline typing index once, using only English headwords from
# the existing Learn data. Keep the original data and attribution in Learn.
LC_ALL=C sed -nE 's/^[[:space:]]*\["([a-z]+)",.*/\1/p' \
    docs/learn/{words,lexicon,extended,vocabulary,immersion-words,mastery-words}.js \
    | LC_ALL=C sort -u > "$work/NhipKeyEnglish.txt"
if [[ $(wc -l < "$work/NhipKeyEnglish.txt") -lt 50000 ]]; then
    echo "Incomplete English typing index. Check the Learn data format." >&2
    exit 1
fi

bundle() {
    local target="$1" name="$2" executable="$3"
    local sources=(Sources/Core/*.swift Sources/"$target"/*.swift)
    if [[ "$target" == Studio ]]; then sources+=(Sources/InputMethod/TypingPreferences.swift); fi
    local app="$work/$name.app"
    mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
    cp "Resources/$target.plist" "$app/Contents/Info.plist"
    plutil -lint "$app/Contents/Info.plist"
    cp LICENSE "$work/NhipKeyEnglish.txt" "$app/Contents/Resources/"
    cat NOTICE.txt LICENSE > "$app/Contents/Resources/NOTICE.txt"
    cp "$work/NhipKey.icns" "$app/Contents/Resources/"
    if [[ "$target" == InputMethod ]]; then
        cp "$work/Menu.tiff" docs/learn/credits.txt "$app/Contents/Resources/"
    else
        mkdir -p "$app/Contents/Helpers"
        mkdir -p "$app/Contents/Resources/Learn"
        cp docs/learn/{index.html,learn.css,mastery.css,mastery-words.js,examples.js,senses.js,collocations.js,idioms.js,phrases.js,super.js,smart.js,typing-pro.js,reader.js,mastery.js,ultimate.js,ultimate.css,fluent.css,immersion.css,speak.css,personal.css,personal.js,drills.js,voice.js,shadow.js,journey.js,pace.js,vocabulary.js,conversation.js,immersion-words.js,usage.js,dialogues.js,studio.js,review.js,challenge.js,courses.js,practice.js,memory.js,learn.js,words.js,lexicon.js,extended.js,credits.txt,cefrj.js,octanove.js,academy.js,battle.js,coach.js,dictionary.js,listening.js} "$app/Contents/Resources/Learn/"
        cp Resources/UpdateKey.txt "$app/Contents/Resources/"
        ditto --norsrc --noextattr dist/NhipKey.app "$app/Contents/Helpers/NhipKey.app"
    fi
    for arch in arm64 x86_64; do
        xcrun swiftc -O -whole-module-optimization -target "$arch-apple-macos13.0" \
            -module-name "$executable" "${sources[@]}" \
            -o "$work/$executable-$arch"
    done
    lipo -create "$work/$executable-arm64" "$work/$executable-x86_64" \
        -output "$app/Contents/MacOS/$executable"
    /usr/bin/xattr -cr "$app"
    codesign --force --sign - --timestamp=none "$app"
    codesign --verify --strict --all-architectures "$app"
    lipo -archs "$app/Contents/MacOS/$executable"
    if [[ -e "dist/$name.app" ]]; then
        mv "dist/$name.app" "$work/previous-$target.app"
    fi
    mv "$app" dist/
}
bundle InputMethod NhipKey NhipKey
bundle Studio "NhipKey Studio" NhipKeyStudio
