// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Cocoa
import InputMethodKit

@objc(NhipKeyController)
final class NhipKeyController: IMKInputController {
    private let preferences = UserDefaults.standard
    private let session = InputSession()

    // bundleIdentifier() crosses the IMK client boundary. Resolve it once
    // per active client, never on the hot path for every keystroke.
    private var appID: String?

    override func activateServer(_ sender: Any!) {
        super.activateServer(sender)
        appID = client()?.bundleIdentifier()
    }

    private var settings: Composer {
        Composer(layout: Layout(rawValue: preferences.string(forKey: "layout") ?? "") ?? .telex,
                 modern: preferences.bool(forKey: "modern"),
                 restore: !preferences.bool(forKey: "disableRestore"))
    }

    private var direct: Bool {
        guard let id = appID else { return false }
        return (preferences.stringArray(forKey: "directApps") ?? []).contains(id)
    }

    override func handle(_ event: NSEvent!, client sender: Any!) -> Bool {
        guard let event, event.type == .keyDown, let input = client() else {
            return false
        }
        if appID == nil { appID = input.bundleIdentifier() }
        return session.handle(event, client: input, settings: settings, direct: direct)
    }

    override func commitComposition(_ sender: Any!) {
        session.commit(client())
    }

    override func deactivateServer(_ sender: Any!) {
        commitComposition(sender)
        appID = nil
        super.deactivateServer(sender)
    }

    override func menu() -> NSMenu! {
        let menu = NSMenu()
        let options = settings
        func item(_ title: String, _ action: Selector, _ selected: Bool) {
            let entry = NSMenuItem(title: title, action: action, keyEquivalent: "")
            entry.state = selected ? .on : .off
            entry.target = self
            menu.addItem(entry)
        }
        item("Telex", #selector(telex(_:)), options.layout == .telex)
        item("VNI", #selector(vni(_:)), options.layout == .vni)
        menu.addItem(.separator())
        item("Đặt dấu kiểu mới · hoà, thuỷ", #selector(modern(_:)), options.modern)
        item("Khôi phục từ sai cấu trúc", #selector(restore(_:)), options.restore)
        if let id = appID {
            let label = id.split(separator: ".").last.map(String.init) ?? id
            item("Gõ nguyên văn trong " + label, #selector(toggleDirect(_:)), direct)
        }
        menu.addItem(.separator())
        item("Bản quyền và giấy phép GPLv3…", #selector(license(_:)), false)
        return menu
    }

    @objc private func license(_ sender: Any?) {
        if let url = Bundle.main.url(forResource: "NOTICE", withExtension: "txt") {
            NSWorkspace.shared.open(url)
        }
    }

    @objc private func telex(_ sender: Any?) { preferences.set(Layout.telex.rawValue, forKey: "layout") }
    @objc private func vni(_ sender: Any?) { preferences.set(Layout.vni.rawValue, forKey: "layout") }
    @objc private func modern(_ sender: Any?) { preferences.set(!settings.modern, forKey: "modern") }
    @objc private func restore(_ sender: Any?) { preferences.set(settings.restore, forKey: "disableRestore") }

    @objc private func toggleDirect(_ sender: Any?) {
        guard let id = appID else { return }
        var apps = Set(preferences.stringArray(forKey: "directApps") ?? [])
        if !apps.insert(id).inserted { apps.remove(id) }
        preferences.set(apps.sorted(), forKey: "directApps")
    }
}
