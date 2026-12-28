// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

/// Compare final output in a real macOS field. The user identifies the IME:
/// third-party event-based keyboards can share the same ABC input source.
struct TypingLab: View {
    private static let prompts = [
        ("Đầu từ", "ddawng nhaapj", "đăng nhập"),
        ("Tiếng Việt", "tooi queen maatj khaaur", "tôi quên mật khẩu"),
        ("Tên riêng", "nghe nhacj Queen", "nghe nhạc Queen"),
        ("Song ngữ", "minhf muoons theme moojt theme mowis", "mình muốn thêm một theme mới"),
        ("Tiếng Anh", "please review the new theme for us", "please review the new theme for us"),
        ("Tên tệp", "guiwr file theme.json", "gửi file theme.json"),
        ("Lệnh Git", "git switch -c theme", "git switch -c theme"),
        ("Markdown", "suwar `car theme` ngay", "sửa `car theme` ngay")
    ]
    private static let methods = ["NhipKey", "OpenKey", "EVKey", "macOS", "Khác"]
    private struct Score { let matched: Bool; let seconds: Double }
    private final class Session: ObservableObject {
        @Published var results = [String: [Int: Score]]()
        @Published var method = "NhipKey"
        @Published var index = 0
        @Published var value = ""
        @Published var start: TimeInterval?
        @Published var status = "Chưa đo"
    }
    @StateObject private var trial = Session()
    @FocusState private var editing: Bool

    private func resetField() {
        trial.start = nil
        trial.value = ""
        trial.status = "Chưa đo"
        editing = true
    }

    private func record() {
        guard let start = trial.start else { return }
        let matched = trial.value == Self.prompts[trial.index].2
        let seconds = max(0, ProcessInfo.processInfo.systemUptime - start)
        trial.results[trial.method, default: [:]][trial.index] = Score(matched: matched, seconds: seconds)
        trial.status = (matched ? "Khớp" : "Chưa khớp") + String(format: " · %.2f giây", seconds)
    }

    var body: some View {
        let prompt = Self.prompts[trial.index]
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label("So sánh bộ gõ trên Mac", systemImage: "keyboard").font(.headline)
                    Spacer()
                    Link("Battle 60 giây ↗", destination: URL(string: "https://18c11003.github.io/NhipKey/battle/")!)
                }
                Text("Tự chuyển bộ gõ trên Mac rồi chọn nhãn tương ứng. Gõ mẫu Telex vào ô bên dưới, không thêm dấu cách cuối. Với lệnh và Markdown, dùng Developer Mode.")
                    .fixedSize(horizontal: false, vertical: true).foregroundStyle(.secondary)
                Picker("Bộ gõ đang dùng", selection: $trial.method) {
                    ForEach(Self.methods, id: \.self) { Text($0) }
                }.pickerStyle(.segmented).labelsHidden()
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Picker("Bài thử", selection: $trial.index) {
                            ForEach(Self.prompts.indices, id: \.self) { i in Text(Self.prompts[i].0).tag(i) }
                        }.frame(width: 226)
                        Spacer()
                        Text(trial.status).fontWeight(.medium).foregroundStyle(.teal)
                    }
                    Text(prompt.1).font(.system(.body, design: .monospaced)).foregroundStyle(.secondary)
                    Text(prompt.2).font(.title3.bold())
                    TextField("Gõ bằng bộ gõ đang bật…", text: $trial.value)
                        .textFieldStyle(.roundedBorder).controlSize(.large).focused($editing)
                        .onChange(of: trial.value) { text in
                            if text.isEmpty { trial.start = nil; trial.status = "Chưa đo" }
                            else {
                                if trial.start == nil { trial.start = ProcessInfo.processInfo.systemUptime }
                                trial.status = "Đang gõ"
                            }
                        }
                    HStack {
                        Button("Ghi kết quả") { record() }.buttonStyle(.borderedProminent).disabled(trial.value.isEmpty)
                        Button("Thử lại") { resetField() }
                        Spacer()
                        Button("Bài tiếp theo →") { trial.index = (trial.index + 1) % Self.prompts.count }
                    }
                }.padding(.vertical, 10).panel()
                HStack {
                    Text("Kết quả phiên này").font(.headline)
                    Spacer()
                    Button("Xóa kết quả") { trial.results.removeAll(); resetField() }.disabled(trial.results.isEmpty)
                }
                ForEach(Self.methods, id: \.self) { name in
                    let scores = trial.results[name, default: [:]].values
                    HStack {
                        Text(name).frame(width: 88, alignment: .leading)
                        ProgressView(value: Double(scores.filter(\.matched).count), total: Double(Self.prompts.count))
                        Text(scores.isEmpty ? "Chưa đo" : "\(scores.filter(\.matched).count)/\(scores.count) khớp · " +
                             String(format: "%.1f s", scores.reduce(0) { $0 + $1.seconds }))
                            .monospacedDigit().frame(width: 150, alignment: .trailing)
                    }
                }
                Text("Mỗi bài chỉ tính lần ghi gần nhất. Thời gian từ lần nhập đầu đến khi bấm ghi, gồm thời gian người gõ. Chỉ so sánh cùng bài. Không đo độ trễ hệ thống. Kết quả mất khi rời trang.")
                    .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }.padding(.trailing, 8)
        }
        .onChange(of: trial.index) { _ in resetField() }
        .onChange(of: trial.method) { _ in resetField() }
    }
}
