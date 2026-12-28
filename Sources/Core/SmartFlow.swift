// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation

/// Retain categories for at most five words, never the original sentence.
struct SmartFlow {
    private enum Topic { case ride, drink, design, addition, seat, music, film, brand, file, technical, medicine }
    private static let topics: [String: Topic] = [
        "gọi": .ride, "đặt": .ride, "bắt": .ride, "đi": .ride, "đón": .ride,
        "thuê": .ride, "chờ": .ride, "xe": .ride, "book": .ride,
        "uống": .drink, "khui": .drink, "rót": .drink, "lon": .drink,
        "chọn": .design, "đổi": .design, "cài": .design, "sửa": .design,
        "dùng": .design, "chỉnh": .design, "thiết": .design, "tải": .design,
        "thêm": .addition, "ghế": .seat, "ly": .drink,
        "nhạc": .music, "album": .music, "band": .music, "playlist": .music, "concert": .music,
        "phim": .film, "movie": .film, "series": .film,
        "hãng": .brand, "máy": .brand, "laptop": .brand,
        "file": .file, "tệp": .file, "filename": .file,
        "api": .technical, "framework": .technical, "package": .technical, "plugin": .technical,
        "thuốc": .medicine, "vitamin": .medicine
    ]
    private static let modifiers = Lexicon.words("một cái chiếc chuyến ly vài hai ba ngay giúp mình cho thử lại thêm sang loại mới của nhóm ban bộ hoạt hình từ nổi tiếng nhất tên là bản nhạc rock ca sĩ dòng xưa")
    private static let targets: [Topic: Set<String>] = [
        .ride: ["taxi", "bus"], .drink: ["beer"], .seat: ["chair"],
        .music: Lexicon.words("queen muse kiss rush ghost rose aerosmith coldplay genesis oasis abba wings adele sia"),
        .film: Lexicon.words("cars up frozen coco soul dune saw jaws avatar titanic rush her moon us"),
        .brand: Lexicon.words("apple asus acer dell sony canon huawei samsung lenovo razer honor bose"),
        .technical: Lexicon.words("react vue swift rust flask express rails spring core node go next tailwind cursor claude openai gemini"),
        .medicine: Lexicon.words("aspirin paracetamol insulin ibuprofen metformin")
    ]
    private var topic: Topic?
    private var distance = 0
    private var quantified = false
    private var developerSpan = 0
    private var declaration = false
    private static let fileStems = Lexicon.words("theme car queen user index main app config service test case core readme home style styles settings package server client docker compose types routes data")
    func filename(_ lower: String, at boundary: Character?, preview: Bool) -> Bool {
        guard topic == .file, distance == 0 else { return false }
        if boundary == "." { return Self.fileStems.contains(lower) || EnglishWords.contains(lower) }
        return preview && Self.fileStems.contains(where: { $0.hasPrefix(lower) })
    }
    private static let commands = Lexicon.words("""
        git npm npx pnpm yarn brew pip pipx docker kubectl cargo swiftc xcodebuild
        gradle mvn mvnw go dotnet rustc composer terraform helm gh make cmake pytest ruby rails gem code codex claude ssh curl wget grep chmod mkdir sudo python python3 node deno bun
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
        } else if topic != nil, distance < 4, Self.modifiers.contains(word) {
            distance += 1
            if word == "một" { quantified = true }
        } else {
            topic = nil
        }
    }

    func protects(_ lower: String, final: Bool, developer: Bool) -> Bool {
        if developer && (developerSpan > 0 || declaration) { return true }
        guard let topic, let targets = Self.targets[topic] else { return false }
        switch topic {
        case .film, .music, .brand, .technical, .medicine:
            // Limit multi-word gaps to the explicit modifiers above.
            return targets.contains(lower) || (!final && targets.contains(where: { $0.hasPrefix(lower) }))
        default: break
        }
        // A longer gap needs stronger evidence than an adjacent verb.
        let score = (quantified ? 5 : 4) - distance
        guard score >= 2 else { return false }
        return targets.contains(lower) || (!final && targets.contains(where: { $0.hasPrefix(lower) }))
    }
}
