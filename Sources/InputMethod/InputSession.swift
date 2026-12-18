// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import InputMethodKit

final class InputSession {
    private let current = NSRange(location: NSNotFound, length: 0)
    private var raw = ""
    private var composer = Composer()
    private var prefix = Composer.Prefix()
    private var macroBoundary = true
    private var longToken = false
    private var context = WritingContext()
    private var guarded = false
    private var checkSelection = true
    private var mixedNormalization = false
    private var markedStart: Int?
    private var decomposedLength = 0
    private var markedLength = 0
    private var lastKeyTime: TimeInterval = 0
    private var updatingClient = false
    private struct Recovery {
        let range: NSRange
        let expected: String
        let original: String
        let timestamp: TimeInterval
    }
    private var recovery: Recovery?
    private var expiry: DispatchWorkItem?

    private func forgetRecovery() {
        recovery = nil
        expiry?.cancel()
        expiry = nil
    }

    private func rememberSpace(_ value: String, at time: TimeInterval) {
        guard let start = markedStart, start >= 0, start < NSNotFound - Composer.limit - 1,
              value != raw, !value.isEmpty else { return }
        let expected = value + " "
        recovery = Recovery(range: NSRange(location: start, length: expected.utf16.count),
                            expected: expected, original: raw + " ", timestamp: time)
        let task = DispatchWorkItem { [weak self] in self?.forgetRecovery() }
        expiry = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 4, execute: task)
    }

    // Recover only on the very next key. No delete events, clipboard access,
    // text history or fallback insertion if the client cannot confirm the range.
    private func recover(_ saved: Recovery, in client: IMKTextInput) -> Bool {
        updatingClient = true
        defer { updatingClient = false }
        let end = NSRange(location: NSMaxRange(saved.range), length: 0)
        let mark = client.markedRange()
        // NSTextView can report a zero-length mark at the end of a document.
        // Chromium also uses NSNotFound for the absence of a composition.
        let unmarked = mark.length == 0 || (mark.location == NSNotFound && mark.length == NSNotFound)
        guard unmarked, client.selectedRange() == end,
              let text = client.attributedSubstring(from: saved.range)?.string,
              text.utf16.elementsEqual(saved.expected.utf16), client.selectedRange() == end,
              client.markedRange() == mark else { return false }
        reset()
        client.insertText(saved.original, replacementRange: saved.range)
        return true
    }

    // Some editors unmark the word themselves before notifying IMK. Replaying it
    // then would replace whatever the user selected in the meantime. IMK uses
    // (NSNotFound, NSNotFound) when the editor cannot supply ranges at all.
    private func stillMarked(in client: IMKTextInput) -> Bool {
        let range = client.markedRange()
        if range.length == NSNotFound { markedStart = nil; return true }
        if range.location == NSNotFound { return false }
        // Some clients only expose a zero range. Avoid treating this as an
        // absolute offset or writing to a cached location in the document.
        if range.location == 0 && range.length == 0 { markedStart = nil; return true }
        // In Word, a Vietnamese vowel can retain its shape as one code
        // unit and carry a separate tone. Require the same start and caret.
        let partial = mixedNormalization && range.length > markedLength && range.length < decomposedLength
        guard range.length == markedLength || (guarded && (range.length == decomposedLength || partial)) else { return false }
        if let start = markedStart, start != range.location { return false }
        markedStart = range.location
        if guarded {
            // Word may report decomposed Vietnamese. Chromium clients can
            // move a mark of equal length to a different field during focus changes.
            // Chrome and VS Code can report an unrelated selection during composition.
            // The marked range remains authoritative in that case.
            guard checkSelection else { return true }
            let caret = client.selectedRange()
            if caret.location != NSNotFound && caret.length != NSNotFound &&
                !(caret.location == 0 && caret.length == 0) {
                guard caret.location >= range.location,
                      caret.location - range.location <= range.length,
                      caret.length <= range.length - (caret.location - range.location) else { return false }
            }
        }
        return true
    }

    private func resetWord() {
        raw = ""
        prefix = .init()
        markedLength = 0
        markedStart = nil
        decomposedLength = 0
        lastKeyTime = 0
    }

    func reset() {
        forgetRecovery()
        resetWord()
        macroBoundary = true
        longToken = false
        context = .init()
    }

    func handle(_ event: NSEvent, client: IMKTextInput, settings: @autoclosure () -> Composer, direct: Bool,
                macros: [String: TextMacro] = [:], guarded: Bool = false, deferredRanges: Bool = false,
                checkSelection: Bool = true, mixedNormalization: Bool = false,
                quickRecovery: Bool = false) -> Bool {
        guard !updatingClient else { return false }
        if let saved = recovery {
            forgetRecovery()
            if quickRecovery, !direct, !event.isARepeat, event.keyCode == 53,
               event.modifierFlags.intersection([.shift, .option, .command, .control]) == .option,
               (0...4).contains(event.timestamp - saved.timestamp), recover(saved, in: client) {
                return true
            }
        }
        if direct || !event.modifierFlags.isDisjoint(with: [.command, .control, .option]) {
            commit(client)
            if direct { macroBoundary = [36, 48, 49, 76].contains(event.keyCode) }
            return false
        }

        // A new field or caret position invalidates all context, even during a
        // URL or a long token. Leave navigation and selection to the host.
        switch event.keyCode {
        case 36, 48, 76, 115, 116, 119, 121, 123...126:
            commit(client)
            reset()
            return false
        case 51 where raw.isEmpty, 117 where raw.isEmpty:
            // Keep passthrough inside a URL or long token until its separator.
            if !context.literal && !longToken { reset() }
            macroBoundary = false
            return false
        default: break
        }

        let key = event.characters.flatMap { $0.utf8.count == 1 ? $0.first : nil }
        let startsNextWord = key?.isWhitespace == true
        if context.literal {
            macroBoundary = startsNextWord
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
            // Chromium editors can still report the preceding range after a fast keystroke.
            // Check on edits, boundaries and pauses there, never on every letter.
            // A pause only triggers validation, never a timed commit.
            let editing = event.keyCode == 51 || event.keyCode == 53
            let continues = key.map { composer.layout.accepts($0, continuing: true) } ?? false
            if ((self.guarded && !deferredRanges) || editing || !continues || event.timestamp - lastKeyTime > 0.25 || raw.utf8.count == Composer.limit),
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
            macroBoundary = false
            finish(raw, in: client)
            return true
        case 49 where !raw.isEmpty && event.modifierFlags.contains(.shift) && composer.mode != .vietnamese:
            macroBoundary = true
            var force = composer
            force.mode = .vietnamese
            force.restore = false
            let value = force.render(prefix, raw: raw, final: true)
            context.end(raw, rendered: value, before: " ", mode: composer.mode)
            if quickRecovery { rememberSpace(value, at: event.timestamp) }
            finish(value, in: client)
            return false
        default:
            if raw.isEmpty {
                composer = settings()
                self.guarded = guarded
                self.checkSelection = checkSelection
                self.mixedNormalization = mixedNormalization
            }
            guard let key, composer.layout.accepts(key, continuing: !raw.isEmpty) else {
                // Match only typed, standalone shortcuts, never a commit from
                // focus changes, navigation or the host ending composition.
                let canExpand = macroBoundary
                macroBoundary = startsNextWord
                if canExpand, !macros.isEmpty, event.keyCode == 49, key == " ",
                   !event.modifierFlags.contains(.shift), !raw.isEmpty,
                   let macro = macros[raw.lowercased()] {
                    context = .init()
                    finish(macro.expanded(), in: client)
                    return true
                }
                let value = composer.render(prefix, raw: raw, final: true, context: context, before: key)
                context.end(raw, rendered: value, before: key, mode: composer.mode)
                if !raw.isEmpty {
                    if quickRecovery, event.keyCode == 49, key == " ", !event.isARepeat {
                        rememberSpace(value, at: event.timestamp)
                    }
                    finish(value, in: client)
                }
                return false
            }
            // Only a second physical press should escape a Telex tone.
            // Auto-repeat would otherwise add a hidden key restored at @.
            if event.isARepeat, composer.layout == .telex, prefix.tone != 0,
               raw.last == key, composer.layout.tones.contains(key.lowercased()) {
                return true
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
        if self.guarded {
            decomposedLength = marked.decomposedStringWithCanonicalMapping.utf16.count
        }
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
        // The client may call commit again after accepting punctuation.
        // Keep that boundary until a new session or a typed separator.
        let boundary = raw.isEmpty && macroBoundary
        defer {
            reset()
            macroBoundary = boundary
            updatingClient = false
        }
        guard !raw.isEmpty, let client, stillMarked(in: client) else { return }
        let value = original ? raw : composer.render(prefix, raw: raw, final: true, context: context)
        finish(value, in: client)
    }
}
