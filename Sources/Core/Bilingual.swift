// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation

enum TypingMode: String, CaseIterable, Identifiable {
    case vietnamese, smart, developer
    var id: String { rawValue }
    var title: String {
        switch self {
        case .vietnamese: return "Thuần Việt"
        case .smart: return "Smart Bilingual"
        case .developer: return "Developer Mode"
        }
    }

    static let terminals: Set<String> = ["com.apple.Terminal", "com.googlecode.iterm2", "com.mitchellh.ghostty"]

    static let editors: Set<String> = [
        "com.microsoft.VSCode", "com.microsoft.VSCodeInsiders", "com.todesktop.230313mzl4w4u92",
        "com.exafunction.windsurf", "com.apple.dt.Xcode", "dev.zed.Zed", "com.sublimetext.4"
    ]

    static func suggested(for app: String?) -> Self {
        guard let app else { return .smart }
        if terminals.contains(app) || app.hasPrefix("com.jetbrains.") || editors.contains(app) { return .developer }
        if ["com.microsoft.Word", "com.apple.iWork.Pages"].contains(app) { return .vietnamese }
        return .smart
    }
}

// Sorted ASCII headwords shared by the macOS input method and Studio.
// A lower bound resolves complete words and unfinished prefixes without a
// per-prefix table or any network access. The SDK has no app resources.
enum EnglishWords {
    private static let words: [Substring] = {
        #if SWIFT_PACKAGE
        return []
        #else
        guard let url = Bundle.main.url(forResource: "NhipKeyEnglish", withExtension: "txt"),
              let source = try? String(contentsOf: url, encoding: .utf8) else { return [] }
        return source.split(separator: "\n")
        #endif
    }()

    static func contains(_ key: String, prefix: Bool = false) -> Bool {
        var left = 0, right = words.count
        let query = key[...]
        while left < right {
            let middle = (left + right) / 2
            if words[middle] < query { left = middle + 1 }
            else { right = middle }
        }
        guard left < words.count else { return false }
        return prefix ? words[left].hasPrefix(query) : words[left] == query
    }
}

// Hand-written cues and local user exceptions. No text history.
enum Lexicon {
    static let preferredKey = "vietnameseWords"
    static let personalKey = "literalWords"
    static func words(_ text: String) -> Set<String> {
        Set(text.lowercased().split { $0.isWhitespace || $0 == "," }.map(String.init))
    }

    // Build once. Each key and each word boundary needs only one lookup,
    // even where a word is both a code token and an English cue.
    struct Hints: OptionSet {
        let rawValue: UInt16
        static let english = Hints(rawValue: 1 << 0)
        static let code = Hints(rawValue: 1 << 1)
        static let ambiguous = Hints(rawValue: 1 << 2)
        static let contextual = Hints(rawValue: 1 << 3)
        static let determiner = Hints(rawValue: 1 << 4)
        static let usPrompt = Hints(rawValue: 1 << 5)
        static let vietnamese = Hints(rawValue: 1 << 6)
        static let borrowed = Hints(rawValue: 1 << 7)
        static let preview = Hints(rawValue: 1 << 8)
        static let busPrompt = Hints(rawValue: 1 << 9)
        static let opening = Hints(rawValue: 1 << 10)
        static let technicalPrefix = Hints(rawValue: 1 << 11)
        static let kinship = Hints(rawValue: 1 << 12)
        static let technical = Hints(rawValue: 1 << 13)
        static let asksAboutFile = Hints(rawValue: 1 << 14)
        static let fileFormat = Hints(rawValue: 1 << 15)
    }

