// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

extension StudioModel {
    var savedLiteral: String { UserDefaults.standard.string(forKey: Lexicon.personalKey) ?? "" }
    var savedVietnamese: String { UserDefaults.standard.string(forKey: Lexicon.preferredKey) ?? "" }
    var dirtyRules: Bool { draft != savedLiteral || vietnameseDraft != savedVietnamese }

    func restoreRules() {
        draft = savedLiteral
        vietnameseDraft = savedVietnamese
    }

    var previewComposer: Composer {
        Composer(layout: layout, modern: modern, toneOverrides: keyboard.dictionary(forKey: "toneOverrides") as? [String: Bool] ?? [:], restore: restore, mode: mode,
                 exceptions: Lexicon.words(savedLiteral), preferred: Lexicon.words(savedVietnamese),
                 toneSpelling: mode != .developer && !keyboard.bool(forKey: KeyboardOptions.disableToneSpelling),
                 balancedSpelling: keyboard.bool(forKey: KeyboardOptions.balancedSpelling),
                 standaloneEnglish: keyboard.bool(forKey: KeyboardOptions.standaloneEnglish),
                 englishPhrases: !keyboard.bool(forKey: KeyboardOptions.disableEnglishPhrases))
    }

    func saveRules() {
        let literal = Lexicon.words(draft)
        let vietnamese = Lexicon.words(vietnameseDraft)
        guard literal.isDisjoint(with: vietnamese) else {
            feedback = "Một từ chỉ được nằm trong một danh sách."
            return
        }
        let defaults = UserDefaults.standard
        defaults.set(draft, forKey: Lexicon.personalKey)
        defaults.set(vietnameseDraft, forKey: Lexicon.preferredKey)
        KeyboardOptions.notify(defaults)
        revision += 1
    }

    func setRule(_ word: String, vietnamese: Bool?) {
        guard !dirtyRules else {
            feedback = "Hãy lưu hoặc hoàn tác thay đổi trong Từ điển cá nhân trước."
            return
        }
        var keep = Lexicon.words(draft)
        var force = Lexicon.words(vietnameseDraft)
        keep.remove(word)
        force.remove(word)
        if let vietnamese {
            if vietnamese { force.insert(word) } else { keep.insert(word) }
        }
        draft = keep.sorted().joined(separator: "\n")
        vietnameseDraft = force.sorted().joined(separator: "\n")
        saveRules()
    }

    func clashes(_ words: Set<String>) -> Bool {
        macros.contains { words.contains($0.trigger.lowercased()) }
    }

    var report: String {
        let preview = previewComposer.text(input)
        return """
        NhipKey \(updater.version) · Studio · \(layout.rawValue) · \(mode.title)
        Dấu mới \(modern ? "bật" : "tắt") · Khôi phục \(restore ? "bật" : "tắt")
        Phím gốc \(input.debugDescription)
        Kết quả \(preview.debugDescription)
        Mong muốn …
        """
    }
}

struct PersonalRules: View {
    @ObservedObject var model: StudioModel

    private func list(_ title: String, _ value: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            HStack {
                Text(title).font(.headline)
                Spacer()
                Text("\(Lexicon.words(value.wrappedValue).count) từ").foregroundStyle(.secondary)
            }
            TextEditor(text: value).font(.body.monospaced()).scrollContentBackground(.hidden)
                .frame(height: 154).padding(.vertical, 8).panel()
        }
    }

    var body: some View {
        let words = Lexicon.words(model.draft)
        let force = Lexicon.words(model.vietnameseDraft)
        return VStack(alignment: .leading, spacing: 16) {
            WordScopes(model: model).padding(14).panel()
            Text("Danh sách chung").font(.headline)
            Text("Áp dụng cho Smart Bilingual và Developer Mode trên máy này. Nhập phím gốc bằng EN, phân cách bằng dấu phẩy hoặc xuống dòng.")
                .foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 16) {
                list("Luôn giữ nguyên", $model.draft)
                list("Luôn gõ tiếng Việt", $model.vietnameseDraft)
            }
            if let conflict = words.intersection(force).sorted().first {
                Text("“\(conflict)” có ở cả hai bên. Hãy bỏ ở một bên.").foregroundStyle(.red).lineLimit(1)
            } else if model.clashes(words.union(force)) {
                Text("Có từ trùng macro. Macro đang bật được ưu tiên khi nhấn Space.").foregroundStyle(.orange)
            } else {
                Text("Ví dụ với Telex, thêm as vào bên phải để gõ á.").foregroundStyle(.secondary)
            }
            HStack {
                Button("Gõ thử") { model.page = .preview }
                Spacer()
                Button("Hoàn tác") { model.restoreRules() }.disabled(!model.dirtyRules)
                Button("Lưu") { model.saveRules() }.buttonStyle(.borderedProminent)
                    .disabled(!model.dirtyRules || !words.isDisjoint(with: force))
            }
        }
    }
}

