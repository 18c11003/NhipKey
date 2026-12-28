// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI
import UniformTypeIdentifiers

private final class ScopeDraft: ObservableObject {
    @Published var selected = "com.google.Chrome"
    @Published var word = ""
    @Published var vi = false
    @Published var incoming: PersonalLexicon?
    @Published var learning = false
}

struct WordScopes: View {
    @ObservedObject var model: StudioModel
    @StateObject private var draft = ScopeDraft()

    private var archive: PersonalLexicon {
        let apps = model.keyboard.dictionary(forKey: PersonalLexicon.key) as? [String: [String: Bool]] ?? [:]
        return PersonalLexicon(literal: Lexicon.words(model.savedLiteral),
                               vietnamese: Lexicon.words(model.savedVietnamese), apps: apps)
    }

    private var ids: [String] {
        var values = Set(archive.apps.keys)
        values.formUnion(["com.apple.Safari", "com.google.Chrome", "com.apple.TextEdit",
                          "com.microsoft.Word", "com.microsoft.VSCode", "com.apple.dt.Xcode", draft.selected])
        values.formUnion(TypingPreferences(defaults: model.keyboard).configuredApps)
        return values.sorted { AppProfile.name($0) < AppProfile.name($1) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Quy tắc theo ứng dụng", systemImage: "square.stack").font(.headline)
                Spacer()
                Button("Nhập JSON…") { read() }.disabled(model.dirtyRules)
                Button("Xuất JSON…") { write() }.disabled(model.dirtyRules)
            }
            HStack {
                Picker("Ứng dụng", selection: $draft.selected) {
                    ForEach(ids, id: \.self) { id in Text(AppProfile.name(id)).tag(id) }
                }.labelsHidden().frame(maxWidth: 180)
                TextField("Phím gốc", text: $draft.word)
                Picker("Ưu tiên", selection: $draft.vi) {
                    Text("Giữ nguyên").tag(false)
                    Text("Tiếng Việt").tag(true)
                }.labelsHidden().frame(width: 122)
                Button("Áp dụng") { change(draft.word.lowercased(), draft.vi); draft.word = "" }
                    .disabled(!PersonalLexicon.valid(draft.word.lowercased()))
            }
            if let entries = archive.apps[draft.selected], !entries.isEmpty {
                ForEach(entries.keys.sorted(), id: \.self) { key in
                    HStack {
                        Text(key).monospaced()
                        Spacer()
                        Text(entries[key] == true ? "Tiếng Việt" : "Giữ nguyên").foregroundStyle(.secondary)
                        Button { change(key, nil) } label: { Image(systemName: "minus.circle") }
                            .buttonStyle(.plain).help("Bỏ quy tắc " + key)
                    }
                }
            }
            Text("Quy tắc của ứng dụng được ưu tiên hơn hai danh sách chung. Để thêm ứng dụng khác, lưu hồ sơ ở mục Ứng dụng.")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            Divider()
            Toggle("Đề xuất giữ từ sau 3 lần hoàn tác", isOn: Binding(get: { draft.learning }, set: { value in
                draft.learning = value
                model.keyboard.set(value, forKey: PersonalLexicon.learning)
                KeyboardOptions.notify(model.keyboard)
            })).toggleStyle(.switch)
            Text("Trong Smart Bilingual với Telex, dùng ⌥ Esc ngay sau Space. Sau 3 lần khôi phục cùng từ tiếng Anh, mở menu VI/EN để xác nhận. Giữ tối đa 16 bộ đếm theo từ và ứng dụng trong RAM. Có thể bỏ qua hay tạm ngừng đề xuất ở menu VI/EN.")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .onAppear { draft.learning = model.keyboard.bool(forKey: PersonalLexicon.learning) }
        .alert("Thay từ điển cá nhân?", isPresented: Binding(get: { draft.incoming != nil }, set: { if !$0 { draft.incoming = nil } }),
               presenting: draft.incoming) { value in
            Button("Huỷ", role: .cancel) {}
            Button("Thay từ điển", role: .destructive) {
                model.draft = value.literal.sorted().joined(separator: "\n")
                model.vietnameseDraft = value.vietnamese.sorted().joined(separator: "\n")
                model.keyboard.set(value.apps, forKey: PersonalLexicon.key)
                model.keyboard.synchronize()
                model.saveRules()
                if let first = value.apps.keys.sorted().first { draft.selected = first }
            }
        } message: { value in
            Text("Thay cả hai danh sách chung và quy tắc riêng bằng \(value.literal.count + value.vietnamese.count) từ chung và \(value.apps.count) hồ sơ từ tệp JSON.")
        }
    }

    private func change(_ key: String, _ value: Bool?) {
        var updated = archive
        updated.apps[draft.selected, default: [:]][key] = value
        if updated.apps[draft.selected]?.isEmpty == true { updated.apps.removeValue(forKey: draft.selected) }
        model.keyboard.set(updated.apps, forKey: PersonalLexicon.key)
        KeyboardOptions.notify(model.keyboard)
        model.revision += 1
    }

    private func read() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let file = try FileHandle(forReadingFrom: url)
            defer { try? file.close() }
            draft.incoming = try PersonalLexicon.decode(file.read(upToCount: 1_048_577) ?? Data())
        } catch { model.feedback = "Tệp từ điển không hợp lệ, chứa quy tắc xung đột hoặc vượt quá 1 MiB." }
    }

    private func write() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "NhipKey-Words.json"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let value = archive
            try value.validate()
            let data = try JSONEncoder().encode(value)
            _ = try PersonalLexicon.decode(data)
            try data.write(to: url, options: .atomic)
        } catch { model.feedback = "Không thể xuất từ điển. Kiểm tra phím gốc A–Z, số 0–9 và giới hạn 32 phím mỗi từ." }
    }
}
