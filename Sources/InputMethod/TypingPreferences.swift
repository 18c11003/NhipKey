// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation

/// Chromium can expose the selection of the previous editing surface while
/// the current marked range already belongs to a new word.
enum TextClient {
    case standard, chromium, word, spotlight

    init(_ id: String?) {
        switch id {
        case "com.google.Chrome", "com.google.Chrome.beta", "com.microsoft.edgemac", "com.brave.Browser",
             "com.tinyspeck.slackmacgap", "com.microsoft.VSCode",
             "com.microsoft.VSCodeInsiders", "com.todesktop.230313mzl4w4u92", "com.exafunction.windsurf": self = .chromium
        case "com.microsoft.Word": self = .word
        case "com.apple.Spotlight", "com.apple.campo": self = .spotlight
        default: self = .standard
        }
    }
}

// App-level rules only. Never inspect page URLs, document names or command text.
enum AppContext: String, CaseIterable {
    case browser = "Trình duyệt"
    case editor = "IDE và trình soạn mã"
    case terminal = "Terminal"

    static func identify(_ id: String) -> Self? {
        switch id {
        case "com.apple.Safari", "com.apple.SafariTechnologyPreview", "org.mozilla.firefox",
             "com.google.Chrome", "com.google.Chrome.beta", "com.microsoft.edgemac",
             "com.brave.Browser", "company.thebrowser.Browser", "org.chromium.Chromium",
             "com.vivaldi.Vivaldi", "com.operasoftware.Opera": return .browser
        case "dev.warp.Warp-Stable", "net.kovidgoyal.kitty", "org.alacritty", "com.github.wez.wezterm",
             "co.zeit.hyper", "com.termius-dmg.mac": return .terminal
        case "com.google.android.studio", "com.apple.dt.Xcode-beta", "com.microsoft.VSCodeExploration",
             "com.exafunction.windsurf", "com.panic.Nova", "com.github.atom": return .editor
        default:
            if TypingMode.terminals.contains(id) { return .terminal }
            if id.hasPrefix("com.jetbrains.") || TypingMode.editors.contains(id) { return .editor }
            return nil
        }
    }
}

final class TypingPreferences {
    private let defaults: UserDefaults
    static let additionalEditors: Set<String> = ["com.todesktop.230313mzl4w4u92", "com.exafunction.windsurf"]
    static let codeApps = additionalEditors.union(["com.microsoft.VSCode", "com.microsoft.VSCodeInsiders"])

    enum Focus: Equatable {
        case editor, terminal, search, chat
        static func classify(_ classes: [String]) -> Self {
            if classes.contains("xterm-helper-textarea") { return .terminal }
            if classes.contains(where: { ["search-input", "find-input", "replace-input", "search-widget", "monaco-findInput", "find-widget", "quick-input-widget"].contains($0) }) { return .search }
            if classes.contains(where: { ["interactive-input-part", "chat-input-container", "chat-input-part", "chat-input-editor", "aichat-input"].contains($0) }) { return .chat }
            return .editor
        }
    }
    private let additionalFocus: Bool
    private let zones: Bool
    private let balancedSpelling: Bool
    private(set) var focusApp: String?
    private(set) var focus = Focus.editor