    private static let entries: [String: Hints] = {
        var entries = [String: Hints]()
        func add(_ hints: Hints, _ text: String) {
            for word in words(text) {
                entries[word, default: []].formUnion(hints)
                // English prefixes are hints only during typing. On commit,
                // "ser" can still become "sẻ" even though "server" starts with it.
                if !hints.isDisjoint(with: [.english, .contextual]) {
                    var prefix = word
                    while prefix.count > 1 {
                        prefix.removeLast()
                        entries[prefix, default: []].insert(.preview)
                        if hints.contains(.opening) { entries[prefix, default: []].insert(.opening) }
                    }
                }
            }
        }
        // At the start of a search there is no language cue. Delay shape
        // changes only for these common openings, until the word is complete
        // or the next letter rules them out. Never override explicit choices.
        add([.english, .opening], """
        safari spotlight search browser swift system settings visual studio terminal vscode
        download downloads google github googlemaps gmail keyboard password passwords finder
        meeting messages coffee weather welcome website whatsapp www work working windows
        business birthday best easy english software update manager support schedule dark remember keep
        """)
        add(.english, """
        the this that these those then when where why how what which who was were will would could
        should can have had do does did but and with without from your you our their his her its
        they there here about after before between all any been some more most much only very
        good great first last next now new just still down over out into back right left up
        on off yes no not please thanks thank sorry help need want know time day week year today
        tomorrow ask answer questions question email mail message review reply send meet
        team teams task tasks done draft edit read write share link click open close save copy
        paste pass fail start stop run build release version docs document page box file files
        rows keys logs tags notes name text case source reset restart list host post raw rust aws ux
        mac linux chrome apple word chatgpt slack zoom docker java
        localhost server client group home site screen desktop view url info news login
        sign public private free pro plus admin account access success process
        online order issue report status error debug fix bug test user use get set push pull merge
        commit branch main config data check code app if else var let for try class return
        food book room soon see too look cool green need feel hello hey greetings morning night
        sorry miss less press across full sleep school call small show low flow slow fast high
        save remove install go end cost lost buy sell payment price total sound soundbox
        os ios queue queues wow boss busy goes two tip tips route routes token tokens
        boots books loop loops cook cookies screens news tests class classes access process processes
        issues office offers jobs posts tools groups apps bytes size scroll errors
        choices steps follow choose cross gross meets weeks users requests
        browsers workflow workflows markdown options dashboard console cursor script
        commands parameters payload object fields values customer fixes crashes
        hardware networks services address content comments analytics
        depends dependencies types proxy replace inspect resolve conflict conflicts
        examples cache clear shortcuts mouse clocks layouts
        deploy deployment changes patch rollback upstream downstream develop remote checkout squash
        profile preview previewer sync feedback sprint pipeline feature features
        format image images photo video audio animation attachment screenshot upload
        assigned pending approve approved discuss discussion comment
        notifications channel thread inbox editor workspace command
        latest stable crash freezes troubleshooting soft hard branches
        offline monday friday invite invoice template example performance
        readme export import request response service project development database
        i me my mine he she we it am are be being to in by at a an must using
        won win wing world web wrong warm warn worst writing
        basic during person music ghost freeze delete express degree sentence
        chess mess kiss past term turn trust resume cheese perform swim twist
        """)
        add(.code, """
        bar foo baz git npm npx pnpm yarn brew pip swiftc xcodebuild cd ls cat echo bash zsh sudo make curl
        ssh node python kubectl gradle mvn grep tail less diff stash fetch rebase log origin
        switch checkout add tag show rm mv cp zip tar mkdir chmod ps touch kill head pwd env
        json xml yaml sql html css js ts jsx jpg png pdf zip csv dmg txt md README png svg
        api http https ftp www dns tcp ip vpn ssh gui ui cli ide cpu gpu ram ios os osx sdk
        const func let def bool int char void self true false null nil none enum struct interface
        assert async await throw catch finally do while break continue default super static
        package init select insert join where order by inner outer desc asc put patch delete
        find max min sum avg sin tan exp pow abs map reduce filter key value id path port
        db dao row src dist bin dev tmp users root lib opt etc usr prod staging ref hash token
        header body params proxy cache auth session count size width height index offset limit
        """)
        // Common search and productivity terms. Short keys that can be
        // Vietnamese syllables belong in the contextual lists below.
        add(.english, """
        calculator calendar contacts facetime reminders photos maps
        documents applications preferences utilities monitor activity wifi bluetooth
        network display privacy information wallpapers folders favorites history bookmarks
        extensions dictionary translate translation pronunciation practice exercise listening
        learning speaking typing lessons training beginner language grammar vocabulary
        vietnamese spanish french accounts security verify verification permissions sort shortcut
        queries results invoices payments customers emails notification assignment attachments
        progress planning summary respond confirmation complete completed purchase shopping
        tickets flights travel hotel location afternoon evening breakfast lunch dinner
        tonight weekend january february march april june july august september october november
        december airport station orders delivery designer designs profiles documentation
        repository repositories developer resources responsive framework packages editors virtual
        environment authentication sessions objects sources destination preference secure connect
        disconnect gitlab stack overflow mysql postgres redis javascript typescript
        react nextjs nodejs projects table tables releases versions drivers axis bias boxer
        burst chasing chosen defense disarm donor dwarf excess genre horizon nursing parsing
        perfume poison reform therefore toxin trauma trojan virus visa
        brown quick jumps lazy near favorite restaurants happy name another attached correct
        way cost soon checkin everyone instant around
        york friend later think anything cup tea invitation
        """)
        // Prefer Vietnamese for these keys in Vietnamese prose, including "cảm ơn".
        add(.ambiguous, "as is of or has own")
        // Standalone English words ending in -aw would otherwise end in
        // an open ă. A following letter still reparses the full Telex stem.
        add(.english, "saw law")
        add(.contextual, """
        gas tax bar car bus far caps hours ours his pass boss loss air sir dear ass
        arm barn beer bee boom boost born burn cast chair chef chest core cow dawn deer door
        dust hair moon nose pair queen rose tree mix rest six town seen theme seem roof poor sense refer lose
        """)
        // Interpret these collisions as English only after an English cue.
        add(.contextual, """
        afar afro ana arson aura awn baron basin boar boast boo boon bore bow buff bury bust
        carcass casa char charm cheer choir chose chow coast coax coo corn cuff darn deem
        defend defer dense disc doom dose dow err ex gasp gee geese gene germ gist gore gown
        hangar harass harm hex hoax honor horn horse hose karma keen lair lawn lax lee lest
        liar loaf loom lore loser lust mama mason mast mere mist moist mono moor mosaic mow
        nest noon nor norm oasis ore orion pasta paw pawn peer per perm pest pose pow puff
        quest recess reef refuse repress reuse roar roast row sauna seer serene sofa sore surf
        swan swarm swiss sworn swung tar tariff taxi tee tense terse thee thirst toast torn
        torso tow truss turf twin urn vary verse vest vex vow wax worm worn
        """)
        add(.determiner, "a an the my your our this save open export import")
        add(.usPrompt, """
        about among ask between by call contact email find follow for from give help join let like
        meet message of on pay save see send show support tell to visit watch with reach welcome
        remind teach allow told gave showed sent asked called helped joined invited found paid
        """)
        add(.vietnamese, "anh em ta nay mai cho khi xem xin nam hay vui sao ai trong ra mong tin toi ban dang lam hom hai")
        add([.vietnamese, .busPrompt], "xe đi")
        add(.borrowed, "an") // Also unaccented Vietnamese in "hôm nay an gif".
        // Short technical insertions should not turn "bạn đang fix bug gì"
        // into an English clause. Explicit cues like "the" still switch immediately.
        add([.borrowed, .english], """
        app api bug build branch chat check code commit config data deploy design error feature
        fix function git issue link log mail meeting merge message patch project pull push release
        report request review server task team test testing tool update use version web website
        """)
        add(.kinship, "anh chị em con bác cô chú")
        add(.asksAboutFile, "thêm thiếu cần là đọc chọn xem mở tìm sửa dùng")
        // Preview hints are separate from word decisions. For instance, tes
        // should not flash té in "đang test", but can still commit as té.
        let technical = words("""
            backend frontend database deadline debug developer download feedback framework
            github insurance login manager password production software upload
            file files email emails source status case unit integration video chrome safari
            google vscode editor terminal browser english search menu progress toolbar
            dark light font size screen display system settings interface icon button
            user music audio youtube podcast pdf docx png jpg json html csv zip
            keyboard shortcut macbook iphone macos windows
            """)
        for word in technical { entries[word, default: []].insert(.technical) }
        let borrowed = entries.compactMap { key, hints in
            hints.isDisjoint(with: [.borrowed, .technical]) ? nil : key
        }
        for word in borrowed + Array(EnglishOpening.pairs.keys) {
            for prefix in word.indices.dropFirst() {
                entries[String(word[..<prefix]), default: []].insert(.technicalPrefix)
            }
        }
        entries["root", default: []].insert(.technicalPrefix)
        return entries
    }()

