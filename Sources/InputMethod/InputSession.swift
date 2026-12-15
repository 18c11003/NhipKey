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
    private var markedLength = 0
    private var lastKeyTime: TimeInterval = 0
    private var updatingClient = false

    // Some editors unmark the word themselves before notifying IMK. Replaying it
    // then would replace whatever the user selected in the meantime. IMK uses
    // (NSNotFound, NSNotFound) when the editor cannot supply ranges at all.
    private func stillMarked(in client: IMKTextInput) -> Bool {
        let range = client.markedRange()
        if range.length == NSNotFound { return true }
        if range.location == NSNotFound { return false }
        // Some clients only expose a zero range. Avoid treating this as an
        // absolute offset or writing to a cached location in the document.
        return range.length == markedLength || (range.location == 0 && range.length == 0)
    }

    private func resetWord() {
        raw = ""
        prefix = .init()
        markedLength = 0
        lastKeyTime = 0
    }

    func reset() {
        resetWord()
        longToken = false
        context = .init()
    }

    func handle(_ event: NSEvent, client: IMKTextInput, settings: @autoclosure () -> Composer, direct: Bool) -> Bool {
        guard !updatingClient else { return false }
        if direct || !event.modifierFlags.isDisjoint(with: [.command, .control, .option]) {
            commit(client)
            return false
        }

        let key = event.characters.flatMap { $0.utf8.count == 1 ? $0.first : nil }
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

        updatingClient = true
        defer { updatingClient = false }
        if !raw.isEmpty {
            // Keep the uninterrupted letter path free of cross-process reads.
            // A pause only triggers validation, never a timed commit.
            let editing = event.keyCode == 51 || event.keyCode == 53
            let continues = key.map { composer.layout.accepts($0, continuing: true) } ?? false
            if (editing || !continues || event.timestamp - lastKeyTime > 0.25 || raw.utf8.count == Composer.limit),
               !stillMarked(in: client) {
                reset()
                if editing || !continues { return false }
            }
        }

        switch event.keyCode {
        case 51 where !raw.isEmpty:
            raw.removeLast()
            if raw.isEmpty {
                finish("", in: client)
                return true
            }
            prefix = composer.parse(raw)
        case 53 where !raw.isEmpty:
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
            guard let key, composer.layout.accepts(key, continuing: !raw.isEmpty) else {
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
        markedLength = marked.utf16.count
        lastKeyTime = event.timestamp
        client.setMarkedText(marked, selectionRange: NSRange(location: markedLength, length: 0),
                             replacementRange: current)
        return true
    }

    private func finish(_ value: String, in client: IMKTextInput) {
        resetWord()
        client.insertText(value, replacementRange: current)
    }

    // setMarkedText and insertText can synchronously call back into IMK.
    func commit(_ client: IMKTextInput?, original: Bool = false) {
        guard !updatingClient else { return }
        updatingClient = true
        defer { reset(); updatingClient = false }
        guard !raw.isEmpty, let client, stillMarked(in: client) else { return }
        let value = original ? raw : composer.render(prefix, raw: raw, final: true, context: context)
        finish(value, in: client)
    }
}
