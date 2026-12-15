// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

@main
struct NhipKeyStudio: App {
    var body: some Scene {
        Window("NhipKey Studio", id: "studio") {
            StudioView()
        }
        .windowResizability(.contentSize)
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandGroup(after: .appInfo) {
                Button("Bản quyền và giấy phép GPLv3…") {
                    if let url = Bundle.main.url(forResource: "NOTICE", withExtension: "txt") {
                        NSWorkspace.shared.open(url)
                    }
                }
            }
        }
    }
}

private final class StudioModel: ObservableObject {
    @Published var mode = TypingMode.smart
    @Published var editingWords = false
    @Published var draft = ""
    @Published var input = Layout.telex.sample
    @Published var layout = Layout.telex
    @Published var modern = false
    @Published var restore = true
    @Published var copied = false
    @Published var installed = InputInstaller().installed
    @Published var enabled = InputInstaller.enabled
    @Published var confirmingRemoval = false
    @Published var message = ""
    @Published var showingResult = false

    func refresh() {
        installed = InputInstaller().installed
        enabled = InputInstaller.enabled
    }

    func keyboardSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.Keyboard-Settings.extension") {
            NSWorkspace.shared.open(url)
        }
    }

    func perform(_ task: () throws -> String) {
        do { message = try task() }
        catch { message = error.localizedDescription }
        refresh()
        showingResult = true
    }
}

struct StudioView: View {
    @StateObject private var model = StudioModel()
    @AppStorage(Lexicon.personalKey) private var personalWords = ""
    @FocusState private var editing: Bool
    private let ink = Color(red: 0.03, green: 0.23, blue: 0.22)
    private let accent = Color(red: 0.74, green: 0.24, blue: 0.12)
    private let paper = Color(red: 0.985, green: 0.977, blue: 0.945)

