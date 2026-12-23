// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI
import UniformTypeIdentifiers

final class AppProfile: ObservableObject, Identifiable {
    let id: String
    @Published var english: Bool
    @Published var layout: Layout?
    @Published var mode: TypingMode?
    @Published var macros: Bool
    @Published var guarded: Bool
    @Published var inline: Bool

    init(_ id: String, _ prefs: TypingPreferences) {
        self.id = id
        english = prefs.baseEnglish(in: id)
        layout = prefs.layoutOverride(id)
        mode = prefs.modeOverride(id)
        macros = prefs.allowsMacros(in: id)
        guarded = prefs.guardComposition(in: id)
        inline = prefs.inlineChoice(id)
    }

    static func name(_ id: String) -> String {
        if TextClient(id) == .spotlight { return "Spotlight" }
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) {
            return url.deletingPathExtension().lastPathComponent
        }
        return ["com.google.Chrome": "Google Chrome", "com.microsoft.Word": "Microsoft Word",
                "com.microsoft.VSCode": "Visual Studio Code", "com.apple.TextEdit": "TextEdit"][id] ?? id
    }
}

struct AppProfiles: View {
    @ObservedObject var model: StudioModel
    private let common: Set<String> = ["com.google.Chrome", "com.microsoft.Word", "com.microsoft.VSCode",
                                       "com.apple.TextEdit", "com.apple.Safari", TypingPreferences.spotlightID]

    var body: some View {
        let prefs = TypingPreferences(defaults: model.keyboard)
        let configured = prefs.configuredApps
        let ids = common.union(configured).sorted { AppProfile.name($0) < AppProfile.name($1) }
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Toggle("Ghi nhớ theo ứng dụng", isOn: Binding(get: { prefs.remember }, set: { enabled in
                    model.keyboard.set(!enabled, forKey: "disableAppMemory")
                    model.refresh()
                    KeyboardOptions.notify(model.keyboard)
                })).toggleStyle(.switch)
                Spacer()
                Button { chooseApp() } label: { Label("Thêm ứng dụng…", systemImage: "plus") }
                    .buttonStyle(.borderedProminent).disabled(!prefs.remember)
            }
            Text(prefs.remember ? "Chọn một ứng dụng để chỉnh bộ gõ. Dấu chấm xanh cho biết đã lưu cấu hình."
                 : "Ngôn ngữ, kiểu gõ và chế độ đang dùng chung. Tuỳ chọn macro và kiểm tra con trỏ vẫn có hiệu lực.")
                .foregroundStyle(.secondary).font(.callout).fixedSize(horizontal: false, vertical: true)
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(ids, id: \.self) { id in
                        Button { model.profile = AppProfile(id, prefs) } label: {
                            HStack(spacing: 12) {
                                if let app = NSWorkspace.shared.urlForApplication(withBundleIdentifier: id) {
                                    Image(nsImage: NSWorkspace.shared.icon(forFile: app.path)).resizable().frame(width: 33, height: 33)
                                } else {
                                    Image(systemName: "app.dashed").font(.title).foregroundStyle(.secondary).frame(width: 33)
                                }
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(AppProfile.name(id)).font(.headline).lineLimit(1)
                                        if configured.contains(id) { Circle().fill(.teal).frame(width: 6, height: 6) }
                                    }
                                    Text(prefs.composer(in: id).layout.rawValue + "  ·  " + prefs.mode(in: id).title)
                                        .font(.callout).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text((prefs.terminalMode(in: id) ? "> " : "") + (prefs.english(in: id) ? "EN" : "VI")).font(.body.monospaced().bold())
                                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                            }.padding(.vertical, 11).contentShape(Rectangle())
                        }.buttonStyle(.plain).disabled(!prefs.remember).help(id)
                        Divider()
                    }
                }
            }.panel()
        }.sheet(item: $model.profile) { profile in ProfileEditor(profile: profile, model: model) }
    }

    private func chooseApp() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.applicationBundle]
        panel.directoryURL = URL(fileURLWithPath: "/Applications")
        guard panel.runModal() == .OK, let url = panel.url else { return }
        guard let id = Bundle(url: url)?.bundleIdentifier, !id.isEmpty, id != InputInstaller.identifier else {
            model.feedback = "Hãy chọn một ứng dụng macOS có mã định danh."
            return
        }
        model.profile = AppProfile(id, TypingPreferences(defaults: model.keyboard))
    }
}

struct ProfileEditor: View {
    @ObservedObject var profile: AppProfile
    @ObservedObject var model: StudioModel
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(AppProfile.name(profile.id)).font(.title2.bold()).lineLimit(1)
            Text(profile.id).foregroundStyle(.secondary).font(.callout)
            if TypingPreferences(defaults: model.keyboard).terminalMode(in: profile.id) {
                Text("Đang dùng Terminal Mode. Ngôn ngữ và gõ tắt bên dưới áp dụng khi tắt chế độ này.")
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Form {
                Picker("Ngôn ngữ", selection: $profile.english) {
                    Text("Tiếng Việt").tag(false)
                    Text("Tiếng Anh").tag(true)
                }.pickerStyle(.segmented)
                Picker("Kiểu gõ", selection: $profile.layout) {
                    Text("Theo mặc định").tag(Layout?.none)
                    ForEach(Layout.allCases, id: \.self) { Text($0.rawValue).tag(Optional($0)) }
                }
                Picker("Chế độ", selection: $profile.mode) {
                    Text("Tự động · " + TypingPreferences(defaults: model.keyboard).automaticMode(in: profile.id).title).tag(TypingMode?.none)
                    ForEach(TypingMode.allCases) { Text($0.title).tag(Optional($0)) }
                }
            }.padding(.vertical, 6)
            Toggle("Cho phép gõ tắt khi bật VI", isOn: $profile.macros)
                .disabled(TypingPreferences(defaults: model.keyboard).isTerminal(profile.id) || profile.id == KeyboardOptions.studioID)
            if TypingPreferences.canUseInline(profile.id) {
                Toggle("Gõ không gạch dưới", isOn: $profile.inline)
                Text("Cần bật trong Smart Typing. Tắt riêng ở đây nếu ứng dụng tự hoàn tất từ hoặc xử lý sai khi sửa dấu.")
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Toggle("Kiểm tra con trỏ khi đang gõ", isOn: $profile.guarded)
            Text("Bật nếu ứng dụng hay tự chốt từ hoặc đổi vùng chọn. Tắt nếu thấy trễ khi gõ nhanh.")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            HStack {
                Button("Đặt lại ứng dụng") { apply(reset: true) }
                Spacer()
                Button("Huỷ") { model.profile = nil }.keyboardShortcut(.cancelAction)
                Button("Lưu") { apply(reset: false) }.buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
            }
        }.padding(24).frame(width: 455)
    }

    private func apply(reset: Bool) {
        let prefs = TypingPreferences(defaults: model.keyboard)
        if reset { prefs.resetProfile(profile.id) }
        else {
            prefs.saveProfile(profile.id, english: profile.english, layout: profile.layout, mode: profile.mode,
                              macros: profile.macros, guarded: profile.guarded, inline: profile.inline)
        }
        model.profile = nil
        model.refresh()
        KeyboardOptions.notify(model.keyboard)
    }
}
