// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import InputMethodKit

final class InputSession {
    private let current = NSRange(location: NSNotFound, length: 0)
    private var raw = ""
    private var composer = Composer()
    private var prefix = Composer.Prefix()
    private var longToken = false
    private var context = WritingContext()

    func handle(_ event: NSEvent, client: IMKTextInput, settings: @autoclosure () -> Composer, direct: Bool) -> Bool {
        if !event.modifierFlags.intersection([.command, .control, .option]).isEmpty || direct {
            commit(client)
            return false
        }

        let key = event.characters.flatMap { $0.count == 1 ? $0.first : nil }
        if context.literal {
            context.end("", rendered: "", before: key, mode: composer.mode)
            return false
        }
        if longToken {
            if event.keyCode == 51 || key.map({ composer.layout.accepts($0, continuing: true) }) == true {
                return false
            }
            longToken = false
        }

        switch event.keyCode {
        case 51 where !raw.isEmpty: // Delete a physical key, including a tone modifier.
            raw.removeLast()
            prefix = composer.parse(raw)
            if raw.isEmpty {
                client.insertText("", replacementRange: current)
                return true
            }
        case 53 where !raw.isEmpty: // Escape keeps the original spelling.
            context = .init()
            finish(raw, in: client)
            return true
        case 49 where !raw.isEmpty && event.modifierFlags.contains(.shift) && composer.mode != .vietnamese:
            var force = composer
            force.mode = .vietnamese
            force.restore = false
            let value = force.render(prefix, raw: raw, final: true)
            context.end(raw, rendered: value, before: " ", mode: composer.mode)
            finish(value, in: client)
            return false
        default:
            if raw.isEmpty { composer = settings() }
            guard let key,
                  composer.layout.accepts(key, continuing: !raw.isEmpty) else {
                let value = composer.render(prefix, raw: raw, final: true, context: context, before: key)
                context.end(raw, rendered: value, before: key, mode: composer.mode)
                if !raw.isEmpty { finish(value, in: client) }
                return false
            }
            if raw.utf8.count == Composer.limit {
                finish(raw, in: client)
                longToken = true
                return false
            }
            raw.append(key)
            composer.append(key, to: &prefix)
        }
        let marked = composer.render(prefix, raw: raw, final: false, context: context)
        client.setMarkedText(marked, selectionRange: NSRange(location: marked.utf16.count, length: 0),
                             replacementRange: current)
        return true
    }

    private func finish(_ value: String, in client: IMKTextInput) {
        raw = "" // A client may call commitComposition again during insertion.
        prefix = Composer.Prefix()
        client.insertText(value, replacementRange: current)
    }

    func commit(_ client: IMKTextInput?) {
        longToken = false
        defer { context = .init() }
        guard !raw.isEmpty else { return }
        guard let client else { raw = ""; prefix = .init(); return }
        finish(composer.render(prefix, raw: raw, final: true, context: context), in: client)
    }
}
