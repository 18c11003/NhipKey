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
        "com.apple.dt.Xcode", "dev.zed.Zed", "com.sublimetext.4"
    ]

    static func suggested(for app: String?) -> Self {
        guard let app else { return .smart }
        if terminals.contains(app) || app.hasPrefix("com.jetbrains.") || editors.contains(app) { return .developer }
        if ["com.microsoft.Word", "com.apple.iWork.Pages"].contains(app) { return .vietnamese }
        return .smart
    }
}

// Only hand-written vocabulary and local user exceptions. No text history.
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
    }

    private static let entries: [String: Hints] = {
        var entries = [String: Hints]()
        func add(_ hints: Hints, _ text: String) {
            for word in words(text) {
                entries[word, default: []].formUnion(hints)
                // English prefixes are hints only for marked text. On commit,
                // "ser" can still become "sẻ" even though "server" starts with it.
                if !hints.isDisjoint(with: [.english, .contextual]) {
                    var prefix = word
                    while prefix.count > 1 {
                        prefix.removeLast()
                        entries[prefix, default: []].insert(.preview)
                    }
                }
            }
        }
        add(.english, """
        the this that these those then when where why how what which who was were will would could
        should can have had do does did but and with without from your you our their his her its
        they there here about after before between all any been some more most much only very
        good great best first last next now new just still down over out into back right left up
        on off yes no not please thanks thank sorry help need want know time day week year today
        tomorrow ask answer questions question email mail message review reply send meet meeting
        team teams work task tasks done draft edit read write share link click open close save copy
        paste pass fail start stop run build release version docs document search page box file files
        rows keys logs tags notes name text case source reset restart list host post raw rust aws ux
        swift windows mac linux chrome apple word google github chatgpt slack zoom docker java
        localhost server client group home site website screen desktop view url info news login
        sign password public private free pro plus admin support account access success process
        online order issue report status error debug fix bug test user use get set push pull merge
        commit branch main config data update check code app if else var let for try class return
        food book room soon see too look cool green need keep feel hello coffee morning night
        sorry miss less press across full sleep school call small show low flow slow fast high
        save remove install go end cost lost best buy sell payment price total sound soundbox
        os ios queue queues wow www boss busy goes two tip tips route routes token tokens
        boots books loop loops cook cookies screens news tests class classes access process processes
        issues office offers jobs posts tools groups apps bytes size scroll errors
        choices steps follow choose cross gross meets weeks users requests
        browser browsers workflow workflows markdown settings options dashboard console cursor script
        commands parameters payload object fields values customer fixes crashes
        hardware software networks services address content comments analytics
        depends dependencies types proxy replace inspect resolve conflict conflicts
        examples cache clear shortcuts mouse clocks keyboard layouts
        deploy deployment changes patch rollback upstream downstream develop remote checkout squash
        profile preview previewer sync feedback sprint pipeline feature features
        format image images photo video audio animation attachment screenshot upload download
        assigned pending approve approved discuss discussion comment
        messages notifications channel thread inbox editor terminal workspace command
        latest stable crash freezes troubleshooting soft hard branches
        offline monday friday schedule invite invoice template example performance
        readme export import request response service system project development database
        i me my mine he she we it am are be being to in by at a an must using
        won win wing world web working wrong warm warn worst writing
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
        // Prefer Vietnamese for these keys in Vietnamese prose, including "cảm ơn".
        add(.ambiguous, "as is of or has own")
        add(.contextual, """
        gas tax bar car bus far caps saw hours ours his pass boss loss air sir dear ass
        arm barn beer bee boom boost born burn cast chair chef chest core cow dawn deer door
        dust hair law moon nose pair queen rose tree mix rest six town seen theme seem roof poor sense refer lose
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
        return entries
    }()

    static func hints(for lower: String) -> Hints { entries[lower] ?? [] }
}

/// State between words is limited to context flags. Both Studio and the IMK session
/// use this state machine so a separator can affect the word on either side.
struct WritingContext {
    private enum Language { case unknown, english, vietnamese }
    private var previous = Language.unknown
    // Carry language across up to two unknown words or technical insertions.
    // Retain grammatical hints only, never the input text.
    private var gap = 0
    private var prompt: Lexicon.Hints = []
    private(set) var literal = false

    func preserve(_ raw: String, lower: String, composer: Composer, final: Bool, before boundary: Character?) -> Bool {
        guard composer.mode != .vietnamese else { return false }
        if literal { return true }
        if !composer.exceptions.isEmpty && composer.exceptions.contains(lower) { return true }
        if let boundary, "@_/\\".contains(boundary) { return true }
        if composer.mode == .developer {
            if let boundary, "([=+$".contains(boundary) || boundary.isNumber { return true }
        }
        if !composer.preferred.isEmpty && composer.preferred.contains(lower) { return false }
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
        if lower == "us" { return prompt.contains(.usPrompt) || raw == "US" || (!final && previous == .english) }
        if lower == "gif" { return previous == .english || (raw == "GIF" && previous != .vietnamese) }
        if lower == "cos" { return prompt.contains(.determiner) }
        if lower == "bus" && prompt.contains(.busPrompt) { return true }
        if hints.contains(.english) { return true }
        if hints.contains(.ambiguous) { return previous != .vietnamese }
        return previous == .english && (hints.contains(.contextual) || (!final && hints.contains(.preview)))
    }

    mutating func end(_ raw: String, rendered: String, before boundary: Character?, mode: TypingMode) {
        guard mode != .vietnamese, let boundary, boundary.isASCII, !boundary.isNewline,
              boundary.asciiValue != 127 else { self = Self(); return }
        if boundary == " " {
            if literal { self = Self(); previous = .english }
            else if !raw.isEmpty {
                prompt = Lexicon.hints(for: rendered.lowercased())
                if rendered != raw || prompt.contains(.vietnamese) {
                    previous = .vietnamese
                    gap = 0
                } else if previous == .vietnamese && prompt.contains(.borrowed) && gap < 2 {
                    gap += 1
                } else if !prompt.isDisjoint(with: [.determiner, .english, .code, .ambiguous, .usPrompt]) ||
                            (previous == .english && prompt.contains(.contextual)) {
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
