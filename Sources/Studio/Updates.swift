// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

@MainActor
final class StudioUpdater: ObservableObject {
    private let defaults = UserDefaults.standard
    private let interval: TimeInterval = 24 * 60 * 60
    private var timer: Timer?
    let backups = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support/NhipKey/Backups")
    let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.0.0"
    @Published var automatic = !UserDefaults.standard.bool(forKey: "disableChecks") {
        didSet { defaults.set(!automatic, forKey: "disableChecks"); schedule() }
    }
    @Published var previews = !UserDefaults.standard.bool(forKey: "stableOnly") {
        didSet { defaults.set(!previews, forKey: "stableOnly"); available = nil; status = "Đã đổi kênh. Hãy kiểm tra lại." }
    }
    @Published var installAutomatically = UserDefaults.standard.bool(forKey: "autoInstall") {
        didSet { defaults.set(installAutomatically, forKey: "autoInstall") }
    }
    @Published var available: UpdatePackage?
    @Published var busy = false
    @Published var installed = false
    @Published var status = "Kiểm tra các bản phát hành đã ký trên GitHub."
    @Published var last = UserDefaults.standard.object(forKey: "lastCheck") as? Date

    func schedule() {
        timer?.invalidate()
        guard automatic, !installed else { return }
        let elapsed = Date().timeIntervalSince(last ?? .distantPast)
        if elapsed >= interval || elapsed < 0 { check() }
        timer = Timer.scheduledTimer(withTimeInterval: 3600, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.schedule() }
        }
    }

    func check() {
        guard !busy, !installed, let current = ReleaseVersion(version) else { return }
        busy = true
        status = "Đang kiểm tra GitHub…"
        Task {
            do {
                let data = try await UpdatePackage.fetch(UpdatePackage.feed, limit: 2_000_000)
                available = try UpdatePackage.select(data, current: current, previews: previews)
                last = Date()
                defaults.set(last, forKey: "lastCheck")
                status = available == nil ? "Chưa có bản cập nhật đã ký mới hơn trên kênh này." : "Đã có bản cập nhật."
                busy = false
                if automatic && installAutomatically { install() }
            } catch { status = error.localizedDescription; busy = false }
        }
    }

    func install() {
        guard !busy, !installed, let update = available,
              let pin = Bundle.main.url(forResource: "UpdateKey", withExtension: "txt") else { return }
        let studio = Bundle.main.bundleURL
        let destination = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications/NhipKey Studio.app")
        guard studio.standardizedFileURL.path == destination.standardizedFileURL.path else {
            status = "Để cập nhật, đặt NhipKey Studio.app trong thư mục Applications của tài khoản rồi mở lại."
            return
        }
        let keyboard = InputInstaller().destination
        let backups = self.backups
        busy = true
        status = "Đang tải và xác minh bản " + update.version.text + "…"
        Task {
            do {
                let signature = try await UpdatePackage.fetch(update.download.appendingPathExtension("sig"), limit: 64)
                let zip = try await UpdatePackage.fetch(update.download, limit: UpdatePackage.maxBytes)
                try await Task.detached {
                    try update.install(zip, signature: signature, pin: pin, studio: studio, keyboard: keyboard, backups: backups)
                }.value
                installed = true
                available = nil
                timer?.invalidate()
                status = "Đã cài " + update.version.text + ". Mở lại Studio và đăng xuất rồi đăng nhập lại để dùng bộ gõ mới."
            } catch { status = error.localizedDescription }
            busy = false
        }
    }
}

struct UpdatesView: View {
    @ObservedObject var updater: StudioUpdater

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 14) {
                Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 54, height: 54)
                VStack(alignment: .leading, spacing: 4) {
                    Text("NhipKey " + updater.version).font(.title3.bold())
                    Text(updater.last.map { "Lần kiểm tra gần nhất · " + $0.formatted(date: .numeric, time: .shortened) }
                         ?? "Chưa kiểm tra").foregroundStyle(.secondary).font(.callout)
                }
                Spacer()
                if updater.busy { ProgressView().controlSize(.small) }
                Button("Kiểm tra ngay") { updater.check() }.disabled(updater.busy || updater.installed)
            }.padding(.vertical, 9).panel()
            VStack(alignment: .leading, spacing: 12) {
                Toggle("Tự kiểm tra mỗi ngày khi Studio đang mở", isOn: $updater.automatic)
                Divider()
                Toggle("Nhận cả bản thử nghiệm", isOn: $updater.previews)
                Divider()
                Toggle("Tự tải và cài bản cập nhật đã ký", isOn: $updater.installAutomatically)
                    .disabled(!updater.automatic)
            }.toggleStyle(.switch).padding(.vertical, 10).panel().disabled(updater.busy || updater.installed)
            Text(updater.status).fixedSize(horizontal: false, vertical: true)
            if let update = updater.available {
                HStack {
                    Text("v" + update.version.text + (update.preview ? " · Thử nghiệm" : " · Ổn định")).font(.headline)
                    Spacer()
                    Link("Xem thay đổi", destination: URL(string: UpdatePackage.repository + "/releases/tag/v" + update.version.text)!)
                    Button("Tải và cài") { updater.install() }.buttonStyle(.borderedProminent).disabled(updater.busy)
                }
            }
            Text("Studio chỉ liên hệ GitHub để tìm và tải bản mới. Ứng dụng xác minh chữ ký trước khi giải nén và sao lưu bản hiện tại. Bộ gõ không gửi nội dung bạn nhập.")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            if FileManager.default.fileExists(atPath: updater.backups.path) {
                Button("Mở thư mục sao lưu") { NSWorkspace.shared.open(updater.backups) }
            }
        }
    }
}