struct RulePicker: View {
    @ObservedObject var model: StudioModel

    private var candidates: [String] {
        var seen = Set<String>()
        return model.input.split { !$0.isASCII || !($0.isLetter || $0.isNumber) }.compactMap {
            guard $0.utf8.count <= Composer.limit, $0.first?.isLetter == true,
                  $0.allSatisfy({ model.layout.accepts($0, continuing: true) }) else { return nil }
            let word = $0.lowercased()
            return seen.insert(word).inserted ? word : nil
        }
    }

    var body: some View {
        let options = candidates
        let word = options.contains(model.picked) ? model.picked : options.last ?? ""
        let composer = model.previewComposer
        let forced = Composer(layout: model.layout, modern: model.modern, toneOverrides: model.previewComposer.toneOverrides, restore: false).word(word)
        let active = composer.preferred.contains(word) || composer.exceptions.contains(word)
        return VStack(alignment: .leading, spacing: 8) {
            HStack {
                Picker("Từ", selection: Binding(get: { word }, set: { model.picked = $0 })) {
                    if options.isEmpty { Text("Chọn từ").tag("") }
                    ForEach(options, id: \.self) { Text($0).tag($0) }
                }.frame(width: 152)
                Button("Luôn giữ nguyên") { model.setRule(word, vietnamese: false) }
                    .disabled(composer.exceptions.contains(word))
                Button("Luôn gõ tiếng Việt") { model.setRule(word, vietnamese: true) }
                    .disabled(composer.preferred.contains(word))
                Button("Bỏ") { model.setRule(word, vietnamese: nil) }.disabled(!active)
            }.disabled(word.isEmpty || model.mode == .vietnamese)
            if model.mode == .vietnamese {
                Text("Chọn Smart Bilingual hoặc Developer Mode để đặt quy tắc.").foregroundStyle(.secondary)
            } else if !word.isEmpty {
                HStack {
                    Text("Esc → \(word)    ·    Shift + Space → \(forced)").lineLimit(1)
                    if model.clashes([word]) { Text("Trùng macro · Space ưu tiên macro").foregroundStyle(.orange) }
                }.font(.callout)
            }
        }
    }
}

struct ReportView: View {
    @ObservedObject var model: StudioModel
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Xem trước ca lỗi").font(.title2.bold())
            Text("Chỉ dùng ví dụ giả lập. Kiểm tra và xoá dữ liệu riêng tư trước khi chia sẻ. Studio không tự gửi báo cáo.")
                .fixedSize(horizontal: false, vertical: true)
            ScrollView {
                Text(verbatim: model.report).font(.body.monospaced()).textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }.frame(height: 170).padding(12).panel()
            HStack {
                Button("Quay lại") { model.showReport = false }.keyboardShortcut(.cancelAction)
                Spacer()
                Button("Sao chép ca lỗi") {
                    let board = NSPasteboard.general
                    board.clearContents()
                    if board.setString(model.report, forType: .string) { model.showReport = false }
                }.buttonStyle(.borderedProminent)
            }
        }.padding(24).frame(width: 510)
    }
}
