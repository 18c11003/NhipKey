// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI
import Carbon

extension InputInstaller {
    static let studioURL = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Applications/NhipKey Studio.app")
    static var inPlace: Bool { Bundle.main.bundleURL.standardizedFileURL.path == studioURL.path }
    static var selected: Bool {
        guard let source else { return false }
        return flag(kTISPropertyInputSourceIsSelected, on: source)
    }

    static func copyStudio(from source: URL, to destination: URL, version: ReleaseVersion) throws {
        let files = FileManager.default
        let folder = destination.deletingLastPathComponent()
        try files.createDirectory(at: folder, withIntermediateDirectories: true)
        let work = try files.url(for: .itemReplacementDirectory, in: .userDomainMask,
                                 appropriateFor: folder, create: true)
        defer { try? files.removeItem(at: work) }
        let staged = work.appendingPathComponent("NhipKey Studio.app")
        try files.copyItem(at: source, to: staged)
        let package = UpdatePackage(version: version, preview: true)
        try package.validate(staged, id: KeyboardOptions.studioID, executable: "NhipKeyStudio", target: true)
        try package.validate(staged.appendingPathComponent("Contents/Helpers/NhipKey.app"),
                             id: identifier, executable: "NhipKey", target: true)
        // Never overwrite an existing Studio, including a newer installation.
        try files.moveItem(at: staged, to: destination)
    }

    var matchesStudio: Bool {
        let plist = destination.appendingPathComponent("Contents/Info.plist")
        guard let data = try? Data(contentsOf: plist),
              let info = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any],
              info["CFBundleIdentifier"] as? String == Self.identifier,
              let version = info["CFBundleShortVersionString"] as? String else { return false }
        return version == Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
    }
}

struct SetupView: View {
    @ObservedObject var model: StudioModel
    private let editor = "com.apple.TextEdit"

    private func step(_ number: Int, _ title: String, _ detail: String, done: Bool,
                      button: String, action: @escaping () -> Void) -> some View {
        HStack(spacing: 13) {
            Image(systemName: done ? "checkmark.circle.fill" : "\(number).circle")
                .font(.title).foregroundStyle(done ? Color.teal : Color.secondary)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(detail).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            if !done { Button(button, action: action).buttonStyle(.borderedProminent) }
        }.frame(minHeight: 64)
    }

    private func placeStudio() {
        let destination = InputInstaller.studioURL
        if FileManager.default.fileExists(atPath: destination.path) {
            NSWorkspace.shared.activateFileViewerSelecting([destination])
            model.feedback = "Đã có Studio ở đây. Mở bản đó và chọn Cập nhật để giữ lại bản sao lưu."
            return
        }
        do {
            guard let text = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
                  let version = ReleaseVersion(text) else { throw InputInstaller.Failure("Không đọc được phiên bản.") }
            try InputInstaller.copyStudio(from: Bundle.main.bundleURL, to: destination, version: version)
            NSWorkspace.shared.activateFileViewerSelecting([destination])
            model.feedback = "Đã chép Studio. Thoát bản đang chạy rồi mở bản vừa chọn trong Finder."
        } catch { model.feedback = error.localizedDescription }
    }

    private func chooseSource() {
        if !model.currentInput {
            model.perform { try InputInstaller().install() }
        } else if let source = InputInstaller.source {
            if !InputInstaller.enabled { TISEnableInputSource(source) }
            if !InputInstaller.enabled || TISSelectInputSource(source) != noErr {
                model.keyboardSettings()
            }
            model.refresh()
        } else { model.keyboardSettings() }
    }

    var body: some View {
        let prefs = TypingPreferences(defaults: model.keyboard)
        let vietnamese = !prefs.english(in: editor)
        let layout = prefs.composer(in: editor).layout
        let keys = layout == .telex ? "tieengs Vieetj" : "tie61ng Vie65t"
        let ready = model.currentInput && model.selected
        return VStack(alignment: .leading, spacing: 17) {
            HStack {
                VStack(alignment: .leading, spacing: 7) {
                    Text("Câu tiếng Việt đầu tiên").font(.headline).foregroundStyle(.white.opacity(0.78))
                    Text("\(keys)  →  tiếng Việt").font(.system(size: 24, weight: .medium, design: .rounded))
                }
                Spacer()
                Image(systemName: "keyboard").font(.system(size: 38)).opacity(0.8)
            }.foregroundStyle(.white).padding(21)
                .background(LinearGradient(colors: [Color(red: 0.02, green: 0.24, blue: 0.24), .teal],
                                           startPoint: .leading, endPoint: .trailing), in: RoundedRectangle(cornerRadius: 16))
            VStack(spacing: 4) {
                step(1, "NhipKey Studio", InputInstaller.inPlace ? "Đã mở từ ~/Applications." :
                        "Chép vào ~/Applications để dùng trình cập nhật.", done: InputInstaller.inPlace,
                     button: "Đặt vào Applications", action: placeStudio)
                Divider()
                step(2, "Nguồn nhập macOS", ready ? "Đã chọn NhipKey. Tạm tắt các bộ gõ khác." :
                        (model.currentInput ? "Chọn NhipKey trong menu nguồn nhập." : "Cài bộ gõ cho tài khoản này."),
                     done: ready, button: model.currentInput ? "Chọn NhipKey" : "Cài bộ gõ", action: chooseSource)
                Divider()
                step(3, "TextEdit  ·  " + layout.rawValue, vietnamese ? "Đã đặt VI. Mở tài liệu mới và thử câu ở trên." :
                        (prefs.remember ? "TextEdit đang dùng EN." : "EN đang dùng chung cho mọi ứng dụng."),
                     done: vietnamese, button: prefs.remember ? "Bật VI" : "Bật VI chung") {
                    prefs.setEnglish(false, in: editor)
                    KeyboardOptions.notify(model.keyboard)
                    model.refresh()
                }
            }.panel()
            HStack {
                Button("Kiểm tra lại") { model.refresh() }
                Button("Mở Bàn phím…") { model.keyboardSettings() }
                Spacer()
                Button("Gõ thử") { model.layout = layout; model.page = .preview }
                Button("Mở TextEdit") {
                    if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: editor) {
                        NSWorkspace.shared.openApplication(at: url, configuration: .init())
                    }
                }.buttonStyle(.borderedProminent).disabled(!ready || !vietnamese)
            }
            Text("Chưa thấy NhipKey? Trong Bàn phím → Nhập văn bản → Sửa, bấm + rồi tìm NhipKey. Nếu vừa cập nhật, hãy đăng xuất và đăng nhập lại.")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }.onAppear { model.refresh() }
        .onReceive(DistributedNotificationCenter.default().publisher(
            for: Notification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String))) { _ in model.refresh() }
    }
}