    static func prepareForTyping() {
        _ = entries.count
        _ = EnglishWords.contains("a")
        _ = EnglishOpening.lookupPrefixes.count
        _ = EnglishOpening.pairs.count
    }

    static func hints(for lower: String) -> Hints { entries[lower] ?? [] }
}

/// A transformed word may start an English phrase even within Vietnamese.
/// Require the next token to confirm it before changing any committed text.
struct EnglishOpening {
    let raw: String
    let rendered: String
    let embedded: Bool
    private let design: Bool

    init?(_ raw: String, rendered: String, in context: WritingContext, composer: Composer) {
        guard composer.readsEnglishPhrases, raw != rendered,
              context.startsClause || context.inVietnamese,
              raw.utf8.count <= Composer.limit, !raw.isEmpty else { return nil }
        let lower = raw.lowercased()
        // In "anh cả" and "chị cả", a following English word alone
        // must not turn the kinship term into "car".
        guard !context.protectsKinship(lower), !composer.preferred.contains(lower),
              !composer.exceptions.contains(lower), EnglishWords.contains(lower) else { return nil }
        design = lower == "theme" && context.expectsTheme
        embedded = context.inVietnamese
        self.raw = raw
        self.rendered = rendered
    }

    private static let leads = Lexicon.words("""
        define translate explain pronounce spell describing meaning dictionary synonym antonym
        pronunciation spelling definition learn learning practice imagine discover compare describe
        electric hybrid used rental cheap expensive luxury smart automatic classic sports racing
        beautiful lovely little young royal british american wild fresh clean cold hot warm
        bright dark red green blue black yellow white orange purple pink golden silver full
        mountain ocean wooden front back large small tiny double single heavy public local
        national international personal corporate income sales high speed next nearest
        """)
    // Avoid showing dè, dèi and deìn while typing "define". A boundary
    // still commits an ordinary Telex syllable such as def → dè.
    static let lookupPrefixes: Set<String> = {
        var result = Set<String>()
        for word in ["define", "definition", "translate", "translation", "pronounce",
                     "pronunciation", "dictionary", "synonym", "antonym", "spelling", "meaning"] {
            for length in 2...word.count { result.insert(String(word.prefix(length))) }
        }
        return result
    }()

