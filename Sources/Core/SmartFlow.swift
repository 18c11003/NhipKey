// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation

/// Retain categories for at most four words, never the original sentence.
struct SmartFlow {
    private enum Topic { case ride, drink, design, addition, seat }
    private static let topics: [String: Topic] = [
        "gọi": .ride, "đặt": .ride, "bắt": .ride, "đi": .ride, "đón": .ride,
        "thuê": .ride, "chờ": .ride, "xe": .ride, "book": .ride,
        "uống": .drink, "khui": .drink, "rót": .drink, "lon": .drink,
        "chọn": .design, "đổi": .design, "cài": .design, "sửa": .design,
        "dùng": .design, "chỉnh": .design, "thiết": .design, "tải": .design,
        "thêm": .addition, "ghế": .seat, "ly": .drink
    ]
    private static let modifiers = Lexicon.words("một cái chiếc chuyến ly vài hai ba ngay giúp mình cho thử lại thêm sang loại mới")
    private static let targets: [Topic: Set<String>] = [
        .ride: ["taxi", "bus"], .drink: ["beer"], .seat: ["chair"]
    ]
    private var topic: Topic?
    private var distance = 0
    private var quantified = false
    private var developerSpan = 0
    private var declaration = false
    private static let commands = Lexicon.words("""
        git npm npx pnpm yarn brew pip pipx docker kubectl cargo swiftc xcodebuild
        gradle mvn ssh curl wget grep chmod mkdir sudo python python3 node deno bun
        """)
    private static let declarations = Lexicon.words("let var const func function class struct enum interface typealias type import def export public private")

    var active: Bool { topic != nil || developerSpan > 0 || declaration }
    var expectsTheme: Bool { topic == .design || (topic == .addition && quantified) }

    mutating func advance(_ word: String, before separator: Character, mode: TypingMode, startsClause: Bool) {
        if mode == .developer {
            if ",;|&(){}=\"`'".contains(separator) { developerSpan = 0 }
            if !word.isEmpty {
                declaration = separator == " " && Self.declarations.contains(word)
                if separator == " " && startsClause && Self.commands.contains(word) { developerSpan = 12 }
                else if developerSpan > 0 { developerSpan -= 1 }
            }
        }
        guard separator == " ", !word.isEmpty, developerSpan == 0 else {
            topic = nil
            return
        }
        if let cue = Self.topics[word] {
            topic = cue
            distance = 0
            quantified = false
        } else if topic != nil, distance < 3, Self.modifiers.contains(word) {
            distance += 1
            if word == "một" { quantified = true }
        } else {
            topic = nil
        }
    }

    func protects(_ lower: String, final: Bool, developer: Bool) -> Bool {
        if developer && (developerSpan > 0 || declaration) { return true }
        guard let topic, let targets = Self.targets[topic] else { return false }
        // A longer gap needs stronger evidence than an adjacent verb.
        let score = (quantified ? 5 : 4) - distance
        guard score >= 2 else { return false }
        return targets.contains(lower) || (!final && targets.contains(where: { $0.hasPrefix(lower) }))
    }
}
