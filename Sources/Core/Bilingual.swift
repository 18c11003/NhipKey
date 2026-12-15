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

    private static let editors: Set<String> = [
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
    static let english = words("""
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
        """)
    // Ambiguous Telex sequences. Prefer the Vietnamese reading after Vietnamese prose.
    static let ambiguous = words("as is of or has us own")
    // These can also be Vietnamese keystrokes (có, hà, gì). Only
    // protect the English reading after a matching phrase or English clause.
    static let contextual = words("gif gas tax bar car bus far caps saw has hours ours his pass boss loss air sir dear ass")
    static let determiners = words("a an the my your our this save open export import")
    static let vietnamesePrompts = words("là làm có ăn gì cái biết nói muốn hỏi")
    static let vietnamese = words("""
        tôi mình bạn anh chị em chúng ta các người này ấy đó hôm nay ngày mai giờ đang đã sẽ
        là và ở có cho của với nhé ạ rồi không được đến từ vào ra để một hai những cái trong
        trên dưới nếu khi thì về làm xem viết chữ gõ thử lỗi giúp cần muốn phải đúng sửa thêm
        chào xin chúc cảm ơn buổi sáng chiều tối đường phố tiếng việt nam gì nhé ăn gửi
        bên đâu thế sao chắc hỏi đang đợi học nghỉ ai luôn vừa khi nào cũng thấy biết chuyện
        máy tính bàn phím ứng dụng mã nguồn mở đây rất tốt quá đẹp yêu hay còn vui lòng
        """)
    static let code = words("""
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
}

/// State between words is limited to context flags. Both Studio and the IMK session
/// use this state machine so a separator can affect the word on either side.
struct WritingContext {
    private enum Language { case unknown, english, vietnamese }
    private var previous = Language.unknown
    // Carry language across up to two unknown words (e.g. proper names).
    // Retain grammatical hints only, never the input text.
    private var gap = 0
    private var expectsEnglish = false
    private var expectsVietnamese = false
    private(set) var literal = false

    func preserve(_ raw: String, composer: Composer, before boundary: Character? = nil) -> Bool {
        guard composer.mode != .vietnamese else { return false }
        if literal { return true }
        let lower = raw.lowercased()
        if composer.exceptions.contains(lower) { return true }
        if let boundary, "@_/\\".contains(boundary) { return true }
        if composer.mode == .developer {
            if let boundary, "([=+$".contains(boundary) || boundary.isNumber { return true }
        }
        if composer.preferred.contains(lower) { return false }
        if composer.mode == .developer {
            if Lexicon.code.contains(lower) { return true }
            if ["US", "FAQ", "VS"].contains(raw) { return true }
        }
        // A capital after a lowercase letter is a stronger signal than initial capitals.
        if let capital = raw.utf8.drop(while: { !(97...122).contains($0) }).firstIndex(where: { (65...90).contains($0) }) {
            // Shift may still be down on the last Telex tone key. Interior
            // capitals (getUserID, fooBar) remain a signal for identifiers.
            let trailingTone = composer.layout == .telex && raw.utf8.index(after: capital) == raw.utf8.endIndex
                && "SFRXJ".utf8.contains(raw.utf8[capital])
            if !trailingTone || composer.mode == .developer { return true }
        }
        guard composer.layout == .telex else { return false }
        if expectsVietnamese && lower == "gif" { return false }
        if expectsEnglish && (lower == "cos" || Lexicon.contextual.contains(lower) || Lexicon.ambiguous.contains(lower)) { return true }
        if previous == .english && Lexicon.contextual.contains(lower) { return true }
        if Lexicon.english.contains(lower) { return true }
        if Lexicon.ambiguous.contains(lower) { return previous != .vietnamese }
        if lower == "gif" { return previous == .english || (raw == "GIF" && previous != .vietnamese) }
        return false
    }

    mutating func end(_ raw: String, rendered: String, before boundary: Character?, mode: TypingMode) {
        guard mode != .vietnamese, let boundary, boundary.isASCII, !boundary.isNewline,
              boundary.asciiValue != 127 else { self = Self(); return }
        if boundary == " " {
            if literal { self = Self(); previous = .english }
            else if !raw.isEmpty {
                let lower = raw.lowercased()
                expectsEnglish = Lexicon.determiners.contains(lower)
                expectsVietnamese = Lexicon.vietnamesePrompts.contains(rendered.lowercased())
                if rendered != raw || Lexicon.vietnamese.contains(lower) {
                    previous = .vietnamese
                    gap = 0
                } else if expectsEnglish || Lexicon.english.contains(lower) || Lexicon.code.contains(lower) ||
                            Lexicon.ambiguous.contains(lower) {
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