    // Within Vietnamese, only very specific cues can protect the next
    // word. Avoid broad suffix rules and generic words like "new" or "next".
    static let embeddedLeads = Lexicon.words("""
        define translate pronounce spell dictionary synonym antonym pronunciation
        definition electric hybrid rental luxury royal fresh mountain
        """)
    // A terse English modifier in a Vietnamese sentence is only evidence
    // for its own collocations. "smart car" must not imply "smart theme file".
    static let pairs: [String: Set<String>] = [
        "dark": "theme", "light": "theme", "color": "theme", "custom": "theme",
        "search": "bar", "menu": "bar", "progress": "bar", "status": "bar",
        "navigation": "bar", "task": "bar", "title": "bar", "address": "bar", "side": "bar", "tool": "bar",
        "smart": "car", "used": "car", "sports": "car", "racing": "car",
        "cheap": "car beer taxi", "expensive": "car",
        "red": "rose", "blue": "moon", "full": "moon", "clean": "air",
        "cold": "air beer", "hot": "air", "front": "door", "wooden": "door chair",
        "binary": "tree", "family": "tree", "decision": "tree", "root": "cause",
        "open": "source", "source": "code", "test": "case", "unit": "test",
        "apple": "music watch", "microsoft": "word excel", "user": "interface",
        "visual": "studio", "google": "chrome", "font": "size", "file": "name"
    ].mapValues(Lexicon.words)

    static func isLead(_ word: String) -> Bool {
        if leads.contains(word) { return true }
        // Inflections and suffixes with a strong English signal. Only use
        // dictionary headwords, never arbitrary Telex or unaccented text.
        guard word.utf8.count >= 5, EnglishWords.contains(word) else { return false }
        return ["ing","tion","ment","ness","ship","ful","ous","less","able","ive","ical","ly","ed"].contains {
            word.hasSuffix($0)
        }
    }

