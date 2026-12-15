// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation

final class TypingPreferences {
    private let defaults: UserDefaults
    private var englishApps: Set<String>
    private var modes: [String: String]
    private var sharedMode: TypingMode
    private var exceptions = Set<String>()
    private var preferred = Set<String>()
    private var preferredSource = ""
    private var exceptionSource = ""
    private var modern: Bool
    private var restore: Bool
    private let studio = UserDefaults(suiteName: KeyboardOptions.studioID)
    let shortcut: SwitchShortcut
    private let macros: [String: TextMacro]
    private(set) var holdFn: Bool
    private var layouts: [String: String]
    private(set) var remember: Bool
    private(set) var shortcutEnabled: Bool
    static let guardedApps: Set<String> = ["com.apple.Spotlight", "com.apple.Terminal",
                                           "com.google.Chrome", "com.google.Chrome.beta", "com.microsoft.Word",
                                           "com.microsoft.VSCode", "com.microsoft.VSCodeInsiders"]
    private var guardedOverrides: [String: Bool]
    private var macroExclusions: Set<String>
    private var globalEnglish: Bool
    private let defaultLayout: Layout
    private var globalLayout: Layout

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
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
        reloadExceptions()
    }

    func reloadExceptions() {
        let source = studio?.string(forKey: Lexicon.personalKey) ?? ""
        let vietnamese = studio?.string(forKey: Lexicon.preferredKey) ?? ""
        guard source != exceptionSource || vietnamese != preferredSource else { return }
        preferredSource = vietnamese
        preferred = Lexicon.words(vietnamese)
        exceptionSource = source
        exceptions = Lexicon.words(source)
    }

    func mode(in id: String?) -> TypingMode {
        guard remember, let id else { return sharedMode }
        return modes[id].flatMap(TypingMode.init(rawValue:)) ?? .suggested(for: id)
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

    func english(in id: String?) -> Bool {
        guard remember, let id else { return globalEnglish }
        if TypingMode.terminals.contains(id), modes[id] == nil, layouts[id] == nil { return true }
        return englishApps.contains(id)
    }

    func macros(in id: String?) -> [String: TextMacro] {
        guard !macros.isEmpty, let id, id != KeyboardOptions.studioID,
              !TypingMode.terminals.contains(id), !macroExclusions.contains(id) else { return [:] }
        return macros
    }

    var configuredApps: Set<String> {
        englishApps.union(modes.keys).union(layouts.keys).union(guardedOverrides.keys).union(macroExclusions)
    }

    func guardComposition(in id: String?) -> Bool {
        guard let id else { return false }
        return guardedOverrides[id] ?? Self.guardedApps.contains(id)
    }

    func allowsMacros(in id: String) -> Bool {
        id != KeyboardOptions.studioID && !TypingMode.terminals.contains(id) && !macroExclusions.contains(id)
    }

    func saveProfile(_ id: String, english: Bool, layout: Layout?, mode: TypingMode?,
                     macros: Bool, guarded: Bool) {
        layouts[id] = layout?.rawValue
        modes[id] = mode?.rawValue
        if english { englishApps.insert(id) } else { englishApps.remove(id) }
        if !english && TypingMode.terminals.contains(id) && layout == nil && mode == nil {
            modes[id] = TypingMode.developer.rawValue
        }
        if macros { macroExclusions.remove(id) } else { macroExclusions.insert(id) }
        guardedOverrides[id] = guarded
        persistProfiles()
    }

    func resetProfile(_ id: String) {
        englishApps.remove(id)
        modes.removeValue(forKey: id)
        layouts.removeValue(forKey: id)
        guardedOverrides.removeValue(forKey: id)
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
        defaults.set(macroExclusions.sorted(), forKey: "macroExclusions")
    }

    func composer(in id: String?) -> Composer {
        let local = id.flatMap { layouts[$0] }.flatMap(Layout.init(rawValue:))
        return Composer(layout: remember && id != nil ? (local ?? defaultLayout) : globalLayout,
                        modern: modern, restore: restore,
                        mode: mode(in: id), exceptions: exceptions, preferred: preferred)
    }

    func setEnglish(_ value: Bool, in id: String?) {
        if remember, let id {
            if !value, TypingMode.terminals.contains(id), modes[id] == nil {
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
        let english = english(in: id)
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
