// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation

/// A reversible preview. Ranges refer to the immutable original, so duplicate
/// words can be accepted separately and unchanged text stays byte-for-byte intact.
struct TextRescue {
    enum Tool: String, CaseIterable {
        case telex = "Telex", vni = "VNI", spelling = "Chính tả", plain = "Bỏ dấu", slug = "Tạo slug"

        var example: String {
            switch self {
            case .telex: return "Minhf ddax fix bug, banj review giups nhes!\nXem `user_id` trong https://example.org/chaof"
            case .vni: return "Mi2nh d9a4 fix bug, ba5n review giu1p nhe1!\nXem `user_id` trong https://example.org/cha2o"
            case .spelling: return "Sữa lỗi chính tã, chia sẽ trãi nghiệm. Nghỉ ngơi và uống sữa."
            case .plain, .slug: return "Đà Nẵng • Cẩm nang du lịch 2026"
            }
        }
    }

    struct Change: Identifiable {
        let id: Int
        let range: Range<String.Index>
        let replacement: String
    }

    static let maxBytes = 16 * 1024
    let source: String
    private(set) var changes: [Change] = []
    private let converted: String?

    init(_ source: String, tool: Tool, composer: Composer = Composer()) {
        self.source = source
        switch tool {
        case .plain, .slug:
            let plain = String(source.map { Self.unmarked[$0] ?? $0 })
            if tool == .slug {
                converted = plain.lowercased().split { !$0.isASCII || !($0.isLetter || $0.isNumber) }
                    .joined(separator: "-")
            } else {
                converted = plain
            }
        case .spelling:
            converted = nil
            scan(composer, spelling: true)
        case .telex, .vni:
            converted = nil
            var engine = composer
            engine.layout = tool == .telex ? .telex : .vni
            engine.mode = .smart
            engine.restore = true
            scan(engine)
        }
    }

    func output(keeping original: Set<Int> = []) -> String {
        if let converted { return converted }
        var result = ""
        var cursor = source.startIndex
        for change in changes where !original.contains(change.id) {
            result += source[cursor..<change.range.lowerBound]
            result += change.replacement
            cursor = change.range.upperBound
        }
        result += source[cursor...]
        return result
    }

    // Fold only Vietnamese letters. Keep other languages, emoji and punctuation.
    private static let unmarked: [Character: Character] = {
        let groups = ["aáàảãạăắằẳẵặâấầẩẫậ", "dđ", "eéèẻẽẹêếềểễệ", "iíìỉĩị",
                      "oóòỏõọôốồổỗộơớờởỡợ", "uúùủũụưứừửữự", "yýỳỷỹỵ"]
        var result: [Character: Character] = [:]
        for group in groups {
            for letter in group.dropFirst() {
                result[letter] = group.first
                result[Character(letter.uppercased())] = group.uppercased().first
            }
        }
        return result
    }()

    private mutating func scan(_ engine: Composer, spelling: Bool = false) {
        // Defer one word in review mode so a following word can disambiguate
        // it. Ranges always point into the unmodified source.
        var pending: Range<String.Index>?
        var hints = [String: String]()
        func review(_ range: Range<String.Index>, next: String?, hints: [String: String]) -> Change? {
            let raw = String(source[range])
            let value = ToneSpelling.corrected(raw, hints: hints, next: next)
            guard value != raw else { return nil }
            return Change(id: changes.count, range: range, replacement: value)
        }
        var context = WritingContext()
        var opening: (candidate: EnglishOpening, range: Range<String.Index>)?
        var code = false
        var index = source.startIndex
        while index < source.endIndex {
            let char = source[index]
            if char == "`" { code.toggle() }
            if code || char == "`" || char.isWhitespace {
                if char != " " { context = WritingContext() }
                index = source.index(after: index)
                continue
            }
            let start = index
            while index < source.endIndex, !source[index].isWhitespace, source[index] != "`" {
                source.formIndex(after: &index)
            }
            let token = source[start..<index]
            // Protect a whole address including the local part, query and path.
            if token.contains(where: { "@_/\\#=".contains($0) }) || Self.address.firstMatch(
                in: String(token), range: NSRange(location: 0, length: token.utf16.count)) != nil {
                context = WritingContext()
                continue
            }
            var i = start
            while i < index {
                guard source[i].isLetter || source[i].isNumber else {
                    context = WritingContext()
                    source.formIndex(after: &i)
                    continue
                }
                let first = i
                repeat { source.formIndex(after: &i) }
                while i < index && (source[i].isLetter || source[i].isNumber)
                let raw = String(source[first..<i])
                if spelling {
                    if let previous = pending {
                        let adjacent = source[previous.upperBound..<first].allSatisfy { $0 == " " }
                        let edit = review(previous, next: adjacent ? raw : nil, hints: hints)
                        if let edit { changes.append(edit) }
                        hints = adjacent ? ToneSpelling.following(edit?.replacement ?? String(source[previous])) : [:]
                    }
                    pending = first..<i
                    continue
                }
                guard raw.utf8.count <= Composer.limit, raw.first?.isLetter == true,
                      raw.allSatisfy({ engine.layout.accepts($0, continuing: true) }) else {
                    context = WritingContext()
                    continue
                }
                let boundary: Character? = i == index ? " " : source[i]
                if let saved = opening, changes.last?.range == saved.range,
                   source[saved.range.upperBound..<first] == " ",
                   let next = saved.candidate.confirmation(raw, before: boundary, composer: engine) {
                    changes.removeLast()
                    if next != raw {
                        changes.append(Change(id: changes.count, range: first..<i, replacement: next))
                    }
                    context.acceptEnglish(next, before: boundary, embedded: saved.candidate.embedded)
                    opening = nil
                    continue
                }
                opening = nil
                let value = engine.render(engine.parse(raw), raw: raw, final: true, context: context, before: boundary)
                if value != raw && value.contains(where: { !$0.isASCII }) {
                    changes.append(Change(id: changes.count, range: first..<i, replacement: value))
                }
                if boundary == " ", let start = EnglishOpening(raw, rendered: value, in: context, composer: engine) {
                    opening = (start, first..<i)
                }
                context.end(raw, rendered: value, before: boundary, mode: engine.mode,
                            englishPhrases: engine.readsEnglishPhrases)
            }
        }
        if let pending, let last = review(pending, next: nil, hints: hints) {
            changes.append(last)
        }
    }

    private static let address = try! NSRegularExpression(pattern: #"[A-Za-z0-9-]\.[A-Za-z]{2,}"#)
}