    private static let lookups = Lexicon.words("""
        meaning meanings definition definitions pronunciation synonyms synonym antonym antonyms
        spelling etymology translation vocabulary dictionary examples explained plural singular
        """)
    private static let followers: [String: Set<String>] = [
        "car": "insurance rental rentals wash repair repairs dealer dealership accident park parking seat keys key battery door engine show price parts loan loans",
        "queen": "bee bees size bed elizabeth victoria mary consort mother of gambit chess",
        "theme": "park parks song songs music forest",
        "us": "dollar dollars embassy visa passport president citizens citizenship army states",
        "tax": "return returns refund refunds rate rates calculator credit season law bracket office",
        "air": "quality pollution conditioner conditioning purifier force pressure travel freight",
        "bus": "stop station ticket tickets timetable driver route schedule pass terminal",
        "bar": "chart charts code codes stool stools graph exam menu tender",
        "door": "lock locks handle handles bell mat frame knob key",
        "tree": "view house houses diagram roots structure traversal branches planting",
        "moon": "light landing phase phases rise cake festival",
        "bee": "hive honey sting keeper keeping", "beer": "garden bottle mug brewing",
        "hair": "cut salon dryer loss color style care", "rose": "garden gold petals water",
        "chest": "pain workout", "chair": "cover covers legs", "core": "values strength memory concepts",
        "arm": "chair wrestling", "barn": "owl", "cow": "milk boy", "dust": "collector storm",
        "horse": "racing riding power", "lawn": "mower care", "mix": "and tape music",
        "roof": "repair top tiles", "rest": "area room days assured", "six": "months years days weeks hours",
        "taxi": "driver service fare fares ride", "town": "hall center square",
        "worm": "hole", "morse": "code", "reef": "fish aquarium", "surf": "board shop",
        "sofa": "bed cover", "gene": "expression therapy", "germ": "theory",
        "sore": "throat", "coast": "guard", "corn": "starch syrup", "pair": "of",
        "lose": "weight money", "sense": "of", "seem": "like", "poor": "quality",
        "toast": "bread", "mast": "cell", "charm": "bracelet", "tar": "ball",
        "bow": "and tie", "roast": "beef chicken"
    ].mapValues(Lexicon.words)

    // Only suppress a transient tone when the second word still matches
    // a specific phrase or lookup. Commit still requires a complete match.
    func previews(_ next: String, composer: Composer) -> Bool {
        guard composer.readsEnglishPhrases, !next.isEmpty else { return false }
        let second = next.lowercased()
        guard !composer.preferred.contains(second) else { return false }
        if Self.lookups.contains(where: { $0.hasPrefix(second) }) { return true }
        return Self.followers[raw.lowercased()]?.contains(where: { $0.hasPrefix(second) }) == true
    }

    // In a bilingual query the confirming token itself can be Vietnamese.
    // Return its intended spelling so every client commits the same pair.
    func confirmation(_ next: String, before boundary: Character?, composer: Composer) -> String? {
        guard composer.readsEnglishPhrases, !next.isEmpty, next.utf8.count <= Composer.limit,
              " .,!?;:".contains(boundary ?? " ") else { return nil }
        let first = raw.lowercased(), second = next.lowercased()
        guard !composer.preferred.contains(first), !composer.exceptions.contains(first),
              !composer.preferred.contains(second), !composer.exceptions.contains(second) else { return nil }
        if accepts(first, second) { return next }
        if design, ["cho","trong","cuar","mowis","toosi","sangs","ddepj","macos","wordpress","vscode"].contains(second) {
            return composer.render(composer.parse(next), raw: next, final: true)
        }
        // Leave the proper name Nghĩa alone. Accept different Telex tone orders.
        guard next.utf8.count == 6, next.hasPrefix("ngh") else { return nil }
        let value = composer.render(composer.parse(next), raw: next, final: true)
        return value.lowercased() == "nghĩa" ? value : nil
    }

    private func accepts(_ first: String, _ second: String) -> Bool {
        if Self.lookups.contains(second) { return true }
        if Self.followers[first]?.contains(second) == true {
            // "thêm music" and "thêm song" are also valid editing requests.
            if embedded && first == "theme" { return second == "park" || second == "parks" }
            return true
        }
        guard !embedded else { return false }
        // "us is" is also the Vietnamese phrase "ú í".
        return first != "us" && ["is", "are", "was", "were", "means", "has"].contains(second)
    }
}

/// State between words is limited to context flags. Both Studio and the IMK session
/// use this state machine so a separator can affect the word on either side.
struct WritingContext {
    private enum Language { case unknown, english, vietnamese }
    private var previous = Language.unknown
    var startsClause: Bool { previous == .unknown && gap == 0 && !literal }
    var inVietnamese: Bool { previous == .vietnamese && !literal }
    private var englishNext = false
    private var pairTargets: Set<String>?
    // Only these short cues survive a space. Never keep the user's words.
    private enum Lookup { case none, verb, meaning, pronunciation, headword }
    private var lookup = Lookup.none
    private var flow = SmartFlow()
    private var inlineCode = false
    var expectsTheme: Bool { flow.expectsTheme }
    var expectsEnglishWord: Bool { flow.active || englishNext || lookup == .headword || pairTargets != nil }

