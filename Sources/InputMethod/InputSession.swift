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
    // One-word passthrough keeps neither the text nor any client range.
    private var literalStart: TimeInterval?
    private var literalLength = 0
    private var context = WritingContext()
    private var guarded = false
    private var checkSelection = true
    private var mixedNormalization = false
    // A committed word has no marked range. Keep its own UTF-16 span only
    // while it is being typed. Never infer an offset from the current caret.
    private var inline: InlineWord?
    private var previous: InlineWord?
    private var expectedWordStart: Int?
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
    var recoveredWord: ((String) -> Void)?
    private weak var consumed: NSEvent?

    private func forgetRecovery() {
        recovery = nil
        expiry?.cancel()
        expiry = nil
    }

    private func rememberSpace(_ value: String, at time: TimeInterval) {
        guard let start = markedStart, start >= 0, start < NSNotFound - Composer.limit - 1,
              value != raw, !value.isEmpty else { return }
        remember(value, original: raw, start: start, at: time)
    }

    private func remember(_ value: String, original: String, start: Int, at time: TimeInterval) {
        let expected = value + " "
        recovery = Recovery(range: NSRange(location: start, length: expected.utf16.count),
                            expected: expected, original: original + " ", timestamp: time)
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
        if composer.mode == .smart && composer.layout == .telex {
            recoveredWord?(String(saved.original.dropLast()).lowercased())
        }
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
        inline = nil
        raw = ""
        prefix = .init()
        markedLength = 0
        markedStart = nil
        decomposedLength = 0
        lastKeyTime = 0
    }

    func reset() {
        consumed = nil
        literalStart = nil
        literalLength = 0
        expectedWordStart = nil
        previous = nil
        forgetRecovery()
        resetWord()
        macroBoundary = true
        longToken = false
        context = .init()
    }

    func handle(_ event: NSEvent, client: IMKTextInput, settings: @autoclosure () -> Composer, direct: Bool,
                macros: [String: TextMacro] = [:], guarded: Bool = false, deferredRanges: Bool = false,
                checkSelection: Bool = true, mixedNormalization: Bool = false,
                quietComposition: Bool = false, inlineTyping: Bool = false,
                completesSearch: Bool = false, searchPanel: Bool = false, quickRecovery: Bool = false,
                allowLiteralShortcut: Bool = false) -> Bool {
        guard !updatingClient else { return false }
        // Some hosts deliver the same event twice. Only coalesce the exact
        // event we consumed. Two real presses (including aa) stay distinct.
        if event === consumed { return true }
        consumed = nil
        if allowLiteralShortcut, !direct, raw.isEmpty, !longToken, !context.literal,
           event.keyCode == 49, event.modifierFlags.intersection(SwitchShortcut.relevant) == [.option, .shift] {
            if !event.isARepeat {
                reset()
                literalStart = event.timestamp
            }
            return true
        }
        if let start = literalStart {
            if !direct, allowLiteralShortcut, (0...4).contains(event.timestamp - start),
               event.modifierFlags.isDisjoint(with: [.command, .control, .option, .function]) {
                if event.keyCode == 51, literalLength > 0 {
                    literalLength -= 1
                    literalStart = literalLength == 0 ? nil : event.timestamp
                    return false
                }
                if let chars = event.characters, chars.utf8.count == 1,
                   let letter = chars.first, letter.isLetter || letter.isNumber {
                    literalLength += 1
                    literalStart = event.timestamp
                    return false
                }
            }
            reset()
        }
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
        case 36, 76:
            // A search is often submitted with Return rather than a space.
            // Do not revise an earlier word on focus loss or navigation.
            updatingClient = true
            let accepted = resolveEnglish(previous, before: nil, event: event, in: client)
            updatingClient = false
            if !accepted { commit(client) }
            reset()
            return false
        case 48, 115, 116, 119, 121, 123...126:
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
        if inlineTyping, raw.isEmpty, context.literal || longToken, key?.isLetter == true,
           client.selectedRange().location == 0 {
            reset()
        }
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
        var suggestion: NSRange?
        if !raw.isEmpty {
            // Chromium editors can still report the preceding range after a fast keystroke.
            // Check on edits, boundaries and pauses there, never on every letter.
            // A pause only triggers validation, never a timed commit.
            let editing = event.keyCode == 51 || event.keyCode == 53
            let continues = key.map { composer.layout.accepts($0, continuing: true) } ?? false
            if let active = inline {
                let recent = deferredRanges && (0...0.08).contains(event.timestamp - active.time)
                // A space dismisses the completion but still commits the
                // typed word as a language cue (e.g. "we" before "chose").
                if continues || event.keyCode == 51 || key == " " {
                    suggestion = active.completion(in: client)
                }
                // External edits can leave the caret at the same offset.
                // Recheck after short pauses and before undoing a tone.
                let paused = event.timestamp - active.time > 0.15
                // Revalidate a deferred insert even if the host has already
                // appended a completion. A stale completion must not be adopted.
                let verify = active.awaitingHost || (paused && (continues || editing) &&
                    (suggestion != nil || active.hasCaret(in: client)))
                if verify && active.verifiedRange(in: client, suggestion: suggestion) == nil {
                    reset()
                    return false
                }
                if !inlineTyping || (suggestion == nil && !active.hasCaret(in: client, allowLag: recent)) {
                    // Chromium can expose the cursor before the last letter
                    // for an entire event. Let the host insert this key. If
                    // the user actually moved, the next full match will fail.
                    if inlineTyping, recent, !active.awaitingHost, !event.isARepeat,
                       continues, let key, key.isLetter, raw.utf8.count < Composer.limit,
                       active.isOneBehind(in: client) {
                        raw.append(key)
                        composer.append(key, to: &prefix)
                        inline = active.awaiting(key, at: event.timestamp)
                        lastKeyTime = event.timestamp
                        return false
                    }
                    reset()
                    // Safari may handle ⌘A without sending its key event to
                    // IMK. The first letter replacing that selection starts a
                    // fresh query. Do not reuse the previous word or context.
                    guard inlineTyping, (completesSearch || searchPanel), !editing, continues else { return false }
                    let selection = client.selectedRange()
                    guard selection.location == 0, selection.length > 0, selection.length < NSNotFound,
                          InlineWord.endsField(selection, in: client, chrome: completesSearch && deferredRanges) else { return false }
                }
            } else if ((self.guarded && !deferredRanges) || editing || !continues || event.timestamp - lastKeyTime > 0.25 || raw.utf8.count == Composer.limit),
               !stillMarked(in: client) {
                reset()
                if editing || !continues { return false }
            }
        }

        switch event.keyCode {
        case 51 where !raw.isEmpty:
            raw.removeLast()
            if raw.isEmpty {
                if let active = inline {
                    reset()
                    if (suggestion != nil || searchPanel),
                       let range = active.verifiedRange(in: client, suggestion: suggestion) {
                        // These fields discard empty insertions. Clear the
                        // verified final character and completion in one key
                        // event so no marked text survives this deletion.
                        client.setMarkedText(active.text, selectionRange: NSRange(location: active.range.length, length: 0),
                                             replacementRange: range)
                        client.setMarkedText("", selectionRange: NSRange(location: 0, length: 0),
                                             replacementRange: current)
                        return true
                    }
                    return false // let the host delete its last character
                }
                // Spotlight and Safari can ignore an empty insert and leave
                // the last marked letter in place. Clear only the active
                // composition, without deleting anything before its start.
                resetWord()
                client.setMarkedText("", selectionRange: NSRange(location: 0, length: 0),
                                     replacementRange: current)
                return true
            }
            prefix = composer.parse(raw)
        case 53 where !raw.isEmpty:
            context = .init()
            previous = nil
            macroBoundary = false
            finish(raw, in: client)
            return true
        case 49 where !raw.isEmpty && event.modifierFlags.contains(.shift) && composer.mode != .vietnamese:
            macroBoundary = true
            previous = nil
            var force = composer
            force.mode = .vietnamese
            force.restore = false
            force.toneSpelling = false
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
                let preceding = previous
                previous = nil
                let canExpand = macroBoundary
                macroBoundary = startsNextWord
                if canExpand, !macros.isEmpty, event.keyCode == 49, key == " ",
                   !event.modifierFlags.contains(.shift), !raw.isEmpty,
                   let macro = macros[raw.lowercased()] {
                    // A host may replace a shortcut with equally long text
                    // without moving the caret. Never expand an obsolete token.
                    if let active = inline, active.verifiedRange(in: client, suggestion: suggestion) == nil {
                        reset()
                        return false
                    }
                    context = .init()
                    finish(macro.expanded(), in: client, suggestion: suggestion)
                    return true
                }
                if let key, suggestion == nil,
                   resolveEnglish(preceding, before: key, event: event, in: client, quickRecovery: quickRecovery) {
                    return false
                }
                let value = composer.render(prefix, raw: raw, final: true, context: context, before: key)
                if let active = inline, key == " ", !event.isARepeat,
                   let start = EnglishOpening(raw, rendered: value, in: context, composer: composer) {
                    previous = InlineWord(start: active.start, text: value, time: event.timestamp, opening: start)
                }
                context.end(raw, rendered: value, before: key, mode: composer.mode, spelling: composer.toneSpelling,
                            englishPhrases: composer.readsEnglishPhrases)
                if !raw.isEmpty {
                    if let active = inline, composer.toneSpelling, composer.mode != .developer, !event.isARepeat,
                       !event.modifierFlags.contains(.shift), let key, " .,!?;:".contains(key),
                       !composer.preferred.contains(raw.lowercased()), !composer.exceptions.contains(raw.lowercased()) {
                        if let preceding, let pair = preceding.correction(with: active, next: value, at: event.timestamp, balanced: composer.balancedSpelling) {
                            guard pair.original.matches(in: client) else { reset(); return false }
                            if quickRecovery && key == " " {
                                remember(pair.replacement, original: pair.original.text, start: preceding.start, at: event.timestamp)
                            }
                            resetWord()
                            client.insertText(pair.replacement, replacementRange: pair.original.range)
                            return false
                        }
                        if previous == nil, key == " ", ToneSpelling.canStartPair(value, balanced: composer.balancedSpelling) {
                            previous = InlineWord(start: active.start, text: value, time: event.timestamp)
                        }
                    }
                    if quickRecovery, event.keyCode == 49, key == " ", !event.isARepeat {
                        rememberSpace(value, at: event.timestamp)
                    }
                    if key == " ", let active = inline {
                        expectedWordStart = active.start + value.utf16.count + 1
                    }
                    finish(value, in: client, suggestion: suggestion)
                } else {
                    expectedWordStart = nil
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
        if inlineTyping && raw.count == 1 && markedStart == nil && inline == nil && event.keyCode != 51 {
            let entry = InlineWord.begin(in: client, at: event.timestamp, completesSearch: completesSearch,
                                         chrome: deferredRanges, nextWord: expectedWordStart)
            inline = entry?.word
            // Chromium may expose a collapsed range even when it is about
            // to overwrite a selection. At a phrase boundary, check only
            // whether the next position is occupied. Never cache its content.
            let pendingPhrase = previous != nil || context.expectsEnglishWord
            let editingAhead = deferredRanges && pendingPhrase && entry?.fresh == false &&
                inline?.hasFollowingText(in: client) == true
            if entry?.fresh == true || editingAhead {
                context = .init()
                previous = nil
                macroBoundary = true
            }
            expectedWordStart = nil
            markedStart = inline?.start
        }
        let marked: String
        if prefix.modified, let first = previous, let opening = first.opening,
           let active = inline, NSMaxRange(first.range) + 1 == active.start,
           (0...4).contains(event.timestamp - first.time), opening.previews(raw, composer: composer) {
            marked = raw
        } else {
            marked = composer.render(prefix, raw: raw, final: false, context: context)
        }
        markedLength = marked.utf16.count
        var replacement = current
        if let active = inline {
            let nativeDelete = deferredRanges && event.keyCode == 51
            if !nativeDelete || active.text.dropLast() == marked {
                let recent = deferredRanges && (0...0.08).contains(event.timestamp - active.time)
                if !nativeDelete && !active.write(marked, in: client, suggestion: suggestion) {
                    // Chrome may cache the previous spelling for this entire
                    // event. Let it insert the real key. Keep parsing only if
                    // the next event confirms the complete host text and caret.
                    // No delayed writes, sleeps or replayed keystrokes.
                    if recent, let key, key.isASCII, key.isLetter, !event.isARepeat,
                       active.canDeferReplacement(in: client) {
                        inline = active.awaiting(key, at: event.timestamp)
                        lastKeyTime = event.timestamp
                    } else {
                        reset()
                    }
                    return false
                }
                // Only a same-length change (re → rê) can leave the caret
                // correct while Chromium still reports the previous spelling.
                let prior = deferredRanges && active.range.length == markedLength && active.text != marked ? active.text : nil
                inline = InlineWord(start: active.start, text: marked, time: event.timestamp,
                                    completionMode: active.completionMode, priorSpelling: prior)
                lastKeyTime = event.timestamp
                if !nativeDelete { consumed = event }
                return !nativeDelete
            }
            // Chrome also executes deleteBackward after a plain replacement.
            // For undoing a tone or shape, use a verified composition for
            // this word only. A simple delete above belongs to the host.
            guard active.matches(in: client) else { reset(); return false }
            replacement = active.range
            inline = nil
            markedStart = nil
        }
        previous = nil
        if self.guarded {
            decomposedLength = marked.decomposedStringWithCanonicalMapping.utf16.count
        }
        lastKeyTime = event.timestamp
        // Preserve the client's IME composition and zero-length caret. Only
        // request a different presentation, never simulate deletes or selection.
        let display: Any
        if quietComposition {
            display = NSAttributedString(string: marked, attributes: [
                .markedClauseSegment: Int(kTSMHiliteConvertedText),
                .underlineStyle: NSUnderlineStyle.single.rawValue, .underlineColor: NSColor.clear, .backgroundColor: NSColor.clear
            ])
        } else {
            display = marked
        }
        consumed = event
        client.setMarkedText(display, selectionRange: NSRange(location: markedLength, length: 0),
                             replacementRange: replacement)
        return true
    }

    // Resolve only the immediately preceding word, separated by one space.
    // InlineWord.write verifies the full UTF-16 span and caret before making
    // a single suffix replacement. Never replay a result after a failed read.
    private func resolveEnglish(_ first: InlineWord?, before boundary: Character?, event: NSEvent,
                                in client: IMKTextInput, quickRecovery: Bool = false) -> Bool {
        guard let first, let candidate = first.opening, let active = inline,
              !event.isARepeat, (boundary != nil || !event.modifierFlags.contains(.shift)),
              (0...4).contains(event.timestamp - first.time),
              NSMaxRange(first.range) + 1 == active.start,
              let next = candidate.confirmation(raw, before: boundary, composer: composer) else { return false }
        let original = InlineWord(start: first.start, text: first.text + " " + active.text, time: event.timestamp)
        let replacement = candidate.raw + " " + next
        guard original.write(replacement, in: client) else { return false }
        if quickRecovery && boundary == " " {
            remember(replacement, original: original.text, start: first.start, at: event.timestamp)
        }
        if boundary == " " {
            expectedWordStart = first.start + replacement.utf16.count + 1
        }
        context.acceptEnglish(next, before: boundary, embedded: candidate.embedded)
        resetWord()
        return true
    }

    private func finish(_ value: String, in client: IMKTextInput, suggestion: NSRange? = nil) {
        let active = inline
        resetWord()
        if let active {
            if !active.write(value, in: client, suggestion: suggestion) { reset() }
        } else {
            client.insertText(value, replacementRange: current)
        }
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
        guard !raw.isEmpty, let client else { return }
        if let active = inline {
            guard !original, active.awaitingHost ? active.matches(in: client) : active.hasCaret(in: client) else { return }
        } else if !stillMarked(in: client) { return }
        let value = original ? raw : composer.render(prefix, raw: raw, final: true, context: context)
        finish(value, in: client)
    }
}

/// Use ordinary text insertion for unmodified letters. Before replacing any
/// character, confirm the text and caret, including any selected completion.
/// On a mismatch leave the edit to the application, without retrying a write.
private struct InlineWord {
    let start: Int
    let text: String
    let time: TimeInterval
    enum CompletionMode { case none, standard, chrome }
    private(set) var completionMode = CompletionMode.none
    private(set) var priorSpelling: String? = nil
    private(set) var awaitingHost = false
    private(set) var opening: EnglishOpening? = nil
    var range: NSRange { NSRange(location: start, length: text.utf16.count) }

    static func begin(in client: IMKTextInput, at time: TimeInterval, completesSearch: Bool,
                      chrome: Bool, nextWord: Int?) -> (word: Self, fresh: Bool)? {
        let caret = client.selectedRange()
        guard caret.location >= 0, caret.location < NSNotFound - 2 * Composer.limit - 2,
              caret.length >= 0, caret.length < NSNotFound - caret.location,
              unmarked(client) else { return nil }
        // A new search often starts with the previous query selected (⌘L,
        // ⌘A). Let the host replace its own selection on the first insert.
        // Continue only at the expected end of a whole-field search.
        let search = completesSearch && (caret.location == 0 || caret.location == nextWord) &&
            endsField(caret, in: client, chrome: chrome)
        // Replacing a selection can start exactly where the last space
        // ended. Don't rewrite the word to its left. A search field's
        // selected completion still belongs to the current query.
        let fresh = caret.location == 0 || (nextWord != nil && nextWord != caret.location)
            || (caret.length > 0 && !search)
        let mode: CompletionMode = search ? (chrome ? .chrome : .standard) : .none
        return (InlineWord(start: caret.location, text: "", time: time, completionMode: mode), fresh)
    }

    // Chrome's omnibox can report length zero even for a selected URL or
    // suggestion. Check the last occupied position and the boundary separately.
    // Never infer the word start from the suggestion or retain its contents.
    static func endsField(_ selection: NSRange, in client: IMKTextInput, chrome: Bool) -> Bool {
        let end = NSMaxRange(selection)
        let length = client.length()
        guard chrome, length == 0 else { return end == length }
        if end > 0 {
            let last = NSRange(location: end - 1, length: 1)
            guard client.attributedSubstring(from: last)?.length == 1 else { return false }
        }
        let next = NSRange(location: end, length: 1)
        return (client.attributedSubstring(from: next)?.length ?? 0) == 0
    }

    private static func unmarked(_ client: IMKTextInput) -> Bool {
        let mark = client.markedRange()
        return mark.length == 0 || (mark.location == NSNotFound && mark.length == NSNotFound)
    }

    func hasFollowingText(in client: IMKTextInput) -> Bool {
        let next = NSRange(location: NSMaxRange(range), length: 1)
        return (client.attributedSubstring(from: next)?.length ?? 0) > 0
    }

    func hasCaret(in client: IMKTextInput, allowLag: Bool = false) -> Bool {
        let expected = NSRange(location: NSMaxRange(range), length: 0)
        let reported = client.selectedRange()
        if reported == expected { return true }
        // Chromium sometimes returns the caret before the last insert. Only
        // re-read a recent collapsed caret one position behind. Never retry
        // a write, and require a fresh match of the entire word in this case.
        guard allowLag, reported.length == 0, reported.location == expected.location - 1 else { return false }
        return matches(in: client)
    }

    func awaiting(_ key: Character, at time: TimeInterval) -> Self {
        Self(start: start, text: text + String(key), time: time, completionMode: completionMode, awaitingHost: true)
    }

    func isOneBehind(in client: IMKTextInput) -> Bool {
        range.length > 1 && client.selectedRange() == NSRange(location: NSMaxRange(range) - 1, length: 0)
            && Self.unmarked(client)
    }

    func canDeferReplacement(in client: IMKTextInput) -> Bool {
        guard hasCaret(in: client), Self.unmarked(client),
              let reported = client.attributedSubstring(from: range)?.string else { return false }
        // The text snapshot can lag the caret by one appended letter,
        // or still contain the spelling before a same-length replacement.
        let stale = priorSpelling.map { reported.utf16.elementsEqual($0.utf16) }
            ?? (!reported.isEmpty && reported.utf16.elementsEqual(text.utf16.dropLast()))
        guard stale || reported.utf16.elementsEqual(text.utf16) else { return false }
        return hasCaret(in: client)
    }

    func matches(in client: IMKTextInput) -> Bool {
        guard hasCaret(in: client), Self.unmarked(client),
              let existing = client.attributedSubstring(from: range)?.string,
              existing.utf16.elementsEqual(text.utf16) else { return false }
        return hasCaret(in: client)
    }

    // Safari and Chrome can select a suggested suffix as soon as the first letter is
    // typed. Only accept one following our entire query, never text that
    // was already present after the original selection.
    func completion(in client: IMKTextInput) -> NSRange? {
        guard completionMode != .none else { return nil }
        let selected = client.selectedRange()
        guard selected.location == NSMaxRange(range), selected.length > 0,
              selected.length < NSNotFound - selected.location,
              Self.endsField(selected, in: client, chrome: completionMode == .chrome) else { return nil }
        return selected
    }

    func verifiedRange(in client: IMKTextInput, suggestion: NSRange?) -> NSRange? {
        guard let suggestion else { return matches(in: client) ? range : nil }
        guard completion(in: client) == suggestion, Self.unmarked(client),
              let typed = client.attributedSubstring(from: range)?.string,
              typed.utf16.elementsEqual(text.utf16), client.selectedRange() == suggestion else { return nil }
        return NSRange(location: start, length: NSMaxRange(suggestion) - start)
    }

    func write(_ value: String, in client: IMKTextInput, suggestion: NSRange? = nil) -> Bool {
        if text == value { return true }
        if value.hasPrefix(text) {
            // A selected suffix may have changed during composition. Verify
            // the typed prefix before handing the suffix back to the host.
            if let suggestion, verifiedRange(in: client, suggestion: suggestion) == nil { return false }
            client.insertText(String(value.dropFirst(text.count)), replacementRange: NSRange(location: NSNotFound, length: 0))
        } else {
            guard let target = verifiedRange(in: client, suggestion: suggestion) else { return false }
            // Preserve the unchanged leading characters. Always include the
            // end of the word so the caret stays at the end. A pure deletion
            // must retain a character because some clients ignore empty inserts.
            let shared = text.commonPrefix(with: value, options: .literal)
            let kept = shared == value ? shared.dropLast() : shared[...]
            let offset = kept.utf16.count
            let changed = NSRange(location: target.location + offset, length: target.length - offset)
            client.insertText(String(value.dropFirst(kept.count)), replacementRange: changed)
        }
        return true
    }

    func correction(with current: Self, next: String, at now: TimeInterval, balanced: Bool) -> (original: Self, replacement: String)? {
        guard NSMaxRange(range) + 1 == current.start, (0...4).contains(now - time),
              let corrected = ToneSpelling.first(text, before: next, balanced: balanced) else { return nil }
        let pair = InlineWord(start: start, text: text + " " + current.text, time: now)
        return (pair, corrected + " " + next)
    }
}