    private var output: String {
        Composer(layout: model.layout, modern: model.modern, restore: model.restore,
                 mode: model.mode, exceptions: Lexicon.words(personalWords)).text(model.input)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 19) {
            HStack(spacing: 12) {
                Image(nsImage: NSApplication.shared.applicationIconImage)
                    .resizable().frame(width: 54, height: 54)
                VStack(alignment: .leading, spacing: 2) {
                    Text("NhipKey").font(.system(size: 26, weight: .bold, design: .rounded))
                    Text("PHÒNG GÕ THỬ").font(.caption.bold()).tracking(1.8).foregroundColor(accent)
                }
                Spacer()
                Picker("Kiểu gõ", selection: $model.layout) {
                    ForEach(Layout.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .labelsHidden().pickerStyle(.segmented).frame(width: 166)
                .onChange(of: model.layout) { newValue in
                    if Layout.allCases.contains(where: { model.input == $0.sample }) { model.input = newValue.sample }
                    editing = true
                }
            }
            HStack(spacing: 14) {
                Picker("Chế độ thử", selection: $model.mode) {
                    ForEach(TypingMode.allCases) { Text($0.title).tag($0) }
                }.labelsHidden().pickerStyle(.segmented)
                Button("Từ điển cá nhân…") {
                    model.draft = personalWords
                    model.editingWords = true
                }
            }
            .sheet(isPresented: $model.editingWords) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Từ luôn giữ nguyên").font(.title2.bold())
                    Text("Nhập các từ bằng phím gốc, cách nhau bằng dấu phẩy hoặc xuống dòng. Ví dụ, thêm tên sản phẩm hay thuật ngữ riêng.").fixedSize(horizontal: false, vertical: true)
                    TextEditor(text: $model.draft).font(.body.monospaced()).padding(6)
                        .background(.white, in: RoundedRectangle(cornerRadius: 8))
                        .frame(height: 156)
                    Text("Áp dụng cho Smart Bilingual và Developer Mode khi quay lại ứng dụng. Danh sách chỉ lưu trên máy này.")
                        .font(.callout).foregroundColor(.secondary).fixedSize(horizontal: false, vertical: true)
                    HStack {
                        Text("\(Lexicon.words(model.draft).count) từ").font(.caption)
                        Spacer()
                        Button("Huỷ") { model.editingWords = false }.keyboardShortcut(.cancelAction)
                        Button("Lưu") {
                            personalWords = model.draft
                            model.editingWords = false
                        }.keyboardShortcut(.defaultAction).buttonStyle(.borderedProminent)
                    }
                }.padding(24).frame(width: 460).background(paper).foregroundColor(ink)
            }
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Phím gốc").font(.headline)
                    Text("·  Chọn ABC hoặc EN để thử").foregroundColor(.secondary)
                    Spacer()
                    Button("Ví dụ") {
                        switch model.mode {
                        case .vietnamese: model.input = model.layout.sample
                        case .smart: model.input = model.layout == .telex ? "Minhf ddax fix bug, banj review giups nhes!" : "Mi2nh d9a4 fix bug, ba5n review giu1p nhe1!"
                        case .developer: model.input = model.layout == .telex ? "git reset --soft HEAD  // suwra looxi POST" : "git reset --soft HEAD  // su7a3 lo64i POST"
                        }
                    }
                    Button("Xoá") { model.input = ""; editing = true }.disabled(model.input.isEmpty)
                }
                TextEditor(text: $model.input)
                    .font(.system(size: 17, design: .monospaced))
                    .scrollContentBackground(.hidden)
                    .focused($editing).padding(10).frame(height: 84)
                    .background(.white, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(ink.opacity(editing ? 0.6 : 0.15)))
                    .onChange(of: model.input) { _ in model.copied = false }
            }
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Tiếng Việt").font(.headline).foregroundColor(.white.opacity(0.8))
                    Spacer()
                    Button {
                        let board = NSPasteboard.general
                        board.clearContents()
                        model.copied = board.setString(output, forType: .string)
                    } label: {
                        Label(model.copied ? "Đã sao chép" : "Sao chép", systemImage: model.copied ? "checkmark" : "doc.on.doc")
                    }
                    .buttonStyle(.plain).disabled(model.input.isEmpty)
                }
                ScrollView {
                    Text(output.isEmpty ? "…" : output)
                        .font(.system(size: 28, weight: .medium, design: .serif))
                        .textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
                }.frame(height: 81)
            }
            .foregroundColor(.white).padding(18)
            .background(ink, in: RoundedRectangle(cornerRadius: 16))
            .onChange(of: output) { _ in model.copied = false }
            HStack(spacing: 22) {
                Toggle("Dấu kiểu mới (hoà, thuỷ)", isOn: $model.modern)
                Toggle("Khôi phục từ sai cấu trúc", isOn: $model.restore)
            }
            HStack(spacing: 9) {
                ForEach(Array(zip(Array(model.layout.tones), Array("áàảãạ"))), id: \.0) { key, letter in
                    HStack(spacing: 5) {
                        Text(String(key)).font(.system(.body, design: .monospaced).bold())
                            .frame(width: 24, height: 23).background(ink.opacity(0.09), in: RoundedRectangle(cornerRadius: 5))
                        Text(String(letter)).font(.title3)
                    }
                }
                Spacer()
                Text(model.layout == .telex ? "aa â   aw ă   ow ơ   uw ư   dd đ" : "a6 â   a8 ă   o7 ơ   u7 ư   d9 đ")
                    .font(.system(.body, design: .monospaced)).foregroundColor(accent)
            }
            Divider()
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(model.installed ? (model.enabled ? "Đã bật nguồn nhập" : "Cần thêm nguồn nhập") : "Bộ gõ cho macOS").font(.headline)
                    Text(model.enabled ? "NhipKey · Ctrl + Shift để đổi VI / EN" : "Tuỳ chọn gõ thử chỉ áp dụng cho Studio.")
                        .font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                if model.installed {
                    Button("Gỡ…") { model.confirmingRemoval = true }
                        .confirmationDialog("Gỡ NhipKey khỏi tài khoản này?", isPresented: $model.confirmingRemoval) {
                            Button("Đưa bộ gõ vào Thùng rác", role: .destructive) {
                                model.perform {
                                    try InputInstaller().uninstall()
                                    return "Đã gỡ bộ gõ. Studio vẫn dùng được."
                                }
                            }
                        }
                }
                Button("Bàn phím…") { model.keyboardSettings() }
                Button(model.installed ? "Cập nhật bộ gõ" : "Cài bộ gõ") {
                    model.perform { try InputInstaller().install() }
                }
                .buttonStyle(.borderedProminent)
                .help("Chép NhipKey vào ~/Library/Input Methods cho tài khoản này.")
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            model.refresh()
        }
        .alert("NhipKey", isPresented: $model.showingResult) {
            if model.installed {
                Button("Mở Bàn phím…") { model.keyboardSettings() }
            }
            Button("Đóng", role: .cancel) {}
        } message: { Text(model.message) }
        .padding(.horizontal, 30).padding(.top, 36).padding(.bottom, 24)
        .frame(width: 680).foregroundColor(ink).tint(ink).background(paper)
        .preferredColorScheme(.light)
    }
}
