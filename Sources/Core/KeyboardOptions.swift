// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import AppKit

enum KeyboardOptions {
    static let studioID = "io.github.18c11003.NhipKeyStudio"
    static let showSettings = Notification.Name(studioID + ".showSettings")
    static let changed = Notification.Name(studioID + ".settingsChanged")
    static let shortcut = "switchShortcut"
    static let macros = "textMacros"
    static let disableToneSpelling = "disableToneSpelling"
    static let disableLiteralShortcut = "disableLiteralShortcut"
    static let disableEnglishPhrases = "disableEnglishPhrases"
    static let standaloneEnglish = "standaloneEnglish"
    static let disableInline = "disableInline"
    static let inlineApps = "inlineApps"
    static let systemComposition = "systemComposition"
    static let disableMacros = "disableMacros"

    static func notify(_ defaults: UserDefaults) {
        defaults.synchronize()
        DistributedNotificationCenter.default().postNotificationName(changed, object: nil,
            userInfo: nil, deliverImmediately: true)
    }
}

struct SwitchShortcut: Codable, Equatable {
    enum Pair: String, Codable, CaseIterable {
        case controlShift = "Ctrl + Shift"
        case controlOption = "Ctrl + Option"
        case optionShift = "Option + Shift"

        var flags: NSEvent.ModifierFlags {
            switch self {
            case .controlShift: return [.control, .shift]
            case .controlOption: return [.control, .option]
            case .optionShift: return [.option, .shift]
            }
        }
        var symbols: String {
            switch self {
            case .controlShift: return "⌃⇧"
            case .controlOption: return "⌃⌥"
            case .optionShift: return "⌥⇧"
            }
        }
    }

    // Physical positions on the macOS US keyboard. Option can change the
    // character in the event, so match key codes rather than generated text.
    static let keys: [String: UInt16] = [
        "Space": 49, "A": 0, "B": 11, "C": 8, "D": 2, "E": 14, "F": 3, "G": 5,
        "H": 4, "I": 34, "J": 38, "K": 40, "L": 37, "M": 46, "N": 45, "O": 31,
        "P": 35, "Q": 12, "R": 15, "S": 1, "T": 17, "U": 32, "V": 9, "W": 13,
        "X": 7, "Y": 16, "Z": 6
    ]
    static let relevant: NSEvent.ModifierFlags = [.control, .shift, .command, .option, .function]
    var pair = Pair.controlShift
    var key = ""
    var title: String { pair.rawValue + (key.isEmpty ? "" : " + " + key) }
    var hint: String { pair.symbols + key }

    func matches(_ event: NSEvent) -> Bool {
        !key.isEmpty && event.modifierFlags.intersection(Self.relevant) == pair.flags &&
            Self.keys[key] == event.keyCode
    }

    static func read(_ defaults: UserDefaults) -> Self {
        guard let data = defaults.data(forKey: KeyboardOptions.shortcut),
              let value = try? JSONDecoder().decode(Self.self, from: data),
              value.key.isEmpty || keys[value.key] != nil else { return Self() }
        return value
    }
}

struct TextMacro: Codable, Identifiable, Equatable {
    var id = UUID()
    var trigger = ""
    var body = ""
    var enabled = true
    var trailingSpace = true

    var valid: Bool {
        (2...Composer.limit).contains(trigger.utf8.count) &&
            trigger.utf8.allSatisfy { (65...90).contains($0) || (97...122).contains($0) } &&
            body.utf8.count <= 8192 && !body.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static func read(_ defaults: UserDefaults) -> [Self] {
        guard let data = defaults.data(forKey: KeyboardOptions.macros) else { return [] }
        return (try? JSONDecoder().decode([Self].self, from: data)) ?? []
    }

    static func enabledMap(_ defaults: UserDefaults) -> [String: Self] {
        if defaults.bool(forKey: KeyboardOptions.disableMacros) { return [:] }
        var map = [String: Self]()
        for item in read(defaults) where item.enabled && item.valid {
            map[item.trigger.lowercased()] = item
        }
        return map
    }

    func expanded(at now: Date = Date()) -> String {
        var text = body
        if body.contains("{{") {
            let parts = Calendar(identifier: .gregorian).dateComponents(in: .current, from: now)
            let date = String(format: "%02d/%02d/%04d", parts.day!, parts.month!, parts.year!)
            let time = String(format: "%02d:%02d", parts.hour!, parts.minute!)
            text = text.replacingOccurrences(of: "{{date}}", with: date)
                .replacingOccurrences(of: "{{time}}", with: time)
                .replacingOccurrences(of: "{{newline}}", with: "\n")
        }
        return text + (trailingSpace ? " " : "")
    }
}
