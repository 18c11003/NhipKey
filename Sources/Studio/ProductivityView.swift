// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

struct ProductivityView: View {
    @ObservedObject var studio: StudioModel
    @ObservedObject var tools: ProductivityModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Picker("Tiện ích", selection: $tools.tab) {
                ForEach(ToolTab.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }.labelsHidden().pickerStyle(.segmented)
            if tools.tab != .context {
                HStack {
                    TextField(tools.tab == .symbols ? "Tìm bằng tiếng Việt, ví dụ trái tim, vui, mũi tên…" : "Tìm nội dung",
                              text: $tools.query).textFieldStyle(.roundedBorder)
                    if tools.tab == .snippets {
                        Button("Thêm mẫu") { tools.draft = Snippet() }.buttonStyle(.borderedProminent)
                    }
                }
            }
            switch tools.tab {
            case .symbols: symbols
            case .snippets: snippets
            case .clipboard: HistoryView(tools: tools, history: tools.history)
            case .context: ContextView(studio: studio)
            }
            HStack {
                if !tools.message.isEmpty {
                    Label(tools.message, systemImage: "info.circle").foregroundStyle(.secondary)
                }
                Spacer()
                Link("Gõ thử trên web ↗", destination: URL(string: "https://18c11003.github.io/NhipKey/")!)
            }.font(.callout)
        }
        .sheet(item: $tools.draft) { SnippetEditor(tools: tools, value: $0) }
        .alert(item: $tools.deleting) { item in
            Alert(title: Text("Xoá “" + item.title + "”?"),
                  primaryButton: .destructive(Text("Xoá")) { tools.save(item, remove: true) },
                  secondaryButton: .cancel(Text("Huỷ")))
        }
    }

    private var symbols: some View {
        let list = SymbolEntry.all.filter { tools.matches($0.glyph + " " + $0.keywords) }
        return VStack(alignment: .leading, spacing: 10) {
            Text("Chọn để sao chép, sau đó nhấn ⌘V để dán.").foregroundStyle(.secondary)
            ScrollView {
                if list.isEmpty { Text("Không tìm thấy ký hiệu.").padding() }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 54), spacing: 6)], spacing: 8) {
                    ForEach(list) { item in
                        Button { tools.copy(item.glyph) } label: {
                            Text(item.glyph).font(.system(size: 27)).frame(maxWidth: .infinity, minHeight: 48)
                                .background(Color.primary.opacity(0.045), in: RoundedRectangle(cornerRadius: 10))
                        }.buttonStyle(.plain).help(item.label).accessibilityLabel(item.label)
                    }
                }.padding(.vertical, 7)
            }.frame(maxWidth: .infinity).panel()
        }
    }

    private var snippets: some View {
        let list = tools.snippets.filter { tools.matches($0.title + " " + $0.body) }
        return VStack(alignment: .leading, spacing: 10) {
            Text("Chọn mẫu để sao chép. Mẫu lưu trên máy, tránh nhập thông tin nhạy cảm.").foregroundStyle(.secondary)
            ScrollView {
                if list.isEmpty { Text("Chưa có mẫu phù hợp.").padding() }
                LazyVStack(spacing: 0) {
                    ForEach(list) { entry in
                        HStack(spacing: 16) {
                            Button { tools.copy(entry.expanded()) } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(verbatim: entry.title).font(.headline)
                                    Text(verbatim: entry.expanded()).foregroundStyle(.secondary)
                                }.lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)
                                    .contentShape(Rectangle())
                            }.buttonStyle(.plain).help("Sao chép")
                            Button { tools.draft = entry } label: { Image(systemName: "pencil") }.help("Sửa mẫu")
                            Button { tools.deleting = entry } label: { Image(systemName: "trash") }.help("Xoá mẫu")
                        }.buttonStyle(.borderless).padding(.vertical, 11)
                        Divider()
                    }
                }
            }.frame(maxWidth: .infinity).panel()
        }
    }
}

private final class SnippetDraft: ObservableObject {
    @Published var item: Snippet
    init(_ item: Snippet) { self.item = item }
}

private struct SnippetEditor: View {
    @ObservedObject var tools: ProductivityModel
    @StateObject private var draft: SnippetDraft

    init(tools: ProductivityModel, value: Snippet) {
        self.tools = tools
        _draft = StateObject(wrappedValue: SnippetDraft(value))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Đoạn mẫu").font(.title2.bold())
            TextField("Tên mẫu (tối đa 80 ký tự)", text: $draft.item.title).textFieldStyle(.roundedBorder)
            HStack {
                Text("Văn bản hoặc mã nguồn").font(.headline)
                Spacer()
                Button("+ Ngày") { draft.item.body += "{{date}}" }
                Button("+ Giờ") { draft.item.body += "{{time}}" }
            }
            TextEditor(text: $draft.item.body).font(.body.monospaced())
                .scrollContentBackground(.hidden).autocorrectionDisabled().frame(height: 160).panel()
            HStack {
                Text("\(draft.item.body.utf8.count) / 8192 byte").foregroundStyle(.secondary)
                Spacer()
                Button("Huỷ") { tools.draft = nil }.keyboardShortcut(.cancelAction)
                Button("Lưu") { tools.save(draft.item); tools.draft = nil }
                    .keyboardShortcut(.defaultAction).disabled(!draft.item.valid)
            }
        }.padding(24).frame(width: 480)
    }
}