    private mutating func updateLookup(_ word: String) {
        switch (lookup, word) {
        case (_, "tra"), (_, "dịch"), (.meaning, "của"): lookup = .verb
        case (_, "nghĩa"): lookup = .meaning
        case (_, "phát"): lookup = .pronunciation
        case (.pronunciation, "âm"): lookup = .verb
        case (.verb, "từ"), (.meaning, "từ"): lookup = .headword
        default: lookup = .none
        }
    }

    func protectsKinship(_ word: String) -> Bool {
        word == "car" && prompt.contains(.kinship)
    }

    private func designResponse(_ word: String) -> Bool {
        word.contains(where: { !$0.isASCII }) || word == "cho" || word == "trong"
    }

    mutating func acceptEnglish(_ last: String, before boundary: Character?, embedded: Bool) {
        self = Self()
        if boundary == " " {
            if embedded || designResponse(last) {
                previous = .vietnamese
            } else {
                previous = .english
                prompt = Lexicon.hints(for: last.lowercased())
            }
        }
    }
    // Allow two unknown words or a short technical phrase within Vietnamese.
    // Retain grammatical hints only, never the input text.
    private var gap = 0
    private var prompt: Lexicon.Hints = []
    private(set) var literal = false
    private(set) var spellingHints = [String: String]()

    func preserve(_ raw: String, lower: String, composer: Composer, final: Bool, before boundary: Character?) -> Bool {
        guard composer.mode != .vietnamese else { return false }
        if literal { return true }
        if !composer.exceptions.isEmpty && composer.exceptions.contains(lower) { return true }
        if let boundary, "@_/\\".contains(boundary) { return true }
        if composer.mode == .developer {
            if let boundary, "([=+$-".contains(boundary) || boundary.isNumber ||
                (boundary == "." && EnglishWords.contains(lower)) { return true }
        }
        if !composer.preferred.isEmpty && composer.preferred.contains(lower) { return false }
        if composer.layout == .telex, (composer.readsEnglishPhrases || composer.mode == .developer),
           (flow.filename(lower, at: boundary, preview: !final) ||
            flow.protects(lower, final: final, developer: composer.mode == .developer)) { return true }
        let hints = Lexicon.hints(for: lower)
        if composer.mode == .developer {
            if hints.contains(.code) { return true }
            if ["US", "FAQ", "VS"].contains(raw) { return true }
        }
        // A capital after a lowercase letter is a stronger signal than initial capitals.
        if raw != lower, let capital = raw.utf8.drop(while: { !(97...122).contains($0) }).firstIndex(where: { (65...90).contains($0) }) {
            // Shift may still be down on the last Telex tone key. Interior
            // capitals (getUserID, fooBar) remain a signal for identifiers.
            let trailingTone = composer.layout == .telex && raw.utf8.index(after: capital) == raw.utf8.endIndex
                && "SFRXJ".utf8.contains(raw.utf8[capital])
            if !trailingTone || composer.mode == .developer { return true }
        }
        guard composer.layout == .telex else { return false }
        // Distinguish a fresh field or clause from unknown words inside a
        // sentence. Keep Vietnamese cues, preferred words and VNI intact.
        // A prefix only affects preview. Re-evaluate on delete and commit.
        if previous == .unknown && gap == 0 && composer.standaloneEnglish &&
            EnglishWords.contains(lower, prefix: !final) { return true }
        if composer.readsEnglishPhrases {
            if (englishNext || lookup == .headword) && EnglishWords.contains(lower, prefix: !final) { return true }
            if let pairTargets, pairTargets.contains(lower) ||
                (!final && pairTargets.contains(where: { $0.hasPrefix(lower) })) { return true }
            if lower == "gif" && (prompt.contains(.fileFormat) || (raw == "GIF" && prompt.contains(.technical))) {
                return true
            }
            if !final && (startsClause || inVietnamese) && EnglishOpening.lookupPrefixes.contains(lower) { return true }
            if !final && inVietnamese && hints.contains(.technicalPrefix) && spellingHints.isEmpty { return true }
        }
        if !final, previous == .unknown, hints.contains(.opening) { return true }
        if lower == "us" { return prompt.contains(.usPrompt) || raw == "US" || previous == .english }
        if lower == "gif" { return previous == .english || (raw == "GIF" && previous != .vietnamese) }
        if lower == "cos" { return prompt.contains(.determiner) || (!final && previous == .english) }
        if lower == "bus" && prompt.contains(.busPrompt) { return true }
        if hints.contains(.english) { return true }
        if hints.contains(.ambiguous) { return previous != .vietnamese }
        guard previous == .english else { return false }
        if hints.contains(.contextual) || (!final && hints.contains(.preview)) { return true }
        // "dee" can mean "dê" in Vietnamese. Consult the large index only
        // after an English cue, never to override an explicit Vietnamese word.
        return EnglishWords.contains(lower, prefix: !final)
    }

