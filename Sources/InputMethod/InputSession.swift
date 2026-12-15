// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import InputMethodKit

final class InputSession {
    private let current = NSRange(location: NSNotFound, length: 0)
    private var raw = ""
    private var composer = Composer()

    func handle(_ event: NSEvent, client: IMKTextInput, settings: @autoclosure () -> Composer, direct: Bool) -> Bool {
        if !event.modifierFlags.intersection([.command, .control, .option]).isEmpty || direct {
            commit(client)
            return false
        }

        switch event.keyCode {
        case 51 where !raw.isEmpty: // Delete a physical key, including a tone modifier.
            raw.removeLast()
            if raw.isEmpty {
                client.insertText("", replacementRange: current)
                return true
            }
        case 53 where !raw.isEmpty: // Escape keeps the original spelling.
            finish(raw, in: client)
            return true
        default:
            if raw.isEmpty { composer = settings() }
            guard let chars = event.characters, chars.count == 1, let key = chars.first,
                  composer.layout.accepts(key, continuing: !raw.isEmpty) else {
                commit(client)
                return false
            }
            if raw.utf8.count == Composer.limit {
                finish(raw, in: client)
                return false
            }
            raw.append(key)
        }
        let marked = composer.word(raw, final: false)
        client.setMarkedText(marked, selectionRange: NSRange(location: marked.utf16.count, length: 0),
                             replacementRange: current)
        return true
    }

    private func finish(_ value: String, in client: IMKTextInput) {
        raw = "" // A client may call commitComposition again during insertion.
        client.insertText(value, replacementRange: current)
    }

    func commit(_ client: IMKTextInput?) {
        guard !raw.isEmpty else { return }
        guard let client else { raw = ""; return }
        finish(composer.word(raw), in: client)
    }
}
