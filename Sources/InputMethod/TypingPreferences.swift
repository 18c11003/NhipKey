// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation

final class TypingPreferences {
    private let defaults: UserDefaults
    private var englishApps: Set<String>
    private var layouts: [String: String]
    private(set) var remember: Bool
    private(set) var shortcutEnabled: Bool
    private var globalEnglish: Bool
    private let defaultLayout: Layout
    private var globalLayout: Layout

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        // Keep the English overrides and default layout from 0.2.
        englishApps = Set(defaults.stringArray(forKey: "directApps") ?? [])
        layouts = defaults.dictionary(forKey: "layoutsByApp") as? [String: String] ?? [:]
        remember = !defaults.bool(forKey: "disableAppMemory")
        shortcutEnabled = !defaults.bool(forKey: "disableControlShift")
        globalEnglish = defaults.bool(forKey: "globalEnglish")
        defaultLayout = Layout(rawValue: defaults.string(forKey: "layout") ?? "") ?? .telex
        globalLayout = Layout(rawValue: defaults.string(forKey: "sharedLayout") ?? "") ?? defaultLayout
    }

    func english(in id: String?) -> Bool {
        guard remember, let id else { return globalEnglish }
        return englishApps.contains(id)
    }

    func composer(in id: String?) -> Composer {
        let local = id.flatMap { layouts[$0] }.flatMap(Layout.init(rawValue:))
        return Composer(layout: remember && id != nil ? (local ?? defaultLayout) : globalLayout,
                        modern: defaults.bool(forKey: "modern"),
                        restore: !defaults.bool(forKey: "disableRestore"))
    }

    func setEnglish(_ value: Bool, in id: String?) {
        if remember, let id {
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
        remember.toggle()
        defaults.set(!remember, forKey: "disableAppMemory")
        if !remember {
            setLayout(layout, in: nil)
            setEnglish(english, in: nil)
        }
    }

    func toggleShortcut() {
        shortcutEnabled.toggle()
        defaults.set(!shortcutEnabled, forKey: "disableControlShift")
    }

    func toggleModern() { defaults.set(!defaults.bool(forKey: "modern"), forKey: "modern") }
    func toggleRestore() { defaults.set(!defaults.bool(forKey: "disableRestore"), forKey: "disableRestore") }
}