    mutating func end(_ raw: String, rendered: String, before boundary: Character?, mode: TypingMode, spelling: Bool = false,
                      englishPhrases: Bool = false) {
        guard let boundary, boundary.isASCII, !boundary.isNewline,
              boundary.asciiValue != 127 else { self = Self(); return }
        if mode == .developer, inlineCode || boundary == "`" {
            // A Markdown code span ends at its closing delimiter or a line break.
            if boundary == "`" {
                let enter = !inlineCode
                self = Self()
                inlineCode = enter
                literal = enter
            }
            return
        }
        if mode == .vietnamese { self = Self() }
        if spelling && boundary == " " && !literal && !raw.isEmpty {
            spellingHints = ToneSpelling.following(rendered)
        } else if !spellingHints.isEmpty {
            spellingHints = [:]
        }
        guard mode != .vietnamese else { return }
        let word = rendered.lowercased()
        if mode == .developer || englishPhrases {
            flow.advance(word, before: boundary, mode: mode, startsClause: startsClause)
        }
        let completingLead = englishNext || lookup == .headword
        let targets = pairTargets
        pairTargets = nil
        englishNext = false
        if englishPhrases && boundary == " " && !literal {
            updateLookup(word)
        } else {
            lookup = .none
        }
        if boundary == " " {
            if literal { self = Self(); previous = .english }
            else if !raw.isEmpty {
                let lower = word
                let asksAboutFile = prompt.contains(.asksAboutFile)
                prompt = Lexicon.hints(for: lower)
                // Preserve the image format in "upload file gif", but let
                // the question in "cần thêm file gì" keep its Vietnamese tone.
                if englishPhrases && lower == "file" && !asksAboutFile {
                    prompt.insert(.fileFormat)
                }
                if englishPhrases && (inVietnamese || startsClause) && rendered == raw && !completingLead {
                    pairTargets = EnglishOpening.pairs[lower]
                }
                if rendered != raw || prompt.contains(.vietnamese) {
                    previous = .vietnamese
                    gap = 0
                } else if englishPhrases && previous == .vietnamese && (completingLead || targets?.contains(lower) == true) {
                    // One borrowed English token cannot switch the entire sentence.
                    prompt = []
                    gap = 0
                } else if englishPhrases && previous == .vietnamese && EnglishOpening.embeddedLeads.contains(lower) {
                    englishNext = true
                    gap = 0
                } else if englishPhrases && targets?.contains(lower) == true {
                    previous = .english
                    gap = 0
                } else if previous == .vietnamese && pairTargets != nil {
                    gap = 0
                } else if previous == .vietnamese && gap < (englishPhrases ? 4 : 2) &&
                            (prompt.contains(.borrowed) || (englishPhrases && prompt.contains(.technical))) {
                    gap += 1
                } else if !prompt.isDisjoint(with: [.determiner, .english, .code, .ambiguous, .usPrompt]) ||
                            (previous == .english && (prompt.contains(.contextual) || EnglishWords.contains(lower))) ||
                            (englishPhrases && previous == .unknown && EnglishOpening.isLead(lower)) {
                    previous = .english
                    gap = 0
                } else if gap < 2 {
                    gap += 1
                } else {
                    previous = .unknown
                }
            }
            literal = false
        } else if "@_/\\#".contains(boundary) || (boundary == "." && rendered == raw) ||
                    (mode == .developer && ("$-".contains(boundary) || boundary.isNumber)) {
            literal = true
        } else if !literal || boundary.isWhitespace || ",;()[]{}<>\"'".contains(boundary) {
            self = Self()
        }
    }
}
