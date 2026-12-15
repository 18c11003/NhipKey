// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation

enum Layout: String, CaseIterable {
    case telex = "Telex"
    case vni = "VNI"

    var tones: String { self == .telex ? "sfrxj" : "12345" }
    var clear: Character { self == .telex ? "z" : "0" }
    var sample: String {
        self == .telex ? "Chaof buooir sangs, Vieetj Nam!" : "Cha2o buo63i sa1ng, Vie65t Nam!"
    }

    func accepts(_ key: Character, continuing: Bool) -> Bool {
        key.isASCII && (key.isLetter || (self == .vni && continuing && key.isNumber))
    }
}

struct Composer {
    var layout: Layout = .telex
    var modern = false
    var restore = true
    static let limit = 32

    // Each row is indexed by tone: level, acute, grave, hook, tilde, dot.
    private static let vowels = Dictionary(uniqueKeysWithValues: [
        "aáàảãạ", "ăắằẳẵặ", "âấầẩẫậ", "eéèẻẽẹ", "êếềểễệ", "iíìỉĩị",
        "oóòỏõọ", "ôốồổỗộ", "ơớờởỡợ", "uúùủũụ", "ưứừửữự", "yýỳỷỹỵ"
    ].map { ($0.first!, Array($0)) })

    // Replay physical keys so deleting a modifier also undoes tone relocation.
    func word(_ raw: String, final: Bool = true) -> String {
        guard !raw.isEmpty, raw.utf8.count <= Self.limit, raw.utf8.allSatisfy({ $0 < 128 }) else { return raw }
        var letters = [Character]()
        var capitals = [Bool]()
        var tone = 0
        var modified = false
        var literal = false
        let tones = Array(layout.tones)

        for original in raw {
            literal = false
            let key = Character(original.lowercased())
            if let i = tones.firstIndex(of: key), letters.contains(where: Self.isVowel) {
                modified = true
                if tone != i + 1 {
                    tone = i + 1
                    continue
                }
                tone = 0
                literal = true
            } else if key == layout.clear && tone != 0 {
                tone = 0
                continue
            } else if shape(key, &letters, &literal) {
                modified = true
                continue
            } else if layout == .telex && key == "w" && !letters.contains(where: Self.isVowel) {
                modified = true
                letters.append("ư")
                capitals.append(original.isUppercase)
                continue
            }
            letters.append(key)
            capitals.append(original.isUppercase)
        }

        guard modified else { return raw }
        // Both "uow" and "uwo" occur in everyday Telex.
        if let i = letters.indices.first(where: { $0 > 0 && letters[$0-1] == "ư" && letters[$0] == "o" }) {
            letters[i] = "ơ"
        }
        if letters == Array("thươ") || letters == Array("hươ") {
            letters[letters.count - 2] = "u"
        }
        let indices = nucleus(letters)
        if final && restore && !literal {
            if layout == .telex && ["test", "user", "use"].contains(raw.lowercased()) { return raw }
            if !plausible(letters, indices, tone) { return raw }
        }
        if tone > 0, let target = toneIndex(letters, indices) {
            letters[target] = Self.vowels[letters[target]]![tone]
        }
        return zip(letters, capitals).map { $1 ? $0.uppercased() : String($0) }.joined()
    }

    private static func isVowel(_ c: Character) -> Bool { vowels[c] != nil }

    private func nucleus(_ letters: [Character]) -> [Int] {
        var positions = letters.indices.filter { Self.isVowel(letters[$0]) }
        if positions.count > 1, positions[0] == 1,
           letters.starts(with: "qu") || letters.starts(with: "gi") {
            positions.removeFirst()
        }
        return positions
    }

    private func toneIndex(_ letters: [Character], _ positions: [Int]) -> Int? {
        guard let first = positions.first, let last = positions.last else { return nil }
        if let strong = positions.last(where: { "êơ".contains(letters[$0]) }) { return strong }
        if positions.count >= 3 { return positions[1] }
        if last < letters.count - 1 { return last }
        let pair = String(positions.map { letters[$0] })
        if modern && ["oa", "oe", "uy"].contains(pair) { return last }
        return first
    }

