// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

@MainActor final class RescueModel: ObservableObject {
    @Published var input: String { didSet { update() } }
    @Published var tool = TextRescue.Tool.telex {
        didSet {
            if example { input = tool.example } else { update() }
        }
    }
    @Published var preview: TextRescue?
    @Published var keeping = Set<Int>()
    @Published var reviewing = false
    @Published var copied = false
    @Published var error = ""

    init(input: String = "") {
        self.input = input
        update()
    }

    var tooLong: Bool { input.utf8.count > TextRescue.maxBytes }
    var example: Bool { TextRescue.Tool.allCases.contains { $0.example == input } }
    var output: String { preview?.output(keeping: keeping) ?? "" }

    func update() {
        keeping.removeAll()
        copied = false
        error = ""
        guard !tooLong, !input.isEmpty else { preview = nil; return }
        let keyboard = UserDefaults(suiteName: InputInstaller.identifier)!
        let rules = UserDefaults.standard
        let composer = Composer(modern: keyboard.bool(forKey: "modern"),
                                toneOverrides: keyboard.dictionary(forKey: "toneOverrides") as? [String: Bool] ?? [:],
                                exceptions: Lexicon.words(rules.string(forKey: Lexicon.personalKey) ?? ""),
                                preferred: Lexicon.words(rules.string(forKey: Lexicon.preferredKey) ?? ""),
                                standaloneEnglish: keyboard.bool(forKey: KeyboardOptions.standaloneEnglish),
                                englishPhrases: !keyboard.bool(forKey: KeyboardOptions.disableEnglishPhrases))
        preview = TextRescue(input, tool: tool, composer: composer)
    }

}

struct RescueView: View {
    @ObservedObject var model: RescueModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(model.tool == .spelling
                 ? "Dán văn bản để soát hỏi/ngã và lỗi chính tả. Duyệt từng gợi ý trước khi sao chép."
                 : "Quên bật VI? Dán phím gốc để xem lại cả đoạn trước khi sao chép.")
                .foregroundStyle(.secondary)
            Picker("Công cụ", selection: $model.tool) {
                ForEach(TextRescue.Tool.allCases, id: \.self) { Text($0.rawValue).tag($0) }
            }.labelsHidden().pickerStyle(.segmented)
            HStack {
                Text("Bản gốc").font(.headline)
                Spacer()
                Button("Thử ví dụ") { model.input = model.tool.example }.disabled(!model.input.isEmpty && !model.example)
                Button("Xoá") { model.input = "" }.disabled(model.input.isEmpty)
            }
            ZStack(alignment: .topLeading) {
                if model.input.isEmpty {
                    Text(verbatim: model.tool.example).foregroundStyle(.tertiary).padding(.horizontal, 5)
                }
                TextEditor(text: $model.input).scrollContentBackground(.hidden)
                    .autocorrectionDisabled().accessibilityLabel("Bản gốc")
            }
            .font(.system(size: 15, design: .monospaced))
            .padding(12).frame(height: 112)
            .background(Color(nsColor: .textBackgroundColor), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(.primary.opacity(0.12)))
            result
            HStack {
                Label("Xử lý trên máy", systemImage: "lock.fill").foregroundStyle(.secondary)
                Spacer()
                if let preview = model.preview, !preview.changes.isEmpty {
                    Button("Duyệt từng từ…") { model.reviewing = true }
                        .popover(isPresented: $model.reviewing, arrowEdge: .top) { review(preview) }
                }
                Button {
                    let board = NSPasteboard.general
                    board.clearContents()
                    model.copied = board.setString(model.output, forType: .string)
                    model.error = model.copied ? "" : "Không thể sao chép."
                } label: {
                    Label(model.copied ? "Đã sao chép" : "Sao chép", systemImage: model.copied ? "checkmark" : "doc.on.doc")
                }.buttonStyle(.borderedProminent).disabled(model.output.isEmpty)
            }
            if !model.error.isEmpty { Text(model.error).foregroundStyle(.red) }
        }
    }

    private var result: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Kết quả").font(.headline)
                Spacer()
                if let preview = model.preview, !preview.changes.isEmpty {
                    Text("Đã đổi \(preview.changes.count - model.keeping.count)/\(preview.changes.count) từ")
                } else if model.preview != nil && model.input == model.output {
                    Text("Giữ nguyên")
                }
            }.foregroundStyle(.white.opacity(0.78))
            ScrollView {
                Text(verbatim: resultText)
                    .font(.system(size: 18, weight: .medium))
                    .textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading)
            }.frame(height: 95)
        }.padding(16).foregroundStyle(.white)
            .background(LinearGradient(colors: [Color(red: 0.02, green: 0.25, blue: 0.26),
                                                Color(red: 0.04, green: 0.35, blue: 0.31)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 14))
    }

    private var resultText: String {
        if model.tooLong { return "Đoạn này quá dài. Hãy chia nhỏ để mỗi phần tối đa 16 KiB (UTF-8)." }
        if model.input.isEmpty { return "Chọn “Thử ví dụ” hoặc dán đoạn văn vào ô trên." }
        if model.tool == .slug && model.output.isEmpty { return "Không có chữ cái Latin hoặc chữ số để tạo slug." }
        return model.output
    }

    private func review(_ preview: TextRescue) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Bỏ chọn để giữ từ gốc").font(.headline)
                Spacer()
                Button("Xong") { model.reviewing = false }
            }
            Divider()
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 11) {
                    ForEach(preview.changes) { change in
                        Toggle(isOn: Binding(get: { !model.keeping.contains(change.id) }, set: { apply in
                            if apply { model.keeping.remove(change.id) } else { model.keeping.insert(change.id) }
                            model.copied = false
                        })) {
                            HStack {
                                Text("\(change.id + 1).").foregroundStyle(.secondary)
                                Text(verbatim: String(preview.source[change.range])).monospaced()
                                Image(systemName: "arrow.right").foregroundStyle(.secondary)
                                Text(verbatim: change.replacement).bold()
                            }
                        }
                    }
                }.padding(3)
            }.frame(height: min(240, CGFloat(preview.changes.count) * 34))
        }.padding(16).frame(width: 360)
    }
}

