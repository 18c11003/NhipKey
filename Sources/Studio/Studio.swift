// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

@main
struct NhipKeyStudio: App {
    @NSApplicationDelegateAdaptor(RescueService.self) private var service
    @StateObject private var model = StudioModel()
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        Window("NhipKey Studio", id: "studio") {
            SettingsView(model: model)
                .onAppear { model.updater.schedule() }
        }
        .windowResizability(.contentSize)
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Personal English Coach…") {
                    openWindow(id: "learn")
                }.keyboardShortcut("l", modifiers: [.command, .shift])
                Button("Tiện ích nhanh…") {
                    model.page = .productivity
                    openWindow(id: "studio")
                }.keyboardShortcut("p", modifiers: [.command, .shift])
                Button("Cứu văn bản…") {
                    model.page = .rescue
                    openWindow(id: "studio")
                }.keyboardShortcut("r", modifiers: [.command, .shift])
            }
            CommandGroup(replacing: .appSettings) {
                Button("Cài đặt NhipKey…") {
                    model.page = .general
                    openWindow(id: "studio")
                }.keyboardShortcut(",", modifiers: .command)
            }
            CommandGroup(after: .appInfo) {
                Button("Bản quyền và giấy phép GPLv3…") {
                    if let url = Bundle.main.url(forResource: "NOTICE", withExtension: "txt") {
                        NSWorkspace.shared.open(url)
                    }
                }
            }
        }
        Window("NhipKey · Personal English Coach", id: "learn") {
            LearningView().frame(minWidth: 740, minHeight: 600)
        }
        .defaultSize(width: 960, height: 780)
    }
}

@MainActor final class StudioModel: ObservableObject {
    @Published var mode = TypingMode.smart
    let updater = StudioUpdater()
    let rescue = RescueModel()
    let productivity = ProductivityModel()
    @Published var profile: AppProfile?
    @Published var feedback = ""
    @Published var page = SectionPage.general
    @Published var shortcut = SwitchShortcut()
    @Published var macros = [TextMacro]()
    @Published var editingMacro: TextMacro?
    @Published var deleting: TextMacro?
    @Published var query = ""
    @Published var revision = 0
    let keyboard = UserDefaults(suiteName: InputInstaller.identifier)!

    init() {
        restoreRules()
        refresh()
        if !InputInstaller.inPlace || !currentInput || !enabled { page = .setup }
    }

    func save<T: Encodable>(_ value: T, key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        keyboard.set(data, forKey: key)
        KeyboardOptions.notify(keyboard)
    }

    func updateMacro(_ value: TextMacro, remove: Bool = false) {
        macros.removeAll { $0.id == value.id }
        if !remove { macros.append(value) }
        macros.sort { $0.trigger.localizedCaseInsensitiveCompare($1.trigger) == .orderedAscending }
        save(macros, key: KeyboardOptions.macros)
    }

    @Published var currentInput = false
    @Published var selected = false
    @Published var showReport = false
    @Published var picked = ""
    @Published var vietnameseDraft = ""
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
        keyboard.synchronize()
        shortcut = SwitchShortcut.read(keyboard)
        macros = TextMacro.read(keyboard)
        revision += 1
        installed = InputInstaller().installed
        enabled = InputInstaller.enabled
        currentInput = InputInstaller().matchesStudio
        selected = InputInstaller.selected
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
    @ObservedObject var model: StudioModel
    @FocusState private var editing: Bool
    private var output: String {
        model.previewComposer.text(model.input)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Text("Chọn ABC hoặc EN để nhập phím gốc.").foregroundStyle(.secondary)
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
            }
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Phím gốc").font(.headline)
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
                    .focused($editing).padding(10).frame(height: 62)
                    .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.accentColor.opacity(editing ? 0.6 : 0.15)))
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
                        .font(.system(size: 23, weight: .medium, design: .serif))
                        .textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
                }.frame(height: 51)
            }
            .foregroundColor(.white).padding(18)
            .background(Color(red: 0.03, green: 0.25, blue: 0.24), in: RoundedRectangle(cornerRadius: 16))
            .onChange(of: output) { _ in model.copied = false }
            HStack(spacing: 22) {
                Toggle("Dấu kiểu mới (hoà, thuỷ)", isOn: $model.modern)
                Toggle("Khôi phục từ sai cấu trúc", isOn: $model.restore)
            }
            HStack(spacing: 9) {
                ForEach(Array(zip(Array(model.layout.tones), Array("áàảãạ"))), id: \.0) { key, letter in
                    HStack(spacing: 5) {
                        Text(String(key)).font(.system(.body, design: .monospaced).bold())
                            .frame(width: 24, height: 23).background(Color.primary.opacity(0.09), in: RoundedRectangle(cornerRadius: 5))
                        Text(String(letter)).font(.title3)
                    }
                }
                Spacer()
                Text(model.layout == .telex ? "aa â   aw ă   ow ơ   uw ư   dd đ" : "a6 â   a8 ă   o7 ơ   u7 ư   d9 đ")
                    .font(.system(.body, design: .monospaced)).foregroundColor(.secondary)
            }
            RulePicker(model: model)
            HStack {
                Text("Gõ thử không mở rộng macro. Quy tắc từ được lưu ngay.").font(.callout).foregroundStyle(.secondary)
                Spacer()
                Button("Sao chép ca lỗi…") { model.showReport = true }.disabled(model.input.isEmpty)
            }.sheet(isPresented: $model.showReport) { ReportView(model: model) }
        }
    }
}