    // A repeated modifier reverses the shape and leaves one literal key.
    private func shape(_ key: Character, _ letters: inout [Character], _ literal: inout Bool) -> Bool {
        let telex = layout == .telex
        if key == (telex ? "d" : "9"), let first = letters.first, first == "d" || first == "đ" {
            letters[0] = first == "d" ? "đ" : "d"
            if first == "đ" { literal = true }
            return first == "d"
        }
        let hats: [Character: Character] = ["a": "â", "o": "ô", "e": "ê"]
        if telex ? hats[key] != nil : key == "6" {
            guard let i = letters.lastIndex(where: { c in
                telex ? (c == key || c == hats[key]) : "aeoâêô".contains(c)
            }) else { return false }
            // A new vowel after a coda starts a new syllable in a foreign word.
            if telex && i + 1 < letters.count && !Self.isVowel(letters[i + 1]) &&
                letters[(i + 1)...].contains(where: Self.isVowel) { return false }
            if let hat = hats[letters[i]] {
                letters[i] = hat
                return true
            }
            literal = true
            letters[i] = hats.first { $0.value == letters[i] }!.key
            return false
        }
        guard telex ? key == "w" : key == "7" || key == "8" else { return false }
        let eligible = telex ? "aăouơư" : (key == "8" ? "aă" : "ouơư")
        guard let i = letters.lastIndex(where: { eligible.contains($0) }) else { return false }
        if i > 0, "oơ".contains(letters[i]), "uư".contains(letters[i-1]),
           !(i == 2 && letters[0] == "q") {
            let undo = letters[i] == "ơ" && letters[i-1] == "ư"
            letters[i-1] = undo ? "u" : "ư"
            letters[i] = undo ? "o" : "ơ"
            if undo { literal = true }
            return !undo
        }
        if letters[i] == "a", i > 0, letters[i-1] == "u", !(i == 2 && letters[0] == "q") {
            letters[i-1] = "ư"
            return true
        }
        let shapes: [Character: Character] = ["a": "ă", "o": "ơ", "u": "ư"]
        if let replacement = shapes[letters[i]] {
            letters[i] = replacement
            return true
        }
        literal = true
        letters[i] = shapes.first { $0.value == letters[i] }!.key
        return false
    }

    private static let onsets: Set<String> = [
        "", "b", "c", "ch", "d", "đ", "g", "gh", "gi", "h", "k", "kh", "l", "m", "n",
        "ng", "ngh", "nh", "p", "ph", "q", "qu", "r", "s", "t", "th", "tr", "v", "x"
    ]
    private static let clusters: Set<String> = [
        "ai","ao","au","ay","âu","ây","eo","êu","ia","iê","iu","iêu","oa","oă","oe","oi",
        "ôi","ơi","oai","oao","oay","oeo","ua","uâ","uê","ui","uô","uơ","uy","ưa","ưi","ưu",
        "ươ","uai","uây","uôi","uya","uyê","uyu","ươi","ươu","yê","yêu","uêu","uay"
    ]

    // This is a conservative syllable filter, not a dictionary.
    private func plausible(_ letters: [Character], _ positions: [Int], _ tone: Int) -> Bool {
        guard let first = positions.first, let last = positions.last else { return letters == ["đ"] }
        guard last - first + 1 == positions.count,
              Self.onsets.contains(String(letters[..<first])),
              positions.count == 1 || Self.clusters.contains(String(letters[first...last]))
        else { return false }
        let end = String(letters[(last+1)...])
        if ["c", "ch", "p", "t"].contains(end) { return tone == 1 || tone == 5 }
        return ["", "m", "n", "ng", "nh"].contains(end)
    }

    func text(_ input: String) -> String {
        var result = ""
        var pending = ""
        for c in input {
            if layout.accepts(c, continuing: !pending.isEmpty) {
                pending.append(c)
            } else {
                result += word(pending)
                pending = ""
                result.append(c)
            }
        }
        return result + word(pending)
    }
}
