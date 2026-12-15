import Cocoa
import InputMethodKit

@objc(NhipKeyController)
final class NhipKeyController: IMKInputController {
    private let preferences = UserDefaults.standard
    private let session = InputSession()

    private var settings: Composer {
        Composer(layout: Layout(rawValue: preferences.string(forKey: "layout") ?? "") ?? .telex,
                 modern: preferences.bool(forKey: "modern"),
                 restore: !preferences.bool(forKey: "disableRestore"))
    }

    private func direct(_ client: IMKTextInput) -> Bool {
        guard let id = client.bundleIdentifier() else { return false }
        return (preferences.stringArray(forKey: "directApps") ?? []).contains(id)
    }

    override func handle(_ event: NSEvent!, client sender: Any!) -> Bool {
        guard let event, event.type == .keyDown, let input = client() else {
            return false
        }
        return session.handle(event, client: input, settings: settings, direct: direct(input))
    }

    override func commitComposition(_ sender: Any!) {
        session.commit(client())
    }

    override func deactivateServer(_ sender: Any!) {
        commitComposition(sender)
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
        if let app = client(), let id = app.bundleIdentifier() {
            let label = id.split(separator: ".").last.map(String.init) ?? id
            item("Gõ nguyên văn trong " + label, #selector(toggleDirect(_:)), direct(app))
        }
        return menu
    }

    @objc private func telex(_ sender: Any?) { preferences.set(Layout.telex.rawValue, forKey: "layout") }
    @objc private func vni(_ sender: Any?) { preferences.set(Layout.vni.rawValue, forKey: "layout") }
    @objc private func modern(_ sender: Any?) { preferences.set(!settings.modern, forKey: "modern") }
    @objc private func restore(_ sender: Any?) { preferences.set(settings.restore, forKey: "disableRestore") }

    @objc private func toggleDirect(_ sender: Any?) {
        guard let app = client(), let id = app.bundleIdentifier() else { return }
        var apps = Set(preferences.stringArray(forKey: "directApps") ?? [])
        if !apps.insert(id).inserted { apps.remove(id) }
        preferences.set(apps.sorted(), forKey: "directApps")
    }
}
