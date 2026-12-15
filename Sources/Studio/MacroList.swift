// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

struct MacroList: View {
    @ObservedObject var model: StudioModel

    private var filtered: [TextMacro] {
        model.macros.filter {
            model.query.isEmpty || $0.trigger.localizedCaseInsensitiveContains(model.query)
                || $0.body.localizedCaseInsensitiveContains(model.query)
        }
    }

    var body: some View {
        let enabled = !model.keyboard.bool(forKey: KeyboardOptions.disableMacros)
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Bật gõ tắt").font(.headline)
                    Text("Ở chế độ VI, gõ từ tắt rồi nhấn Space. Nhấn Esc trước Space để bỏ qua.")
                        .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                Toggle("Bật gõ tắt", isOn: Binding(get: { enabled }, set: {
                    model.keyboard.set(!$0, forKey: KeyboardOptions.disableMacros)
                    model.revision += 1
                    KeyboardOptions.notify(model.keyboard)
                })).labelsHidden().toggleStyle(.switch)
            }.padding(.vertical, 11).panel()
            HStack {
                TextField("Tìm từ tắt hoặc nội dung", text: $model.query).textFieldStyle(.roundedBorder)
                Button { model.editingMacro = TextMacro() } label: {
                    Label("Thêm mới", systemImage: "plus")
                }.buttonStyle(.borderedProminent).keyboardShortcut("n")
            }
            if filtered.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: model.macros.isEmpty ? "text.badge.plus" : "magnifyingglass")
                        .font(.system(size: 34)).foregroundStyle(.tint)
                    Text(model.macros.isEmpty ? "Viết một lần, dùng nhiều lần" : "Không tìm thấy từ tắt")
                        .font(.title3.bold())
                    if model.macros.isEmpty {
                        Text("Tạo lời chào, chữ ký hoặc mẫu ghi chú có ngày và giờ.").foregroundStyle(.secondary)
                        Button("Thử mẫu ghi chú") {
                            model.editingMacro = TextMacro(trigger: "ghc", body: "Ghi chú ngày {{date}} • {{time}}{{newline}}", trailingSpace: false)
                        }
                    } else {
                        Button("Xoá tìm kiếm") { model.query = "" }
                    }
                }.frame(maxWidth: .infinity, maxHeight: .infinity).panel()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(filtered) { item in
                            HStack(spacing: 12) {
                                Toggle("Bật " + item.trigger, isOn: Binding(get: { item.enabled }, set: {
                                    var edited = item
                                    edited.enabled = $0
                                    model.updateMacro(edited)
                                })).labelsHidden().toggleStyle(.checkbox)
                                Button { model.editingMacro = item } label: {
                                    HStack {
                                        Text(item.trigger).font(.body.monospaced().bold()).frame(width: 105, alignment: .leading)
                                        Image(systemName: "arrow.right").foregroundStyle(.secondary)
                                        Text(item.body).foregroundStyle(.secondary)
                                        Spacer()
                                        Image(systemName: "pencil").foregroundStyle(.secondary)
                                    }.lineLimit(1).contentShape(Rectangle())
                                }.buttonStyle(.plain).help("Sửa " + item.trigger)
                                Button { model.deleting = item } label: { Image(systemName: "trash") }
                                    .buttonStyle(.borderless).help("Xoá " + item.trigger)
                            }.padding(.vertical, 13)
                            Divider()
                        }
                    }
                }.panel()
            }
            MacroTransfer(model: model)
            Label("Mẫu chỉ lưu trên máy này. Tránh lưu mật khẩu hoặc thông tin nhạy cảm.", systemImage: "lock")
                .font(.callout).foregroundStyle(.secondary)
        }
        .sheet(item: $model.editingMacro) { item in
            MacroEditor(model: model, original: item)
        }
        .alert(item: $model.deleting) { item in
            Alert(title: Text("Xoá “\(item.trigger)”?"), message: Text("Bạn sẽ mất nội dung của mẫu này."),
                  primaryButton: .destructive(Text("Xoá")) { model.updateMacro(item, remove: true) },
                  secondaryButton: .cancel(Text("Huỷ")))
        }
    }
}

private final class MacroDraft: ObservableObject {
    @Published var value: TextMacro
    init(_ value: TextMacro) { self.value = value }
}

private struct MacroEditor: View {
    @ObservedObject var model: StudioModel
    @StateObject private var draft: MacroDraft
    private let isNew: Bool

    init(model: StudioModel, original: TextMacro) {
        self.model = model
        isNew = !model.macros.contains { $0.id == original.id }
        _draft = StateObject(wrappedValue: MacroDraft(original))
    }

    private var duplicate: Bool {
        model.macros.contains { $0.id != draft.value.id && $0.trigger.lowercased() == draft.value.trigger.lowercased() }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(isNew ? "Thêm từ gõ tắt" : "Sửa từ gõ tắt").font(.title2.bold())
            HStack {
                TextField("Từ tắt", text: $draft.value.trigger, prompt: Text("ghc"))
                    .textFieldStyle(.roundedBorder).frame(width: 154)
                Text(duplicate ? "Từ tắt này đã có trong danh sách." : "2–32 chữ cái A–Z. Dùng EN để nhập phím gốc.")
                    .font(.callout).foregroundColor(duplicate ? .red : .secondary)
            }
            let word = draft.value.trigger.lowercased()
            if model.previewComposer.exceptions.contains(word) || model.previewComposer.preferred.contains(word) {
                Text("Trùng từ trong từ điển. Macro được ưu tiên khi nhấn Space.").foregroundStyle(.orange)
            }
            HStack {
                Text("Nội dung").font(.headline)
                Spacer()
                Button("+ Ngày") { draft.value.body += "{{date}}" }
                Button("+ Giờ") { draft.value.body += "{{time}}" }
                Button("+ Xuống dòng") { draft.value.body += "{{newline}}" }
            }
            TextEditor(text: $draft.value.body).font(.body.monospaced())
                .scrollContentBackground(.hidden).frame(height: 110).padding(.vertical, 6).panel()
            Toggle("Thêm khoảng trắng sau nội dung", isOn: $draft.value.trailingSpace)
            HStack {
                Text("Xem trước").font(.headline)
                Spacer()
                Text("\(draft.value.body.utf8.count) / 8192 byte").font(.caption)
                    .foregroundColor(draft.value.body.utf8.count > 8192 ? .red : .secondary)
            }
            ScrollView {
                Text(verbatim: draft.value.body.isEmpty ? "…" : draft.value.expanded())
                    .frame(maxWidth: .infinity, alignment: .leading).textSelection(.enabled)
            }.frame(height: 72).padding(12).background(Color.teal.opacity(0.09), in: RoundedRectangle(cornerRadius: 10))
            HStack {
                Spacer()
                Button("Huỷ") { model.editingMacro = nil }.keyboardShortcut(.cancelAction)
                Button("Lưu") {
                    guard draft.value.valid, !duplicate else { return }
                    model.updateMacro(draft.value)
                    model.query = ""
                    model.editingMacro = nil
                }.buttonStyle(.borderedProminent).keyboardShortcut(.defaultAction)
                    .disabled(duplicate || !draft.value.valid)
            }
        }.padding(24).frame(width: 529)
    }
}
