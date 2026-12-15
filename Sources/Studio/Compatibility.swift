// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

struct CompatibilityView: View {
    @ObservedObject var model: StudioModel
    private let code = "com.microsoft.VSCode"
    private let apps = ["com.microsoft.VSCode", "com.microsoft.Word", TypingPreferences.spotlightID,
                        "com.google.Chrome", "com.apple.Terminal"]

    private func change(_ action: (TypingPreferences) -> Void) {
        model.keyboard.synchronize()
        action(TypingPreferences(defaults: model.keyboard))
        KeyboardOptions.notify(model.keyboard)
        model.refresh()
    }

    private func detail(_ id: String, _ prefs: TypingPreferences) -> String {
        if !prefs.guardComposition(in: id) { return "Kiểm tra cơ bản" }
        switch TextClient(id) {
        case .chromium: return "Kiểm tra vùng chữ khi sửa và chốt từ"
        case .word: return "Nhận cả dấu Unicode tổ hợp"
        case .spotlight: return "Làm mới khi mở lại ô tìm kiếm"
        case .standard: return "Kiểm tra vùng chữ và con trỏ"
        }
    }

    private func row(_ id: String, _ prefs: TypingPreferences) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(AppProfile.name(id)).font(.headline).lineLimit(1)
                Text(detail(id, prefs)).font(.callout).foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                change { $0.setEnglish(!prefs.english(in: id), in: id) }
            } label: {
                Text(prefs.english(in: id) ? "EN" : "VI").font(.body.monospaced().bold())
                    .frame(width: 30)
            }.disabled(!prefs.remember && !prefs.terminalMode(in: id))
                .help("Chuyển VI/EN cho " + AppProfile.name(id))
            Picker("Kiểm tra vùng chữ", selection: Binding(get: { prefs.guardOverride(in: id) },
                set: { value in change { $0.setGuardOverride(value, in: id) } })) {
                Text("Tự động").tag(Bool?.none)
                Text("Tăng cường").tag(Optional(true))
                Text("Cơ bản").tag(Optional(false))
            }.labelsHidden().frame(width: 132)
            Button { model.profile = AppProfile(id, prefs) } label: {
                Image(systemName: "ellipsis.circle")
            }.buttonStyle(.plain).disabled(!prefs.remember).help("Tuỳ chỉnh ứng dụng")
        }.frame(height: 51)
    }

    var body: some View {
        let prefs = TypingPreferences(defaults: model.keyboard)
        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Label("Terminal Mode · VS Code", systemImage: "terminal.fill").font(.headline)
                    Spacer()
                    Toggle("Terminal Mode", isOn: Binding(get: { prefs.terminalMode(in: code) },
                        set: { on in change { $0.setTerminalMode(on, in: code) } }))
                        .labelsHidden().toggleStyle(.switch)
                }
                Text("Bật thủ công để bắt đầu ở EN và chặn macro trong toàn bộ VS Code. Chọn VI để gõ có dấu. Tắt khi trở về editor để dùng lại ngôn ngữ trước đó.")
                    .font(.callout).fixedSize(horizontal: false, vertical: true)
            }.padding(16).background(Color.teal.opacity(0.11), in: RoundedRectangle(cornerRadius: 13))
            VStack(spacing: 0) {
                ForEach(apps, id: \.self) { id in
                    if id != apps.first { Divider() }
                    row(id, prefs)
                }
            }.panel()
            HStack {
                Button("Kiểm tra lại") { model.refresh() }
                Spacer()
                Button("Đặt lại kiểm tra vùng chữ") {
                    change { prefs in
                        for id in apps { prefs.setGuardOverride(nil, in: id) }
                    }
                }.disabled(apps.allSatisfy { prefs.guardOverride(in: $0) == nil })
            }
            Text(prefs.remember ? "Tự động dùng thiết lập đề xuất. Chọn Cơ bản nếu ứng dụng phản hồi chậm. EN giữ nguyên phím gốc." :
                 "Bật Ghi nhớ theo ứng dụng để đổi VI/EN riêng từng nơi. Terminal Mode vẫn có lựa chọn VI/EN riêng.")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }.sheet(item: $model.profile) { ProfileEditor(profile: $0, model: model) }
    }
}
