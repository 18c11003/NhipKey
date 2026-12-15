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
    var toneOverrides = [String: Bool]()
    var restore = true
    var mode: TypingMode = .vietnamese
    var exceptions = Set<String>()
    var preferred = Set<String>()
    static let limit = 32

    private func isShapeKey(_ key: Character) -> Bool {
        if layout == .vni { return key >= "6" && key <= "9" }
        return key == "a" || key == "e" || key == "o" || key == "w" || key == "d"
    }

    // Each row is indexed by tone: level, acute, grave, hook, tilde, dot.
    private static let vowels = Dictionary(uniqueKeysWithValues: [
        "aáàảãạ", "ăắằẳẵặ", "âấầẩẫậ", "eéèẻẽẹ", "êếềểễệ", "iíìỉĩị",
        "oóòỏõọ", "ôốồổỗộ", "ơớờởỡợ", "uúùủũụ", "ưứừửữự", "yýỳỷỹỵ"
    ].map { ($0.first!, Array($0)) })

    private static let hats: [Character: Character] = ["a": "â", "o": "ô", "e": "ê"]
    private static let shapes: [Character: Character] = ["a": "ă", "o": "ơ", "u": "ư"]
    private static let telexTones: [Character: Int] = ["s":1, "f":2, "r":3, "x":4, "j":5]
    private static let vniTones: [Character: Int] = ["1":1, "2":2, "3":3, "4":4, "5":5]

    // Keep the parsed prefix between events. Delete replays the remaining keys.
    struct Prefix {
        var letters = [Character]()
        var capitals: UInt32 = 0
        var vowels = [Int]()
        var hasHorn = false
        var tone = 0
        var modified = false
        var literal = false

        // Shape keys only swap one vowel for another. Record its index once
        // when a letter is appended, including a stand-alone Telex w.
        mutating func add(_ letter: Character, uppercase: Bool) {
            let i = letters.count
            if uppercase { capitals |= 1 << i }
            if Composer.isVowel(letter) { vowels.append(i) }
            if letter == "ư" { hasHorn = true }
            letters.append(letter)
        }
    }

    func append(_ original: Character, to state: inout Prefix) {
        state.literal = false
        let upper = original.isUppercase
        let key = upper ? Character(original.lowercased()) : original
        let tones = layout == .telex ? Self.telexTones : Self.vniTones
        if let newTone = tones[key], !state.vowels.isEmpty {
            state.modified = true
            if state.tone != newTone {
                state.tone = newTone
                return
            }
            state.tone = 0
            state.literal = true
        } else if key == layout.clear && state.tone != 0 {
            state.tone = 0
            return
        } else if isShapeKey(key),
                  shape(key, &state.letters, &state.literal) {
            if key == "w" || key == "7" { state.hasHorn = true }
            state.modified = true
            return
        } else if layout == .telex && key == "w" && state.vowels.isEmpty {
            state.modified = true
            state.add("ư", uppercase: upper)
            return
        }
        state.add(key, uppercase: upper)
    }

    func parse(_ raw: String) -> Prefix {
        raw.reduce(into: Prefix()) { append($1, to: &$0) }
    }

    func word(_ raw: String, final: Bool = true) -> String {
        guard !raw.isEmpty, raw.utf8.count <= Self.limit, raw.utf8.allSatisfy({ $0 < 128 }) else { return raw }
        return render(parse(raw), raw: raw, final: final)
    }

    func render(_ state: Prefix, raw: String, final: Bool, context: WritingContext = .init(),
                before boundary: Character? = nil) -> String {
        guard state.modified else { return raw }
        if context.preserve(raw, composer: self, before: boundary) { return raw }
        var letters = state.letters
        let tone = state.tone
        // A stray Telex w in "giúp" produces the invalid rhyme "ứp".
        // Limit this repair to the closed gi- syllable in bilingual modes.
        if final, layout == .telex, mode != .vietnamese, tone == 1,
           letters == ["g", "i", "ư", "p"], !preferred.contains(raw.lowercased()) {
            letters[2] = "u"
        }
        // Both "uow" and "uwo" occur in everyday Telex.
        if state.hasHorn, let i = letters.indices.first(where: { $0 > 0 && letters[$0-1] == "ư" && letters[$0] == "o" }) {
            letters[i] = "ơ"
        }
        if state.hasHorn && (letters == Self.thuo || letters == Self.huo) {
            letters[letters.count - 2] = "u"
        }
        let indices = nucleus(letters, state.vowels)
        if final && restore && (mode == .vietnamese || preferred.isEmpty || !preferred.contains(raw.lowercased())) {
            // Repeated tone keys escape the modifier in "ass". Preserve words
            // such as "class" or "access" when the prefix is not a syllable.
            if state.literal, let last = letters.last, let escapedTone = Self.telexTones[last], layout == .telex {
                let stem = Array(letters.dropLast())
                if !plausible(stem, nucleus(stem, state.vowels), escapedTone) { return raw }
            } else if !state.literal && !plausible(letters, indices, tone) { return raw }
            if layout == .telex && ["test", "user", "use"].contains(raw.lowercased()) { return raw }
        }
        if tone > 0, let target = toneIndex(letters, indices) {
            letters[target] = Self.vowels[letters[target]]![tone]
        }
        var capitals = state.capitals
        while capitals != 0 {
            let i = capitals.trailingZeroBitCount
            capitals &= capitals - 1
            letters[i] = Character(letters[i].uppercased())
        }
        return String(letters)
    }

    private static let thuo = Array("thươ")
    private static let huo = Array("hươ")

    private static func isVowel(_ c: Character) -> Bool { vowels[c] != nil }

    private func nucleus(_ letters: [Character], _ vowels: [Int]) -> ArraySlice<Int> {
        var positions = vowels[...]
        if positions.count > 1, positions[0] == 1,
           (letters[0] == "q" && letters[1] == "u") || (letters[0] == "g" && letters[1] == "i") {
            positions.removeFirst()
        }
        return positions
    }

    private func toneIndex(_ letters: [Character], _ positions: ArraySlice<Int>) -> Int? {
        guard let first = positions.first, let last = positions.last else { return nil }
        if let strong = positions.last(where: { "êơ".contains(letters[$0]) }) { return strong }
        if positions.count >= 3 { return positions[positions.startIndex + 1] }
        if last < letters.count - 1 { return last }
        if positions.count == 2 &&
           ((letters[first] == "o" && (letters[last] == "a" || letters[last] == "e")) ||
            (letters[first] == "u" && letters[last] == "y")) {
            if toneOverrides.isEmpty { return modern ? last : first }
            let pair = String([letters[first], letters[last]])
            return (toneOverrides[pair] ?? modern) ? last : first
        }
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
        let hats = Self.hats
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
        // A trailing u is a glide in ưu and ươu, even when the horn
        // key arrives after the entire vowel group.
        if letters[i] == "u", i >= 1, letters[i-1] == "u" {
            letters[i-1] = "ư"
            return true
        }
        if letters[i] == "u", i >= 2, letters[i-1] == "o", "uư".contains(letters[i-2]) {
            letters[i-2] = "ư"
            letters[i-1] = "ơ"
            return true
        }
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
        let shapes = Self.shapes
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
        "ai","ao","au","ay","âu","ây","eo","êu","ia","iê","iu","iêu","oa","oă","oe","oi","oo",
        "ôi","ơi","oai","oao","oay","oeo","ua","uâ","uê","ui","uô","uơ","uy","ưa","ưi","ưu",
        "ươ","uai","uây","uôi","uya","uyê","uyu","ươi","ươu","yê","yêu","uêu","uay"
    ]

    // This is a conservative syllable filter, not a dictionary.
    private func plausible(_ letters: [Character], _ positions: ArraySlice<Int>, _ tone: Int) -> Bool {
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
        var context = WritingContext()
        func flush(before boundary: Character?) {
            let value = pending.isEmpty || pending.utf8.count > Self.limit ? pending :
                render(parse(pending), raw: pending, final: true, context: context, before: boundary)
            result += value
            context.end(pending, rendered: value, before: boundary, mode: mode)
            pending = ""
        }
        for c in input {
            if !context.literal && layout.accepts(c, continuing: !pending.isEmpty) {
                pending.append(c)
            } else {
                flush(before: c)
                result.append(c)
            }
        }
        flush(before: nil)
        return result
    }
}
