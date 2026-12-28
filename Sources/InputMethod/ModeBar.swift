// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import AppKit
import Carbon

/// The status menu and the macOS input menu use the same preferences and actions.
final class ModeBar: NSObject, NSMenuDelegate {
    static let shared = ModeBar()
    private(set) var preferences = TypingPreferences()
    private weak var active: NhipKeyController?
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let detector = TerminalFocus()
    private lazy var indicator = ModeIndicator()
    private var frontID: String?
    private var selected = false
    private var menuID: String?
    private var suggestions = RuleSuggestions()

    func suggest(_ word: String, in id: String) {
        guard UserDefaults.standard.bool(forKey: PersonalLexicon.learning),
              !IsSecureEventInputEnabled(), !preferences.terminalMode(in: id),
              AppContext.identify(id) != .terminal, TextClient(id) != .spotlight else { return }
        suggestions.record(word, in: id)
    }

    @objc private func dismissRule(_ item: NSMenuItem) {
        guard let id = menuID, let word = item.representedObject as? String else { return }
        suggestions.dismiss(word, in: id, mute: item.tag == 1)
    }

    @objc private func acceptRule(_ item: NSMenuItem) {
        guard let id = menuID, let word = item.representedObject as? String,
              suggestions.candidate(in: id) == word, !IsSecureEventInputEnabled(),
              UserDefaults.standard.bool(forKey: PersonalLexicon.learning) else { return }
        let defaults = UserDefaults.standard
        var apps = defaults.dictionary(forKey: PersonalLexicon.key) as? [String: [String: Bool]] ?? [:]
        apps[id, default: [:]][word] = false
        defaults.set(apps, forKey: PersonalLexicon.key)
        suggestions = RuleSuggestions()
        KeyboardOptions.notify(defaults)
    }

