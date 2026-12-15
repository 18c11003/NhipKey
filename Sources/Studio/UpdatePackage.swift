// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation
import CryptoKit
import Security

struct ReleaseVersion: Comparable {
    let text: String
    private let parts: [Int]

    init?(_ text: String) {
        let fields = text.split(separator: ".", omittingEmptySubsequences: false)
        let parts = fields.compactMap { Int($0) }
        guard fields.count == 3, parts.count == 3, parts.allSatisfy({ $0 >= 0 }),
              parts.map(String.init).joined(separator: ".") == text else { return nil }
        self.text = text
        self.parts = parts
    }

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.parts.lexicographicallyPrecedes(rhs.parts) }
}

struct UpdatePackage {
    typealias Failure = InputInstaller.Failure
    struct Release: Decodable {
        struct Asset: Decodable {
            let name: String
            let size: Int
            let state: String
        }
        let tag_name: String
        let prerelease: Bool
        let draft: Bool
        let assets: [Asset]
    }
    static let repository = "https://github.com/18c11003/NhipKey"
    static let feed = URL(string: "https://api.github.com/repos/18c11003/NhipKey/releases?per_page=50")!
    static let maxBytes = 32 * 1024 * 1024
    let version: ReleaseVersion
    let preview: Bool
    var name: String { "NhipKey-" + version.text + "-macOS" }
    var download: URL { URL(string: Self.repository + "/releases/download/v" + version.text + "/" + name + ".zip")! }

    static func select(_ data: Data, current: ReleaseVersion, previews: Bool) throws -> Self? {
        let releases = try JSONDecoder().decode([Release].self, from: data)
        let newer: [Self] = releases.compactMap { item in
            guard !item.draft, previews || !item.prerelease, item.tag_name.first == "v",
                  let version = ReleaseVersion(String(item.tag_name.dropFirst())), version > current else { return nil }
            let package = Self(version: version, preview: item.prerelease)
            let zip = package.name + ".zip"
            let ready = item.assets.filter { $0.state == "uploaded" }
            guard ready.contains(where: { $0.name == zip && (1...maxBytes).contains($0.size) }),
                  ready.contains(where: { $0.name == zip + ".sig" && $0.size == 64 }) else { return nil }
            return package
        }
        return newer.max { $0.version < $1.version }
    }

    static func fetch(_ url: URL, limit: Int) async throws -> Data {
        let session = URLSession(configuration: .ephemeral)
        defer { session.invalidateAndCancel() }
        var request = URLRequest(url: url, timeoutInterval: 45)
        request.setValue("NhipKey-Studio", forHTTPHeaderField: "User-Agent")
        let (bytes, response) = try await session.bytes(for: request)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200,
              http.url?.scheme == "https", let host = http.url?.host,
              ["api.github.com","github.com"].contains(host) || host.hasSuffix(".githubusercontent.com"),
              response.expectedContentLength <= limit else {
            throw Failure("Không tải được bản phát hành từ GitHub. Hãy thử lại sau.")
        }
        var result = Data()
        for try await byte in bytes {
            guard result.count < limit else { throw Failure("Dữ liệu tải về quá lớn.") }
            result.append(byte)
        }
        return result
    }

    func verify(_ archive: Data, signature: Data, pin: URL) throws {
        let key = try String(contentsOf: pin, encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
        guard archive.count <= Self.maxBytes, signature.count == 64, let bytes = Data(base64Encoded: key),
              let publicKey = try? Curve25519.Signing.PublicKey(rawRepresentation: bytes),
              publicKey.isValidSignature(signature, for: archive) else {
            throw Failure("Chữ ký cập nhật không hợp lệ. Đã giữ nguyên phiên bản hiện tại.")
        }
    }

    private func validate(_ url: URL, id: String, executable: String, target: Bool) throws {
        guard try url.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink != true,
              let info = try PropertyListSerialization.propertyList(
                from: Data(contentsOf: url.appendingPathComponent("Contents/Info.plist")), format: nil) as? [String: Any],
              info["CFBundleIdentifier"] as? String == id, info["CFBundleExecutable"] as? String == executable,
              let text = info["CFBundleShortVersionString"] as? String, let found = ReleaseVersion(text),
              target ? found == version : found < version else {
            throw Failure("Sai ứng dụng, sai phiên bản hoặc bản mới đã được cài.")
        }
        var code: SecStaticCode?
        guard SecStaticCodeCreateWithPath(url as CFURL, [], &code) == errSecSuccess, let code,
              SecStaticCodeCheckValidity(code, SecCSFlags(rawValue: kSecCSCheckAllArchitectures), nil) == errSecSuccess else {
            throw Failure("Không xác minh được ứng dụng trong gói cập nhật.")
        }
    }

    // Only called after signature verification. Stage both apps on the same
    // volume as their destinations, and keep complete backups across launches.
    func install(_ archive: Data, signature: Data, pin: URL, studio: URL, keyboard: URL, backups: URL) throws {
        try verify(archive, signature: signature, pin: pin)
        let fm = FileManager.default
        let work = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: work, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer { try? fm.removeItem(at: work) }
        let zip = work.appendingPathComponent(name + ".zip")
        try archive.write(to: zip, options: .atomic)
        let ditto = Process()
        ditto.executableURL = URL(fileURLWithPath: "/usr/bin/ditto")
        ditto.arguments = ["-x", "-k", zip.path, work.path]
        try ditto.run()
        ditto.waitUntilExit()
        guard ditto.terminationStatus == 0 else { throw Failure("Không giải nén được bản cập nhật.") }
        let app = work.appendingPathComponent(name + "/NhipKey Studio.app")
        let input = app.appendingPathComponent("Contents/Helpers/NhipKey.app")
        try validate(app, id: KeyboardOptions.studioID, executable: "NhipKeyStudio", target: true)
        try validate(input, id: InputInstaller.identifier, executable: "NhipKey", target: true)
        try validate(studio, id: KeyboardOptions.studioID, executable: "NhipKeyStudio", target: false)
        var pairs = [(app, studio)]
        if fm.fileExists(atPath: keyboard.path) {
            try validate(keyboard, id: InputInstaller.identifier, executable: "NhipKey", target: false)
            pairs.insert((input, keyboard), at: 0)
        }
        let backup = backups.appendingPathComponent("Before-" + version.text + "-" + UUID().uuidString)
        try fm.createDirectory(at: backup, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        var staged = [(URL, URL, URL)]()
        var stagingDirs = [URL]()
        defer { for dir in stagingDirs { try? fm.removeItem(at: dir) } }
        for (source, dest) in pairs {
            let saved = backup.appendingPathComponent(dest.lastPathComponent)
            try fm.copyItem(at: dest, to: saved)
            let dir = try fm.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: dest, create: true)
            stagingDirs.append(dir)
            let temp = dir.appendingPathComponent(dest.lastPathComponent)
            try fm.copyItem(at: source, to: temp)
            staged.append((temp, dest, saved))
        }
        var done = [(URL, URL)]()
        do {
            for (new, old, saved) in staged {
                _ = try fm.replaceItemAt(old, withItemAt: new)
                done.append((old, saved))
            }
        } catch {
            for (old, saved) in done.reversed() {
                do {
                    let restore = work.appendingPathComponent(old.lastPathComponent)
                    try fm.copyItem(at: saved, to: restore)
                    _ = try fm.replaceItemAt(old, withItemAt: restore)
                } catch { throw Failure("Cần khôi phục thủ công từ " + backup.path) }
            }
            throw error
        }
    }
}
