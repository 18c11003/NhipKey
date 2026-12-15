// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import AppKit
import Carbon
import Security

struct InputInstaller {
    static let identifier = "io.github.18c11003.inputmethod.NhipKey"
    private let files = FileManager.default
    let payload: URL
    let directory: URL
    var destination: URL { directory.appendingPathComponent("NhipKey.app", isDirectory: true) }

    init(payload: URL = Bundle.main.bundleURL.appendingPathComponent("Contents/Helpers/NhipKey.app"),
         directory: URL = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Input Methods", isDirectory: true)) {
        self.payload = payload
        self.directory = directory
    }

    struct Failure: LocalizedError {
        let errorDescription: String?
        init(_ message: String) { errorDescription = message }
    }

    private func verify(_ path: URL) throws {
        let metadata = path.appendingPathComponent("Contents/Info.plist")
        guard try path.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink != true,
              let info = try PropertyListSerialization.propertyList(from: Data(contentsOf: metadata),
                                                                    format: nil) as? [String: Any],
              info["CFBundleIdentifier"] as? String == Self.identifier,
              info["CFBundleExecutable"] as? String == "NhipKey" else {
            throw Failure("Không thể xác nhận NhipKey.app. Không thay đổi tệp hiện có.")
        }
        var code: SecStaticCode?
        guard SecStaticCodeCreateWithPath(path as CFURL, [], &code) == errSecSuccess,
              let code, SecStaticCodeCheckValidity(code, [], nil) == errSecSuccess else {
            throw Failure("Chữ ký NhipKey không hợp lệ. Hãy tải lại bản phát hành.")
        }
    }

    var installed: Bool { files.fileExists(atPath: destination.path) }

    func copyPayload() throws {
        try verify(payload)
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        if installed { try verify(destination) }
        let staging = try files.url(for: .itemReplacementDirectory, in: .userDomainMask,
                                    appropriateFor: directory, create: true)
        defer { try? files.removeItem(at: staging) }
        let candidate = staging.appendingPathComponent("NhipKey.app")
        try files.copyItem(at: payload, to: candidate)
        try verify(candidate)
        if installed {
            try verify(destination)
            _ = try files.replaceItemAt(destination, withItemAt: candidate)
        } else {
            try files.moveItem(at: candidate, to: destination)
        }
    }

    static var source: TISInputSource? { lookup(includeDisabled: true) }

    static var enabled: Bool {
        guard let source = lookup(includeDisabled: false) else { return false }
        return flag(kTISPropertyInputSourceIsEnabled, on: source)
    }

    private static func lookup(includeDisabled: Bool) -> TISInputSource? {
        let filter = [kTISPropertyBundleID as String: identifier] as CFDictionary
        guard let list = TISCreateInputSourceList(filter, includeDisabled)?.takeRetainedValue() as? [TISInputSource] else {
            return nil
        }
        return list.first { flag(kTISPropertyInputSourceIsSelectCapable, on: $0) }
    }

    static func flag(_ property: CFString, on source: TISInputSource) -> Bool {
        guard let value = TISGetInputSourceProperty(source, property) else { return false }
        return Unmanaged<CFBoolean>.fromOpaque(value).takeUnretainedValue() == kCFBooleanTrue
    }

    // Registration does not select a new keyboard on the user's behalf.
    func install() throws -> String {
        let update = installed
        try copyPayload()
        TISRegisterInputSource(destination as CFURL)
        if let source = Self.source, !Self.enabled { TISEnableInputSource(source) }
        // macOS can return noErr while the source still needs user approval.
        guard Self.enabled else {
            return "Đã chép bộ gõ. Trong Bàn phím → Nhập văn bản → Sửa → +, tìm NhipKey rồi bấm Thêm. Nếu chưa thấy, hãy đăng xuất và đăng nhập lại."
        }
        return update
            ? "Đã cập nhật. Đăng xuất rồi đăng nhập lại để dùng phiên bản mới."
            : "Đã cài. Tạm tắt bộ gõ khác và chọn NhipKey trên menu nguồn nhập. Nếu ứng dụng vẫn hiện phím gốc, hãy mở lại ứng dụng đó."
    }

    func uninstall() throws {
        try verify(destination)
        let source = Self.source
        let enabled = Self.enabled
        if let source, enabled {
            guard !Self.flag(kTISPropertyInputSourceIsSelected, on: source),
                  TISDisableInputSource(source) == noErr, !Self.enabled else {
                throw Failure("Chọn ABC rồi bỏ NhipKey khỏi Nguồn nhập trước khi gỡ.")
            }
        }
        // Removing a bundle can leave an old IMK server alive until logout.
        let running = NSRunningApplication.runningApplications(withBundleIdentifier: Self.identifier)
            .filter { $0.bundleURL?.standardizedFileURL == destination.standardizedFileURL }
        do {
            try files.trashItem(at: destination, resultingItemURL: nil)
        } catch {
            if let source, enabled { TISEnableInputSource(source) }
            throw error
        }
        for app in running { app.terminate() }
    }
}