/// Each macOS Services request gets a separate, transient preview. Never
/// replace the caller's selection or read the general clipboard on receipt.
@MainActor final class RescueService: NSObject, NSApplicationDelegate, NSWindowDelegate {
    private var previews = [NSWindow]()

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.servicesProvider = self
        // A replacement at the same path can leave the previous Services menu cached.
        // Register only the installed copy, never a preview on a mounted disk image.
        let defaults = UserDefaults.standard
        if InputInstaller.inPlace,
           let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String,
           defaults.string(forKey: "registeredServicesBuild") != build,
           LSRegisterURL(Bundle.main.bundleURL as CFURL, true) == noErr {
            NSUpdateDynamicServices()
            defaults.set(build, forKey: "registeredServicesBuild")
        }
    }

    @objc(lookupWord:userData:error:) func lookupWord(_ board: NSPasteboard, userData: String?, error: AutoreleasingUnsafeMutablePointer<NSString?>) {
        let edges = CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters)
        guard let text = board.string(forType: .string), text.utf8.count <= 128,
              text.trimmingCharacters(in: edges).range(of: "^[a-zA-Z]{1,50}$", options: .regularExpression) != nil else {
            error.pointee = "Hãy chọn một từ tiếng Anh, tối đa 50 chữ cái."
            return
        }
        LearningWindow.shared.show(text.trimmingCharacters(in: edges).lowercased())
    }

    @objc(rescueText:userData:error:) func rescueText(_ board: NSPasteboard, userData: String?, error: AutoreleasingUnsafeMutablePointer<NSString?>) {
        guard let text = board.string(forType: .string), !text.isEmpty else {
            error.pointee = "Hãy chọn đoạn văn bản cần chuyển."
            return
        }
        guard text.utf8.count <= TextRescue.maxBytes else {
            error.pointee = "Hãy chọn tối đa 16 KiB văn bản UTF-8 mỗi lần."
            return
        }
        let content = RescueView(model: RescueModel(input: text)).padding(24).frame(width: 650).tint(.teal)
        let window = NSWindow(contentViewController: NSHostingController(rootView: content))
        window.title = "Cứu văn bản · NhipKey"
        window.styleMask = [.titled, .closable, .miniaturizable]
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        window.delegate = self
        previews.append(window)
        window.center()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    func windowWillClose(_ notification: Notification) {
        previews.removeAll { $0 === notification.object as? NSWindow }
    }
}
