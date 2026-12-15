// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI
import UniformTypeIdentifiers

struct MacroArchive: Codable {
    struct Entry: Codable {
        let trigger: String
        let body: String
        var enabled: Bool?
        var trailingSpace: Bool?
    }
    let version: Int
    let macros: [Entry]
    static let limit = 4 * 1024 * 1024

    static func encode(_ items: [TextMacro]) throws -> Data {
        let entries = items.map { Entry(trigger: $0.trigger, body: $0.body, enabled: $0.enabled, trailingSpace: $0.trailingSpace) }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        let data = try encoder.encode(Self(version: 1, macros: entries))
        _ = try decode(data)
        return data
    }

    static func decode(_ data: Data) throws -> [TextMacro] {
        guard data.count <= limit else { throw InputInstaller.Failure("Tệp vượt quá 4 MB.") }
        guard let archive = try? JSONDecoder().decode(Self.self, from: data), archive.version == 1,
              !archive.macros.isEmpty else { throw InputInstaller.Failure("Cần tệp JSON NhipKey phiên bản 1 có ít nhất một mẫu.") }
        var seen = Set<String>()
        return try archive.macros.enumerated().map { i, row in
            let item = TextMacro(trigger: row.trigger, body: row.body, enabled: row.enabled ?? true,
                                 trailingSpace: row.trailingSpace ?? true)
            guard item.valid, seen.insert(item.trigger.lowercased()).inserted else {
                throw InputInstaller.Failure("Mẫu thứ \(i + 1) không hợp lệ hoặc trùng từ tắt trong tệp. Chưa nhập mẫu nào.")
            }
            return item
        }
    }

    static func merge(_ items: [TextMacro], with incoming: [TextMacro], replace: Bool) -> [TextMacro] {
        var result = Dictionary(items.map { ($0.trigger.lowercased(), $0) }, uniquingKeysWith: { first, _ in first })
        for var item in incoming {
            let key = item.trigger.lowercased()
            if let old = result[key] {
                if !replace { continue }
                item.id = old.id
            }
            result[key] = item
        }
        return result.values.sorted { $0.trigger.localizedCaseInsensitiveCompare($1.trigger) == .orderedAscending }
    }
}

struct MacroTransfer: View {
    @ObservedObject var model: StudioModel

    var body: some View {
        HStack {
            Button { load() } label: { Label("Nhập…", systemImage: "square.and.arrow.down") }
            Button { export() } label: { Label("Xuất…", systemImage: "square.and.arrow.up") }
                .disabled(model.macros.isEmpty)
            Spacer()
            Text("\(model.macros.count) mẫu · JSON không mã hoá").font(.callout).foregroundStyle(.secondary)
        }
    }

    private func export() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "NhipKey-macros.json"
        panel.message = "Xuất tất cả mẫu, kể cả mẫu đang tắt. Tệp có thể đọc được bằng trình soạn thảo."
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try MacroArchive.encode(model.macros).write(to: url, options: .atomic)
            model.feedback = "Đã xuất \(model.macros.count) mẫu vào \(url.lastPathComponent)."
        } catch { model.feedback = error.localizedDescription }
    }

    private func load() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let file = try FileHandle(forReadingFrom: url)
            defer { try? file.close() }
            let incoming = try MacroArchive.decode(file.read(upToCount: MacroArchive.limit + 1) ?? Data())
            let existing = Set(model.macros.map { $0.trigger.lowercased() })
            let conflicts = incoming.filter { existing.contains($0.trigger.lowercased()) }.count
            let alert = NSAlert()
            alert.messageText = "Nhập \(incoming.count) mẫu gõ tắt?"
            alert.informativeText = "Có \(incoming.count - conflicts) mẫu mới và \(conflicts) từ tắt đã có. Chỉ nhập tệp từ nguồn bạn tin cậy."
            alert.addButton(withTitle: conflicts == 0 ? "Nhập" : "Giữ mẫu cũ")
            alert.addButton(withTitle: "Huỷ").keyEquivalent = "\u{1b}"
            if conflicts > 0 { alert.addButton(withTitle: "Thay mẫu trùng") }
            let response = alert.runModal()
            guard response == .alertFirstButtonReturn || response == .alertThirdButtonReturn else { return }
            let replace = response == .alertThirdButtonReturn
            let merged = MacroArchive.merge(model.macros, with: incoming, replace: replace)
            _ = try MacroArchive.encode(merged)
            model.save(merged, key: KeyboardOptions.macros)
            model.macros = merged
            model.query = ""
            model.feedback = "Đã nhập \(incoming.count - (replace ? 0 : conflicts)) mẫu. Tổng cộng \(merged.count) mẫu."
        } catch { model.feedback = error.localizedDescription }
    }
}