    private override init() {
        super.init()
        detector.changed = { [weak self] detected in self?.updateTerminal(detected) }
        let menu = NSMenu()
        menu.delegate = self
        item.menu = menu
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(frontChanged(_:)),
            name: NSWorkspace.didActivateApplicationNotification, object: nil)
        let changed = Notification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String)
        DistributedNotificationCenter.default().addObserver(self, selector: #selector(sourceChanged(_:)),
                                                            name: changed, object: nil)
        DistributedNotificationCenter.default().addObserver(self, selector: #selector(reload(_:)),
            name: KeyboardOptions.changed, object: nil, suspensionBehavior: .deliverImmediately)
        frontChanged()
        sourceChanged()
    }

    @objc private func reload(_ notification: Notification) {
        UserDefaults.standard.synchronize()
        suggestions = RuleSuggestions()
        let wasAutomatic = preferences.autoTerminal
        preferences = TypingPreferences()
        if preferences.autoTerminal && !wasAutomatic {
            _ = TerminalFocus.authorized(for: "com.microsoft.VSCode", prompt: true)
        }
        detector.follow(nil)
        refresh()
    }

    @objc private func sourceChanged(_ notification: Notification? = nil) {
        guard let source = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue(),
              let value = TISGetInputSourceProperty(source, kTISPropertyBundleID) else {
            selected = false
            refresh()
            return
        }
        selected = Unmanaged<CFString>.fromOpaque(value).takeUnretainedValue() as String == Bundle.main.bundleIdentifier
        refresh()
    }

    @objc private func frontChanged(_ notification: Notification? = nil) {
        let id = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        if id != Bundle.main.bundleIdentifier {
            if frontID != id { indicator.hide() }
            frontID = id
        }
        refresh()
    }

    func activate(_ controller: NhipKeyController) {
        active = controller
        if let id = controller.appID { frontID = id }
        selected = true
        refresh()
    }

    func deactivate(_ controller: NhipKeyController) {
        if active === controller { active = nil }
    }

    private func updateTerminal(_ detected: TypingPreferences.Focus) {
        let oldApp = preferences.focusApp, oldZone = preferences.focus
        let wasEnglish = preferences.english(in: frontID)
        preferences.detectFocus(detected, in: frontID)
        guard oldApp != preferences.focusApp || oldZone != preferences.focus else { return }
        if !preferences.manualTerminal(in: frontID), active?.appID == frontID {
            active?.discardContext()
            if wasEnglish != preferences.english(in: frontID) { showMode(in: frontID) }
        }
        refreshLabel()
    }

    private func showMode(in id: String?) {
        guard selected, preferences.showIndicator, let id, id == frontID else { return }
        let client = active?.appID == id ? active?.client() : nil
        indicator.show(english: preferences.english(in: id), client: client)
    }

    private func refresh() {
        let app = NSWorkspace.shared.frontmostApplication
        let watch = selected && preferences.observes(frontID) && app?.bundleIdentifier == frontID &&
            TypingPreferences.codeApps.contains(frontID ?? "") && !preferences.manualTerminal(in: frontID)
        detector.follow(watch ? app?.processIdentifier : nil)
        refreshLabel()
    }

    private func refreshLabel() {
        let english = preferences.english(in: frontID)
        let label = selected ? (english ? "EN" : "VI") : "–"
        let terminal = selected && preferences.terminalMode(in: frontID)
        item.button?.title = terminal ? "> " + label : (preferences.focus == .search ? "⌕ " : preferences.focus == .chat ? "✳ " : "") + label
        item.button?.font = .monospacedSystemFont(ofSize: 13, weight: .semibold)
        item.button?.setAccessibilityLabel((terminal ? "NhipKey Terminal " : "NhipKey ") + label)
        let layout = preferences.composer(in: frontID).layout.rawValue + " · " + preferences.mode(in: frontID).title
        item.button?.toolTip = selected ? (english ? "NhipKey · Tiếng Anh" : "NhipKey · " + layout)
                                        : "Chọn NhipKey để gõ tiếng Việt"
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        frontChanged()
        sourceChanged()
        menuID = frontID
        menu.removeAllItems()
        if !selected {
            menu.addItem(withTitle: "Chọn NhipKey", action: #selector(selectSource), keyEquivalent: "").target = self
            menu.addItem(withTitle: "Cài đặt NhipKey…", action: #selector(openSettings(_:)), keyEquivalent: "").target = self
            return
        }
        let app = NSWorkspace.shared.frontmostApplication?.localizedName
        let name = preferences.remember ? (app ?? "Ứng dụng hiện tại") : "Tất cả ứng dụng"
        let header = "NhipKey · " + name
        if #available(macOS 14.0, *) {
            menu.addItem(.sectionHeader(title: header))
        } else {
            menu.addItem(withTitle: header, action: nil, keyEquivalent: "").isEnabled = false
        }
        if let id = menuID, let word = suggestions.candidate(in: id),
           !IsSecureEventInputEnabled(), !preferences.terminalMode(in: id) {
            let rule = menu.addItem(withTitle: "Luôn giữ “" + word + "” trong " + (app ?? id),
                                    action: #selector(acceptRule(_:)), keyEquivalent: "")
            rule.representedObject = word
            rule.target = self
            for (index, title) in ["Bỏ qua đề xuất", "Tạm ngừng gợi ý từ này"].enumerated() {
                let action = menu.addItem(withTitle: title, action: #selector(dismissRule(_:)), keyEquivalent: "")
                action.target = self
                action.representedObject = word
                action.tag = index
            }
        }
        populate(menu, for: menuID, target: self)
    }

    func populate(_ menu: NSMenu, for id: String?, target: AnyObject) {
        let english = preferences.english(in: id)
        let composer = preferences.composer(in: id)
        func add(_ title: String, _ action: Selector, checked: Bool = false) {
            let entry = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
            entry.target = target
            entry.state = checked ? .on : .off
        }
        let hint = preferences.shortcutEnabled ? "    " + preferences.shortcut.hint : ""
        add((english ? "Bật tiếng Việt" : "Tắt tiếng Việt") + hint, #selector(language(_:)))
        menu.addItem(.separator())
        if let id, TypingPreferences.codeApps.contains(id) {
            add("Terminal Mode thủ công · toàn bộ ứng dụng", #selector(terminal(_:)),
                checked: preferences.manualTerminal(in: id))
            if preferences.observes(id) && !preferences.manualTerminal(in: id) {
                if TerminalFocus.authorized(for: id) {
                    menu.addItem(withTitle: "Tự nhận diện terminal đang bật", action: nil, keyEquivalent: "").isEnabled = false
                } else {
                    add("Cho phép NhipKey nhận diện terminal…", #selector(allowTerminal(_:)))
                }
            }
            menu.addItem(.separator())
        }
        add("Telex", #selector(telex(_:)), checked: composer.layout == .telex)
        add("VNI", #selector(vni(_:)), checked: composer.layout == .vni)
        menu.addItem(.separator())
        add(TypingMode.vietnamese.title, #selector(vietnamese(_:)), checked: composer.mode == .vietnamese)
        add(TypingMode.smart.title, #selector(smart(_:)), checked: composer.mode == .smart)
        add(TypingMode.developer.title, #selector(developer(_:)), checked: composer.mode == .developer)
        menu.addItem(.separator())
        add("Giữ Fn để gõ tiếng Anh", #selector(holdFn(_:)), checked: preferences.holdFn)
        add("Ghi nhớ theo ứng dụng", #selector(memory(_:)), checked: preferences.remember)
        add("Phím tắt " + preferences.shortcut.title, #selector(shortcut(_:)), checked: preferences.shortcutEnabled)
        add("Đặt dấu kiểu mới · hoà, thuỷ", #selector(modern(_:)), checked: composer.modern)
        add("Khôi phục từ sai cấu trúc", #selector(restore(_:)), checked: composer.restore)
        menu.addItem(.separator())
        add("Cài đặt NhipKey…", #selector(settings(_:)))
        add("Bản quyền và giấy phép GPLv3…", #selector(license(_:)))
    }

    @objc private func settings(_ sender: Any?) { openSettings(sender) }

    @objc func openSettings(_ sender: Any?) {
        active?.finishWord()
        let workspace = NSWorkspace.shared
        let standard = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications/NhipKey Studio.app")
        let url = Bundle(url: standard)?.bundleIdentifier == KeyboardOptions.studioID
            ? standard : workspace.urlForApplication(withBundleIdentifier: KeyboardOptions.studioID)
        guard let url else { NSSound.beep(); return }
        workspace.openApplication(at: url, configuration: .init()) { app, _ in
            guard app != nil else { return }
            DistributedNotificationCenter.default().postNotificationName(KeyboardOptions.showSettings,
                object: nil, userInfo: nil, deliverImmediately: true)
        }
    }

    @objc private func selectSource() {
        guard let id = Bundle.main.bundleIdentifier else { return }
        let filter = [kTISPropertyBundleID as String: id] as CFDictionary
        let sources = TISCreateInputSourceList(filter, false)?.takeRetainedValue() as? [TISInputSource]
        if let source = sources?.first { TISSelectInputSource(source) }
        sourceChanged()
    }

    enum Action { case terminal, vietnamese, smart, developer, holdFn, language, telex, vni, memory, shortcut, modern, restore, license }

    func perform(_ action: Action, in id: String?) {
        if action == .license {
            if let url = Bundle.main.url(forResource: "NOTICE", withExtension: "txt") {
                NSWorkspace.shared.open(url)
            }
            return
        }
        active?.finishWord()
        switch action {
        case .terminal:
            if let id { preferences.setTerminalMode(!preferences.manualTerminal(in: id), in: id) }
        case .smart: preferences.setMode(.smart, in: id)
        case .developer: preferences.setMode(.developer, in: id)
        case .vietnamese: preferences.setMode(.vietnamese, in: id)
        case .holdFn: preferences.toggleHoldFn()
        case .language: preferences.setEnglish(!preferences.english(in: id), in: id)
        case .telex: preferences.setLayout(.telex, in: id)
        case .vni: preferences.setLayout(.vni, in: id)
        case .memory: preferences.toggleMemory(in: id)
        case .shortcut: preferences.toggleShortcut()
        case .modern: preferences.toggleModern()
        case .restore: preferences.toggleRestore()
        case .license: break
        }
        refresh()
        if action == .language || action == .terminal { showMode(in: id) }
    }

    func requestAccess(in id: String?) {
        guard preferences.observes(id), let id, TypingPreferences.codeApps.contains(id) else { return }
        _ = TerminalFocus.authorized(for: id, prompt: true)
        refresh()
    }

    @objc private func allowTerminal(_ sender: Any?) { requestAccess(in: menuID) }
    @objc private func terminal(_ sender: Any?) { perform(.terminal, in: menuID) }
    @objc private func smart(_ sender: Any?) { perform(.smart, in: menuID) }
    @objc private func developer(_ sender: Any?) { perform(.developer, in: menuID) }
    @objc private func vietnamese(_ sender: Any?) { perform(.vietnamese, in: menuID) }
    @objc private func holdFn(_ sender: Any?) { perform(.holdFn, in: menuID) }
    @objc private func language(_ sender: Any?) { perform(.language, in: menuID) }
    @objc private func telex(_ sender: Any?) { perform(.telex, in: menuID) }
    @objc private func vni(_ sender: Any?) { perform(.vni, in: menuID) }
    @objc private func memory(_ sender: Any?) { perform(.memory, in: menuID) }
    @objc private func shortcut(_ sender: Any?) { perform(.shortcut, in: menuID) }
    @objc private func modern(_ sender: Any?) { perform(.modern, in: menuID) }
    @objc private func restore(_ sender: Any?) { perform(.restore, in: menuID) }
    @objc private func license(_ sender: Any?) { perform(.license, in: menuID) }
}