    func observes(_ id: String?) -> Bool {
        guard let id, Self.codeApps.contains(id) else { return false }
        return Self.additionalEditors.contains(id) ? additionalFocus : autoTerminal
    }
    func detectFocus(_ zone: Focus, in id: String?) {
        let app = observes(id) && !manualTerminal(in: id) ? id : nil
        let next: Focus = app == nil || (!zones && zone != .terminal) ? .editor : zone
        let target = next == .editor ? nil : app
        if focus != next || focusApp != target { detectedEnglish = next != .chat }
        focus = next
        focusApp = target
        detectedTerminal = next == .terminal ? target : nil
    }
    static var spotlightID: String {
        if #available(macOS 27.0, *) { return "com.apple.campo" }
        return "com.apple.Spotlight"
    }
    let smartContext: Bool
    private let browserMode: TypingMode
    private let editorMode: TypingMode
    let autoTerminal: Bool
    let showIndicator: Bool
    let quickRecovery: Bool
    let quietComposition: Bool
    let inlineEnabled: Bool
    private var inlineOverrides: [String: Bool]
    private let toneSpelling: Bool
    let toneOverrides: [String: Bool]
    private(set) var detectedTerminal: String?
    private var detectedEnglish = true
    // Manual Terminal Mode overrides automatic focus and the editor language.
    private var terminalEnglish: [String: Bool]
    private var englishApps: Set<String>
    private var modes: [String: String]
    private var sharedMode: TypingMode
    private var exceptions = Set<String>()
    private var preferred = Set<String>()
    private var localRules: [String: [String: Bool]] = [:]
    private var resolved: [String: (Set<String>, Set<String>)] = [:]
    private var preferredSource = ""
    private var exceptionSource = ""
    private var modern: Bool
    private var restore: Bool
    private let studio = UserDefaults(suiteName: KeyboardOptions.studioID)
    let shortcut: SwitchShortcut
    private let macros: [String: TextMacro]
    let literalShortcut: Bool
    private let englishPhrases: Bool
    private let standaloneEnglish: Bool
    private(set) var holdFn: Bool
    private var layouts: [String: String]
    private(set) var remember: Bool
    private(set) var shortcutEnabled: Bool
    static let guardedApps: Set<String> = Set(["com.apple.Spotlight", "com.apple.campo", "com.apple.Terminal",
                                           "com.google.Chrome", "com.google.Chrome.beta", "com.microsoft.Word",
                                           "com.microsoft.VSCode", "com.microsoft.VSCodeInsiders"]).union(additionalEditors)
    private var guardedOverrides: [String: Bool]
    private var macroExclusions: Set<String>
    private var globalEnglish: Bool
    private let defaultLayout: Layout
    private var globalLayout: Layout

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        literalShortcut = !defaults.bool(forKey: KeyboardOptions.disableLiteralShortcut)
        englishPhrases = !defaults.bool(forKey: KeyboardOptions.disableEnglishPhrases)
        standaloneEnglish = defaults.bool(forKey: KeyboardOptions.standaloneEnglish)
        smartContext = defaults.bool(forKey: "smartContext")
        browserMode = TypingMode(rawValue: defaults.string(forKey: "browserMode") ?? "") ?? .smart
        editorMode = TypingMode(rawValue: defaults.string(forKey: "editorMode") ?? "") ?? .developer
        additionalFocus = defaults.bool(forKey: "additionalEditorFocus")
        zones = defaults.bool(forKey: "editorZones")
        balancedSpelling = defaults.bool(forKey: KeyboardOptions.balancedSpelling)
        autoTerminal = defaults.bool(forKey: "autoTerminal")
        showIndicator = !defaults.bool(forKey: "hideModeIndicator")
        inlineEnabled = !defaults.bool(forKey: KeyboardOptions.disableInline)
        inlineOverrides = defaults.dictionary(forKey: KeyboardOptions.inlineApps) as? [String: Bool] ?? [:]
        quietComposition = !defaults.bool(forKey: KeyboardOptions.systemComposition)
        toneSpelling = !defaults.bool(forKey: KeyboardOptions.disableToneSpelling)
        quickRecovery = !defaults.bool(forKey: "disableQuickRecovery")
        toneOverrides = defaults.dictionary(forKey: "toneOverrides") as? [String: Bool] ?? [:]
        terminalEnglish = (defaults.dictionary(forKey: "terminalEnglish") as? [String: Bool] ?? [:])
            .filter { Self.codeApps.contains($0.key) }
        guardedOverrides = defaults.dictionary(forKey: "guardedApps") as? [String: Bool] ?? [:]
        macroExclusions = Set(defaults.stringArray(forKey: "macroExclusions") ?? [])
        shortcut = SwitchShortcut.read(defaults)
        macros = TextMacro.enabledMap(defaults)
        modern = defaults.bool(forKey: "modern")
        restore = !defaults.bool(forKey: "disableRestore")
        modes = defaults.dictionary(forKey: "modesByApp") as? [String: String] ?? [:]
        sharedMode = TypingMode(rawValue: defaults.string(forKey: "sharedMode") ?? "") ?? .smart
        holdFn = !defaults.bool(forKey: "disableHoldFn")
        // Keep the English overrides and default layout from 0.2.
        englishApps = Set(defaults.stringArray(forKey: "directApps") ?? [])
        layouts = defaults.dictionary(forKey: "layoutsByApp") as? [String: String] ?? [:]
        remember = !defaults.bool(forKey: "disableAppMemory")
        shortcutEnabled = !defaults.bool(forKey: "disableControlShift")
        globalEnglish = defaults.bool(forKey: "globalEnglish")
        defaultLayout = Layout(rawValue: defaults.string(forKey: "layout") ?? "") ?? .telex
        globalLayout = Layout(rawValue: defaults.string(forKey: "sharedLayout") ?? "") ?? defaultLayout
        localRules = defaults.dictionary(forKey: PersonalLexicon.key) as? [String: [String: Bool]] ?? [:]
        reloadExceptions()
    }

    func reloadExceptions() {
        let source = studio?.string(forKey: Lexicon.personalKey) ?? ""
        let vietnamese = studio?.string(forKey: Lexicon.preferredKey) ?? ""
        guard source != exceptionSource || vietnamese != preferredSource else { return }
        resolved.removeAll()
        preferredSource = vietnamese
        preferred = Lexicon.words(vietnamese)
        exceptionSource = source
        exceptions = Lexicon.words(source)
    }

    func mode(in id: String?) -> TypingMode {
        if let id, focusApp == id, focus == .chat, !manualTerminal(in: id) { return .smart }
        guard remember, let id else { return sharedMode }
        return modes[id].flatMap(TypingMode.init(rawValue:)) ?? automaticMode(in: id)
    }

    func automaticMode(in id: String) -> TypingMode {
        guard smartContext, let context = AppContext.identify(id) else { return .suggested(for: id) }
        switch context {
        case .browser: return browserMode
        case .editor: return editorMode
        case .terminal: return .developer
        }
    }

    func isTerminal(_ id: String) -> Bool {
        TypingMode.terminals.contains(id) || (remember && smartContext && AppContext.identify(id) == .terminal)
    }

    func setMode(_ mode: TypingMode, in id: String?) {
        if remember, let id {
            modes[id] = mode.rawValue
            defaults.set(modes, forKey: "modesByApp")
        } else {
            sharedMode = mode
            defaults.set(mode.rawValue, forKey: "sharedMode")
        }
        setEnglish(false, in: id)
    }

    func toggleHoldFn() {
        holdFn.toggle()
        defaults.set(!holdFn, forKey: "disableHoldFn")
    }

    // Automatic focus is transient. Never write it to the editor profile.
    func detectTerminal(_ id: String?) {
        detectFocus(id == nil ? .editor : .terminal, in: id)
    }

    func manualTerminal(in id: String?) -> Bool {
        guard let id else { return false }
        return terminalEnglish[id] != nil
    }

    func terminalMode(in id: String?) -> Bool {
        guard let id else { return false }
        return manualTerminal(in: id) || id == detectedTerminal
    }

    func setTerminalMode(_ enabled: Bool, in id: String) {
        guard Self.codeApps.contains(id), enabled != manualTerminal(in: id) else { return }
        terminalEnglish[id] = enabled ? true : nil
        defaults.set(terminalEnglish, forKey: "terminalEnglish")
    }

    func english(in id: String?) -> Bool {
        if let id, let override = terminalEnglish[id] { return override }
        if let id, id == focusApp { return detectedEnglish }
        return baseEnglish(in: id)
    }

    func baseEnglish(in id: String?) -> Bool {
        guard remember, let id else { return globalEnglish }
        if isTerminal(id), modes[id] == nil, layouts[id] == nil { return true }
        return englishApps.contains(id)
    }

    func macros(in id: String?) -> [String: TextMacro] {
        guard !macros.isEmpty, let id, !terminalMode(in: id), !(id == focusApp && focus == .search), allowsMacros(in: id) else { return [:] }
        return macros
    }

    var configuredApps: Set<String> {
        englishApps.union(modes.keys).union(layouts.keys).union(guardedOverrides.keys).union(macroExclusions).union(terminalEnglish.keys).union(inlineOverrides.keys)
    }

    func guardOverride(in id: String) -> Bool? { guardedOverrides[id] }

    func setGuardOverride(_ value: Bool?, in id: String) {
        guardedOverrides[id] = value
        defaults.set(guardedOverrides, forKey: "guardedApps")
    }

    func guardComposition(in id: String?) -> Bool {
        guard let id else { return false }
        return guardedOverrides[id] ?? Self.guardedApps.contains(id)
    }

    static func canUseInline(_ id: String) -> Bool {
        !id.isEmpty && TextClient(id) != .word &&
            AppContext.identify(id) != .terminal && !codeApps.contains(id)
    }

    func inlineChoice(_ id: String) -> Bool {
        if let choice = inlineOverrides[id] { return choice }
        return TextClient(id) == .spotlight ||
            ["com.apple.TextEdit", "com.apple.Safari", "com.apple.SafariTechnologyPreview",
             "com.google.Chrome", "com.google.Chrome.beta"].contains(id)
    }

    func inlineTyping(in id: String?) -> Bool {
        guard inlineEnabled, let id, inlineChoice(id) else { return false }
        return Self.canUseInline(id) && !terminalMode(in: id)
    }

    func allowsMacros(in id: String) -> Bool {
        id != KeyboardOptions.studioID && !isTerminal(id) && !macroExclusions.contains(id)
    }

    func saveProfile(_ id: String, english: Bool, layout: Layout?, mode: TypingMode?,
                     macros: Bool, guarded: Bool, inline: Bool? = nil) {
        if let inline { inlineOverrides[id] = inline }
        layouts[id] = layout?.rawValue
        modes[id] = mode?.rawValue
        if english { englishApps.insert(id) } else { englishApps.remove(id) }
        if !english && isTerminal(id) && layout == nil && mode == nil {
            modes[id] = TypingMode.developer.rawValue
        }
        if macros { macroExclusions.remove(id) } else { macroExclusions.insert(id) }
        guardedOverrides[id] = guarded
        persistProfiles()
    }

    func resetProfile(_ id: String) {
        setTerminalMode(false, in: id)
        englishApps.remove(id)
        modes.removeValue(forKey: id)
        layouts.removeValue(forKey: id)
        guardedOverrides.removeValue(forKey: id)
        inlineOverrides.removeValue(forKey: id)
        macroExclusions.remove(id)
        persistProfiles()
    }

    func layoutOverride(_ id: String) -> Layout? { layouts[id].flatMap(Layout.init(rawValue:)) }
    func modeOverride(_ id: String) -> TypingMode? { modes[id].flatMap(TypingMode.init(rawValue:)) }

    private func persistProfiles() {
        defaults.set(modes, forKey: "modesByApp")
        defaults.set(layouts, forKey: "layoutsByApp")
        defaults.set(englishApps.sorted(), forKey: "directApps")
        defaults.set(guardedOverrides, forKey: "guardedApps")
        defaults.set(inlineOverrides, forKey: KeyboardOptions.inlineApps)
        defaults.set(macroExclusions.sorted(), forKey: "macroExclusions")
    }

    func composer(in id: String?) -> Composer {
        let local = id.flatMap { layouts[$0] }.flatMap(Layout.init(rawValue:))
        let selected = mode(in: id)
        var rules = (exceptions, preferred)
        if let id, localRules[id] != nil {
            if let cached = resolved[id] { rules = cached }
            else {
                rules = PersonalLexicon(literal: exceptions, vietnamese: preferred, apps: localRules).applying(id)
                resolved[id] = rules
            }
        }
        let spelling = toneSpelling && selected != .developer && TextClient(id) != .spotlight &&
            AppContext.identify(id ?? "") != .terminal && !terminalMode(in: id)
        return Composer(layout: remember && id != nil ? (local ?? defaultLayout) : globalLayout,
                        modern: modern, toneOverrides: toneOverrides, restore: restore,
                        mode: selected, exceptions: rules.0, preferred: rules.1, toneSpelling: spelling, balancedSpelling: balancedSpelling,
                        standaloneEnglish: standaloneEnglish,
                        englishPhrases: englishPhrases && !terminalMode(in: id) &&
                            AppContext.identify(id ?? "") != .terminal)
    }

    func setEnglish(_ value: Bool, in id: String?) {
        if let id, manualTerminal(in: id) {
            terminalEnglish[id] = value
            defaults.set(terminalEnglish, forKey: "terminalEnglish")
            return
        }
        if let id, id == focusApp { detectedEnglish = value; return }
        if remember, let id {
            if !value, isTerminal(id), modes[id] == nil {
                modes[id] = TypingMode.developer.rawValue
                defaults.set(modes, forKey: "modesByApp")
            }
            if value { englishApps.insert(id) } else { englishApps.remove(id) }
            defaults.set(englishApps.sorted(), forKey: "directApps")
        } else {
            globalEnglish = value
            defaults.set(value, forKey: "globalEnglish")
        }
    }

    func setLayout(_ layout: Layout, in id: String?) {
        if remember, let id {
            layouts[id] = layout.rawValue
            defaults.set(layouts, forKey: "layoutsByApp")
        } else {
            globalLayout = layout
            defaults.set(layout.rawValue, forKey: "sharedLayout")
        }
        setEnglish(false, in: id)
    }

    func toggleMemory(in id: String?) {
        let english = baseEnglish(in: id)
        let layout = composer(in: id).layout
        let selectedMode = mode(in: id)
        remember.toggle()
        defaults.set(!remember, forKey: "disableAppMemory")
        if !remember {
            setMode(selectedMode, in: nil)
            setLayout(layout, in: nil)
            setEnglish(english, in: nil)
        }
    }

    func toggleShortcut() {
        shortcutEnabled.toggle()
        defaults.set(!shortcutEnabled, forKey: "disableControlShift")
    }

    func toggleModern() { modern.toggle(); defaults.set(modern, forKey: "modern") }
    func toggleRestore() { restore.toggle(); defaults.set(!restore, forKey: "disableRestore") }
}