private struct HistoryView: View {
    @ObservedObject var tools: ProductivityModel
    @ObservedObject var history: ClipHistory
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Toggle("Ghi nhớ văn bản sao chép trong phiên này", isOn: Binding(get: { history.enabled }, set: {
                    history.setEnabled($0)
                    tools.query = ""
                    tools.message = ""
                })).toggleStyle(.switch)
                Spacer()
                Button("Xoá hết") { history.clear(); tools.query = ""; tools.message = "" }.disabled(history.items.isEmpty)
            }
            Text("Khi bật, Studio đọc văn bản mới từ clipboard mỗi giây, kể cả khi chạy nền. Giữ tối đa 20 mục trong RAM trong 15 phút. Tắt hoặc thoát Studio để xoá lịch sử.").fixedSize(horizontal: false, vertical: true)
            Label("Mật khẩu không được đánh dấu vẫn có thể bị lưu. Hãy tắt trước khi sao chép dữ liệu nhạy cảm.", systemImage: "exclamationmark.triangle")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            ScrollView {
                let list = history.items.filter { tools.matches($0.text) }
                if list.isEmpty {
                    Text(history.enabled ? "Chưa có nội dung phù hợp." : "Lịch sử đang tắt.")
                        .foregroundStyle(.secondary).padding(.top, 35)
                }
                LazyVStack(spacing: 0) {
                    ForEach(list) { clip in
                        HStack {
                            Button { tools.copy(clip.text) } label: {
                                Text(verbatim: clip.text).lineLimit(2).frame(maxWidth: .infinity, alignment: .leading)
                                    .contentShape(Rectangle())
                            }.buttonStyle(.plain).help("Sao chép lại")
                            Text(clip.date, style: .time).font(.caption).foregroundStyle(.secondary)
                            Button { history.remove(clip.id) } label: { Image(systemName: "trash") }
                                .buttonStyle(.borderless).help("Xoá mục")
                        }.padding(.vertical, 10)
                        Divider()
                    }
                }
            }.frame(maxWidth: .infinity).panel()
        }
    }
}

private struct ContextView: View {
    @ObservedObject var studio: StudioModel

    private func write(_ key: String, _ value: Any) {
        studio.keyboard.set(value, forKey: key)
        KeyboardOptions.notify(studio.keyboard)
        studio.refresh()
    }

    private func selector(_ group: AppContext, _ key: String, _ fallback: TypingMode) -> some View {
        HStack {
            Text(group.rawValue)
            Spacer()
            Picker(group.rawValue, selection: Binding(get: {
                TypingMode(rawValue: studio.keyboard.string(forKey: key) ?? "") ?? fallback
            }, set: { write(key, $0.rawValue) })) {
                ForEach(TypingMode.allCases) { Text($0.title).tag($0) }
            }.labelsHidden().frame(width: 195)
        }.padding(.vertical, 10)
    }

    var body: some View {
        let prefs = TypingPreferences(defaults: studio.keyboard)
        return VStack(alignment: .leading, spacing: 15) {
            Toggle("Tự chọn chế độ theo nhóm ứng dụng", isOn: Binding(get: { prefs.smartContext }, set: {
                write("smartContext", $0)
            })).toggleStyle(.switch).disabled(!prefs.remember)
            Text(prefs.remember ? "Cấu hình riêng trong Ứng dụng được ưu tiên. NhipKey nhận diện ứng dụng bằng mã định danh, không đọc trang web hay mã nguồn." : "Bật Ghi nhớ theo ứng dụng trong mục Ứng dụng để dùng Smart Context.")
                .fixedSize(horizontal: false, vertical: true).foregroundStyle(.secondary)
            VStack(spacing: 0) {
                selector(.browser, "browserMode", .smart)
                Divider()
                selector(.editor, "editorMode", .developer)
                Divider()
                HStack {
                    Text("Terminal độc lập")
                    Spacer()
                    Text("Mặc định EN · Tắt gõ tắt").foregroundStyle(.secondary)
                }.padding(.vertical, 12)
            }.panel().disabled(!prefs.smartContext || !prefs.remember)
            Text("Ví dụ").font(.headline)
            ForEach(["com.google.Chrome", "com.microsoft.VSCode", "dev.warp.Warp-Stable"], id: \.self) { id in
                HStack {
                    Text(id == "dev.warp.Warp-Stable" ? "Warp" : AppProfile.name(id))
                    Spacer()
                    Text(prefs.english(in: id) ? "EN" : "VI · " + prefs.mode(in: id).title)
                        .foregroundStyle(.secondary)
                }
            }
            HStack {
                Button("Cấu hình từng ứng dụng") { studio.page = .apps }
                Button("Terminal tích hợp VS Code…") { studio.page = .smartTyping }
            }
        }
    }
}
