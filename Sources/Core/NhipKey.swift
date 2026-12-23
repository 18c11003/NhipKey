// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

/// Offline composition of Vietnamese keystrokes. No system keyboard or preferences required.
public struct NhipKey {
    public enum Layout { case telex, vni }
    public enum Mode { case smart, vietnamese, developer }

    private let composer: Composer

    /// Word overrides use raw, case-insensitive keystrokes. Literal words take precedence.
    public init(layout: Layout = .telex, mode: Mode = .smart, modern: Bool = false,
                literalWords: Set<String> = [], vietnameseWords: Set<String> = []) {
        var engine = Composer(layout: layout == .telex ? .telex : .vni, modern: modern)
        switch mode {
        case .smart: engine.mode = .smart
        case .vietnamese: engine.mode = .vietnamese
        case .developer: engine.mode = .developer
        }
        // The streaming SDK cannot replace an earlier committed token.
        // Keep its results consistent with compose(_:) for the same keys.
        engine.englishPhrases = false
        engine.exceptions = Set(literalWords.map { $0.lowercased() })
        engine.preferred = Set(vietnameseWords.map { $0.lowercased() })
        composer = engine
    }

    /// Converts a complete string. Language hints do not carry over to the next call.
    public func compose(_ keys: String) -> String { composer.text(keys) }

    /// Create one session per text field. The host owns all committed text.
    public func makeSession() -> Session { Session(composer: composer) }

    public struct Session {
        private let composer: Composer
        private var context = WritingContext()
        private var raw = ""
        private var prefix = Composer.Prefix()
        private var overflow = false

        fileprivate init(composer: Composer) { self.composer = composer }

        /// Replace the current preview with this value after every edit.
        public var markedText: String {
            composer.render(prefix, raw: raw, final: false, context: context)
        }

        /// Returns only newly committed text, including any separator.
        /// After 32 ASCII keys, pass the rest of the long word through literally.
        public mutating func append(_ key: Character) -> String {
            if !context.literal && composer.layout.accepts(key, continuing: overflow || !raw.isEmpty) {
                if overflow { return String(key) }
                if raw.utf8.count == Composer.limit {
                    overflow = true
                    let literal = raw + String(key)
                    clearWord()
                    return literal
                }
                raw.append(key)
                composer.append(key, to: &prefix)
                return ""
            }
            let value = composer.render(prefix, raw: raw, final: true, context: context, before: key)
            context.end(raw, rendered: value, before: key, mode: composer.mode)
            clearWord()
            overflow = false
            return value + String(key)
        }

        /// Returns false when the host should delete from its own text and reset context.
        public mutating func deleteBackward() -> Bool {
            guard !raw.isEmpty else { return false }
            raw.removeLast()
            prefix = composer.parse(raw)
            return true
        }

        /// Commits the last word and clears all context, e.g. when focus changes.
        public mutating func finish() -> String {
            let value = composer.render(prefix, raw: raw, final: true, context: context)
            reset()
            return value
        }

        /// Discard the preview and language hints without committing anything.
        public mutating func reset() { self = Session(composer: composer) }

        private mutating func clearWord() {
            raw = ""
            prefix = Composer.Prefix()
        }
    }
}
