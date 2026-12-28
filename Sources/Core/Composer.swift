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
    var toneSpelling = false
    var balancedSpelling = false
    var standaloneEnglish = false
    var englishPhrases = true
    var readsEnglishPhrases: Bool { englishPhrases && layout == .telex && mode == .smart }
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
        if !state.modified {
            guard toneSpelling, final, mode != .developer, !context.spellingHints.isEmpty,
                  let boundary, " .,!?;:".contains(boundary),
                  !exceptions.contains(raw.lowercased()), !preferred.contains(raw.lowercased()) else { return raw }
            return ToneSpelling.corrected(raw, hints: context.spellingHints)
        }
        let lower = mode == .vietnamese ? raw : raw.lowercased()
        if context.preserve(raw, lower: lower, composer: self, final: final, before: boundary) { return raw }
        let forced = mode != .vietnamese && !preferred.isEmpty && preferred.contains(lower)
        var letters = state.letters
        let tone = state.tone
        // A stray Telex w in "giúp" produces the invalid rhyme "ứp".
        // Limit this repair to the closed gi- syllable in bilingual modes.
        if layout == .telex, mode != .vietnamese, tone == 1,
           letters == ["g", "i", "ư", "p"], !forced {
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
        if restore && !forced {
            // Apply this stricter check only to known English spellings. The
            // permissive parser must still accept unfinished Vietnamese and
            // late Telex keys. A valid syllable (car → cả) wins in VI.
            if mode != .vietnamese, layout == .telex,
               incompatibleRhyme(letters, indices, literal: state.literal),
               EnglishWords.contains(lower) { return raw }
            if state.literal && layout == .telex && (final || mode != .vietnamese) {
                // Validate the stem before accepting a repeated key ("ass", "baaa").
                // A late shape key in "banana" must not silently swallow a vowel.
                let escapedTone = letters.last.flatMap { Self.telexTones[$0] }
                if escapedTone != nil || (mode != .vietnamese && lower != "ddd") {
                    let stem = Array(letters.dropLast())
                    let vowels = state.vowels.filter { $0 < stem.count }
                    if !plausible(stem, nucleus(stem, vowels), escapedTone ?? tone) { return raw }
                }
            } else if final {
                if !state.literal && !plausible(letters, indices, tone) { return raw }
                if mode == .vietnamese, layout == .telex, ["test", "user", "use"].contains(raw.lowercased()) { return raw }
            } else if layout == .telex, let first = indices.first, let last = indices.last {
                // Separate vowel groups or impossible consonants cannot be fixed
                // by a late tone. Allow unfinished nuclei and stops (e.g. tiep + es).
                if last - first + 1 != indices.count { return raw }
                if mode != .vietnamese &&
                    (!validOnset(letters, first) || !validEnding(letters, last, tone: nil)) { return raw }
            }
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
        let value = String(letters)
        // A new letter can still change the syllable. Correct only at a word
        // boundary, never on a focus change or inside a code identifier.
        guard toneSpelling, final, mode != .developer, tone == 3 || tone == 4 || !context.spellingHints.isEmpty,
              let boundary, " .,!?;:".contains(boundary), !state.literal,
              !preferred.contains(raw.lowercased()), !exceptions.contains(raw.lowercased()) else { return value }
        return ToneSpelling.corrected(value, hints: context.spellingHints)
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

    // Check consonants without constructing strings for each key.
    private func validOnset(_ letters: [Character], _ length: Int) -> Bool {
        switch length {
        case 0: return true
        case 1:
            switch letters[0] {
            case "b", "c", "d", "đ", "g", "h", "k", "l", "m", "n", "p", "q", "r", "s", "t", "v", "x": return true
            default: return false
            }
        case 2:
            switch (letters[0], letters[1]) {
            case ("c","h"), ("g","h"), ("g","i"), ("k","h"), ("n","g"),
                 ("n","h"), ("p","h"), ("q","u"), ("t","h"), ("t","r"): return true
            default: return false
            }
        case 3: return letters[0] == "n" && letters[1] == "g" && letters[2] == "h"
        default: return false
        }
    }

    private func validEnding(_ letters: [Character], _ lastVowel: Int, tone: Int?) -> Bool {
        let start = lastVowel + 1
        switch letters.count - start {
        case 0: return true
        case 1:
            switch letters[start] {
            case "m", "n": return true
            case "c", "p", "t": return tone == nil || tone == 1 || tone == 5
            default: return false
            }
        case 2:
            if letters[start] == "n" { return letters[start+1] == "g" || letters[start+1] == "h" }
            return letters[start] == "c" && letters[start+1] == "h" && (tone == nil || tone == 1 || tone == 5)
        default: return false
        }
    }

    private static let clusters: Set<String> = [
        "ai","ao","au","ay","âu","ây","eo","êu","ia","iê","iu","iêu","oa","oă","oe","oi","oo",
        "ôi","ơi","oai","oao","oay","oeo","ua","uâ","uê","ui","uô","uơ","uy","ưa","ưi","ưu",
        "ươ","uai","uây","uôi","uya","uyê","uyu","ươi","ươu","yê","yêu","uêu","uay"
    ]

    // Some vowel groups are complete rhymes: adding a second ending
    // produces forms like "aón" (arson) or "baín" (basin).
    private func incompatibleRhyme(_ letters: [Character], _ positions: ArraySlice<Int>, literal: Bool) -> Bool {
        guard let first = positions.first, let last = positions.last else { return false }
        if literal {
            // Keep doubled final keys in English words (buff, truss).
            // Retain the usual short Telex escapes, including ass and uss.
            return letters.count >= 3 && !validEnding(letters, last, tone: nil)
        }
        if last == letters.count - 1 {
            return letters[last] == "ă" || letters[last] == "â"
        }
        guard last > first else { return false }
        switch letters[last] {
        case "i", "y": return letters[last - 1] != "u" || letters[last] != "y"
        case "o": return letters[last - 1] != "o"
        case "u": return true
        case "a": return letters[last - 1] != "o"
        default: return false
        }
    }

    // This is a conservative syllable filter, not a dictionary.
    private func plausible(_ letters: [Character], _ positions: ArraySlice<Int>, _ tone: Int) -> Bool {
        guard let first = positions.first, let last = positions.last else { return letters == ["đ"] }
        return last - first + 1 == positions.count && validOnset(letters, first) &&
            validEnding(letters, last, tone: tone) &&
            (positions.count == 1 || Self.clusters.contains(String(letters[first...last])))
    }

    func text(_ input: String) -> String {
        var result = ""
        var pending = ""
        var context = WritingContext()
        var previous: String?
        var opening: EnglishOpening?
        func flush(before boundary: Character?) {
            if let candidate = opening, let next = candidate.confirmation(pending, before: boundary, composer: self) {
                result.removeLast(candidate.rendered.count + 1)
                result += candidate.raw + " " + next
                context.acceptEnglish(next, before: boundary, embedded: candidate.embedded)
                opening = nil
                previous = nil
                pending = ""
                return
            }
            let value = pending.isEmpty || pending.utf8.count > Self.limit ? pending :
                render(parse(pending), raw: pending, final: true, context: context, before: boundary ?? " ")
            let eligible = toneSpelling && mode != .developer && !pending.isEmpty &&
                !preferred.contains(pending.lowercased()) && !exceptions.contains(pending.lowercased())
            if eligible, let previous, " .,!?;:".contains(boundary ?? " "),
               let first = ToneSpelling.first(previous, before: value, balanced: balancedSpelling) {
                result.removeLast(previous.count + 1)
                result += first + " "
            }
            previous = eligible && boundary == " " && ToneSpelling.canStartPair(value, balanced: balancedSpelling) ? value : nil
            opening = boundary == " " ? EnglishOpening(pending, rendered: value, in: context, composer: self) : nil
            result += value
            context.end(pending, rendered: value, before: boundary, mode: mode, spelling: toneSpelling,
                        englishPhrases: readsEnglishPhrases)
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
