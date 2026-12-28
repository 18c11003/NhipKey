// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI

enum SectionPage: String, CaseIterable {
    case setup = "Bắt đầu"
    case general = "Cài đặt chung"
    case productivity = "Tiện ích nhanh"
    case rescue = "Cứu văn bản"
    case smartTyping = "Smart Typing"
    case apps = "Ứng dụng"
    case compatibility = "Tương thích"
    case shortcut = "Phím tắt"
    case macros = "Gõ tắt & macro"
    case dictionary = "Từ điển cá nhân"
    case lab = "Typing Lab"
    case preview = "Gõ thử"
    case updates = "Cập nhật"

    var style: (String, Color) {
        switch self {
        case .productivity: return ("square.grid.2x2", .pink)
        case .rescue: return ("text.badge.checkmark", .teal)
        case .smartTyping: return ("wand.and.stars", .blue)
        case .setup: return ("sparkles", .teal)
        case .compatibility: return ("slider.horizontal.3", .cyan)
        case .apps: return ("square.grid.2x2.fill", .indigo)
        case .updates: return ("arrow.triangle.2.circlepath", .green)
        case .general: return ("gearshape.fill", .gray)
        case .shortcut: return ("command", .blue)
        case .macros: return ("text.badge.plus", .orange)
        case .dictionary: return ("book.closed.fill", .purple)
        case .lab: return ("speedometer", .blue)
        case .preview: return ("keyboard", .teal)
        }
    }
}

private struct SidebarMaterial: NSViewRepresentable {
    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = .sidebar
        view.blendingMode = .behindWindow
        return view
    }
    func updateNSView(_ view: NSVisualEffectView, context: Context) {}
}

extension View {
    func panel() -> some View {
        self.padding(.horizontal, 16).padding(.vertical, 5)
            .background(Color(nsColor: .controlBackgroundColor).opacity(0.78), in: RoundedRectangle(cornerRadius: 13))
            .overlay(RoundedRectangle(cornerRadius: 13).stroke(.primary.opacity(0.085)))
    }
}

struct SettingsView: View {
    @ObservedObject var model: StudioModel
    private let brand = Color(red: 0.04, green: 0.48, blue: 0.44)

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Divider()
            VStack(alignment: .leading, spacing: 20) {
                Text(model.page.rawValue).font(.system(size: 25, weight: .bold))
                switch model.page {
                case .productivity: ProductivityView(studio: model, tools: model.productivity)
                case .rescue: RescueView(model: model.rescue)
                case .smartTyping: ScrollView { smartTyping.padding(.trailing, 8) }
                case .setup: SetupView(model: model)
                case .apps: AppProfiles(model: model)
                case .compatibility: CompatibilityView(model: model)
                case .updates: UpdatesView(updater: model.updater)
                case .general: general
                case .shortcut: shortcuts
                case .macros: MacroList(model: model)
                case .dictionary: ScrollView { PersonalRules(model: model).padding(.trailing, 8) }
                case .lab: TypingLab()
                case .preview: StudioView(model: model)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 30).padding(.top, 38).padding(.bottom, 24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .frame(width: 874, height: 611)
        .background(Color(nsColor: .windowBackgroundColor))
        .tint(brand)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            model.refresh()
        }
        .onReceive(DistributedNotificationCenter.default().publisher(for: KeyboardOptions.showSettings)) { _ in
            if model.editingMacro == nil && model.profile == nil { model.page = .general }
        }
        .alert("NhipKey Studio", isPresented: Binding(get: { !model.feedback.isEmpty },
                set: { if !$0 { model.feedback = "" } })) {
            Button("Đóng", role: .cancel) { model.feedback = "" }
        } message: { Text(model.feedback) }
        .alert("NhipKey", isPresented: $model.showingResult) {
            if model.installed { Button("Mở Bàn phím…") { model.keyboardSettings() } }
            Button("Đóng", role: .cancel) {}
        } message: { Text(model.message) }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 9) {
                Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 45, height: 45)
                VStack(alignment: .leading, spacing: 1) {
                    Text("NhipKey").font(.system(size: 19, weight: .bold, design: .rounded))
                    Text("Studio").font(.callout).foregroundStyle(.secondary)
                }
            }.padding(.leading, 5).padding(.bottom, 12)
            Button { LearningWindow.shared.show() } label: {
                HStack {
                    Image(systemName: "graduationcap.fill")
                    Text("English Mastery").fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                }
                .padding(.horizontal, 10).frame(height: 32).foregroundStyle(.white)
                .background(brand.gradient, in: RoundedRectangle(cornerRadius: 9))
            }.buttonStyle(.plain).accessibilityLabel("English Mastery").help("English Mastery (⇧⌘L)")
            ForEach(SectionPage.allCases, id: \.self) { page in
                Button { model.page = page } label: {
                    HStack(spacing: 10) {
                        Image(systemName: page.style.0).font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white).frame(width: 24, height: 24)
                            .background(page.style.1.gradient, in: RoundedRectangle(cornerRadius: 6))
                        Text(page.rawValue).fontWeight(model.page == page ? .semibold : .regular)
                        Spacer()
                    }
                    .padding(.horizontal, 10).frame(height: 30)
                    .background(model.page == page ? Color.primary.opacity(0.095) : .clear,
                                in: RoundedRectangle(cornerRadius: 9))
                    .contentShape(Rectangle())
                }.buttonStyle(.plain).accessibilityAddTraits(model.page == page ? .isSelected : [])
            }
            Spacer()
            Divider()
            HStack {
                Text("NhipKey " + (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""))
                Spacer()
                Button { model.keyboardSettings() } label: { Image(systemName: "keyboard") }
                    .buttonStyle(.plain).help("Mở Bàn phím trong Cài đặt hệ thống")
            }.font(.callout).foregroundStyle(.secondary).padding(10)
        }.padding(.horizontal, 12).padding(.top, 43).padding(.bottom, 11)
            .frame(width: 207).background(SidebarMaterial().ignoresSafeArea())
    }

    private func option(_ title: String, _ detail: String, key: String, inverted: Bool = true) -> some View {
        let value = model.keyboard.bool(forKey: key) != inverted
        return HStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                Text(detail).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            Toggle(title, isOn: Binding(get: { value }, set: { newValue in
                model.keyboard.set(newValue != inverted, forKey: key)
                model.revision += 1
                KeyboardOptions.notify(model.keyboard)
            })).labelsHidden().toggleStyle(.switch).controlSize(.small)
        }.padding(.vertical, 11)
    }

    private var layoutPicker: some View {
        let shared = model.keyboard.bool(forKey: "disableAppMemory")
        let key = shared ? "sharedLayout" : "layout"
        let layout = model.keyboard.string(forKey: key) ?? model.keyboard.string(forKey: "layout") ?? Layout.telex.rawValue
        return HStack {
            Text(shared ? "Kiểu gõ chung" : "Kiểu gõ mặc định")
            Spacer()
            Picker("Kiểu gõ", selection: Binding(get: { layout }, set: { value in
                model.keyboard.set(value, forKey: key)
                model.revision += 1
                KeyboardOptions.notify(model.keyboard)
            })) {
                ForEach(Layout.allCases, id: \.self) { Text($0.rawValue).tag($0.rawValue) }
            }.labelsHidden().pickerStyle(.segmented).frame(width: 163)
        }.padding(.vertical, 10)
    }

    private func tone(_ pair: String, _ classic: String, _ modern: String) -> some View {
        let key = "toneOverrides"
        let rules = model.keyboard.dictionary(forKey: key) as? [String: Bool] ?? [:]
        let sample = model.keyboard.bool(forKey: "modern") ? modern : classic
        return HStack {
            Text(pair.uppercased()).monospaced().fontWeight(.medium)
            Spacer()
            Picker("Đặt dấu " + pair, selection: Binding(get: { rules[pair] }, set: { value in
                var current = model.keyboard.dictionary(forKey: key) as? [String: Bool] ?? [:]
                current[pair] = value
                model.keyboard.set(current, forKey: key)
                KeyboardOptions.notify(model.keyboard)
                model.revision += 1
            })) {
                Text("Chung · " + sample).tag(Bool?.none)
                Text(classic).tag(Optional(false))
                Text(modern).tag(Optional(true))
            }.labelsHidden().pickerStyle(.segmented).frame(width: 330)
        }.padding(.vertical, 8)
    }

    private var correctionLevel: some View {
        let key = KeyboardOptions.disableToneSpelling
        let level = model.keyboard.bool(forKey: key) ? 0 : model.keyboard.bool(forKey: KeyboardOptions.balancedSpelling) ? 2 : 1
        return Picker("Sửa chính tả", selection: Binding(get: { level }, set: { value in
            model.keyboard.set(value == 0, forKey: key)
            model.keyboard.set(value == 2, forKey: KeyboardOptions.balancedSpelling)
            KeyboardOptions.notify(model.keyboard)
            model.revision += 1
        })) {
            Text("Thủ công").tag(0)
            Text("An toàn").tag(1)
            Text("Cân bằng").tag(2)
        }.pickerStyle(.segmented).padding(.vertical, 10)
    }

    private var smartTyping: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(spacing: 0) {
                option("Gõ một từ tiếng Anh · ⌥ ⇧ Space", "Trong VI, nhấn trước từ cần giữ nguyên rồi gõ ngay. Tự trở về VI khi ngắt từ hoặc dừng 4 giây. Tắt trong terminal.", key: KeyboardOptions.disableLiteralShortcut)
                Divider()
                option("Nhận diện cụm tiếng Anh", "Smart Bilingual với Telex phân biệt “light theme” và “thêm file”, nhận ra “tra từ car” và “queen nghĩa là gì”. Khi gõ không gạch dưới, nhấn Space để chốt cụm hoặc ⇧ Space để giữ tiếng Việt.", key: KeyboardOptions.disableEnglishPhrases)
                Divider()
                option("Ưu tiên từ tiếng Anh đứng riêng", "Mặc định VI ưu tiên cả, quên, ú. Bật để giữ car, queen, us ở đầu câu trong Smart Bilingual và Developer Mode với Telex. Dùng ⇧ Space để chốt tiếng Việt.", key: KeyboardOptions.standaloneEnglish, inverted: false)
                Divider()
                option("Gõ không gạch dưới", "Mặc định trong Safari, Spotlight, Chrome và TextEdit. Chọn từng ứng dụng ở mục Ứng dụng. Chỉ sửa khi xác nhận được chữ và con trỏ.", key: KeyboardOptions.disableInline)
                Divider()
                option("Giảm gạch dưới và tô nền", "Dùng khi gõ không gạch dưới bị tắt hoặc ứng dụng không hỗ trợ.", key: KeyboardOptions.systemComposition)
                Divider()
                correctionLevel
                Text("An toàn sửa “trãi nghiệm”, “sữa lỗi”. Cân bằng còn sửa “giành cho” thành “dành cho” khi gõ trực tiếp. Dùng ⌥ Esc sau Space để hoàn tác. Chọn Thủ công để chỉ duyệt trong Cứu văn bản → Chính tả.")
                    .font(.callout).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading).padding(.bottom, 10)
            }.panel()
            VStack(spacing: 0) {
                option("Tự nhận diện terminal VS Code", "Tắt Terminal Mode thủ công. Cho phép NhipKey truy cập VS Code khi được hỏi. Nếu thiếu quyền, mở menu VI/EN trong VS Code để yêu cầu lại.", key: "autoTerminal", inverted: false)
                Divider()
                option("Nhận diện terminal Cursor và Windsurf", "Thử nghiệm. Dùng menu VI/EN trong từng IDE để yêu cầu quyền. Bật Terminal Mode thủ công nếu nhận diện sai.", key: "additionalEditorFocus", inverted: false)
                Divider()
                option("Nhận diện tìm kiếm và AI Chat", "Cần bật nhận diện terminal của IDE. Khi nhận ra ô tìm kiếm, dùng EN. Ô chat dùng VI song ngữ. Trở về editor để khôi phục cấu hình cũ.", key: "editorZones", inverted: false)
                Divider()
                option("Khôi phục sau Space · ⌥ Esc", "Nhấn ngay sau dấu cách trong vòng 4 giây. Chỉ thay từ khi ứng dụng xác nhận vùng chữ. Tắt trong terminal, VS Code, Cursor, Windsurf và Spotlight.", key: "disableQuickRecovery")
                Divider()
                option("Hiện VI/EN khi đổi ngôn ngữ", "Hiện cạnh dấu nháy trong 0,65 giây. Nếu thiếu vị trí, hiện gần chuột.", key: "hideModeIndicator")
            }.panel()
            Text("Vị trí dấu thanh").font(.headline)
            VStack(spacing: 0) {
                tone("oa", "hòa", "hoà")
                Divider()
                tone("oe", "khỏe", "khoẻ")
                Divider()
                tone("uy", "thủy", "thuỷ")
            }.panel()
            Label("Chung dùng kiểu dấu trong Cài đặt chung. Quy tắc riêng áp dụng cho cả Telex và VNI.", systemImage: "info.circle")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
    }

    private var general: some View {
        VStack(alignment: .leading, spacing: 19) {
            HStack(spacing: 14) {
                Image(systemName: "keyboard.fill").font(.system(size: 25)).foregroundStyle(.white)
                    .frame(width: 48, height: 48).background(brand.gradient, in: RoundedRectangle(cornerRadius: 12))
                VStack(alignment: .leading, spacing: 5) {
                    Text("Bộ gõ tiếng Việt").font(.headline)
                    HStack(spacing: 6) {
                        Circle().fill(model.enabled ? Color.green : .orange).frame(width: 7, height: 7)
                        Text(model.enabled ? "Đã bật nguồn nhập" : (model.installed ? "Cần thêm nguồn nhập" : "Chưa cài đặt"))
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Button(model.installed ? "Cập nhật bộ gõ" : "Cài bộ gõ") {
                    model.perform { try InputInstaller().install() }
                }.buttonStyle(.borderedProminent)
                Menu {
                    Button("Mở Bàn phím…") { model.keyboardSettings() }
                    if model.installed {
                        Button("Gỡ bộ gõ…", role: .destructive) { model.confirmingRemoval = true }
                    }
                } label: { Image(systemName: "ellipsis.circle") }
                .menuStyle(.borderlessButton).menuIndicator(.hidden).fixedSize().accessibilityLabel("Quản lý bộ gõ")
                .confirmationDialog("Gỡ NhipKey khỏi tài khoản này?", isPresented: $model.confirmingRemoval) {
                    Button("Đưa bộ gõ vào Thùng rác", role: .destructive) {
                        model.perform {
                            try InputInstaller().uninstall()
                            return "Đã gỡ bộ gõ. Studio vẫn dùng được."
                        }
                    }
                }
            }.padding(.vertical, 12).panel()
            VStack(alignment: .leading, spacing: 9) {
                Text("Khi nhập văn bản").font(.headline)
                VStack(spacing: 0) {
                    layoutPicker
                    Divider()
                    option("Ghi nhớ theo ứng dụng", "Lưu riêng ngôn ngữ, kiểu gõ và chế độ cho từng ứng dụng.", key: "disableAppMemory")
                    Divider()
                    option("Đặt dấu kiểu mới", "Viết hoà, thuỷ thay cho hòa, thủy.", key: "modern", inverted: false)
                    Divider()
                    option("Khôi phục từ sai cấu trúc", "Trả lại phím gốc khi từ không khớp quy tắc âm tiết.", key: "disableRestore")
                }.panel()
            }
            Button { model.page = .shortcut } label: {
                HStack {
                    Label("Chuyển Việt – Anh", systemImage: "arrow.left.arrow.right")
                    Spacer()
                    Text(model.keyboard.bool(forKey: "disableControlShift") ? "Đã tắt" : model.shortcut.title)
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                }.padding(.vertical, 11).contentShape(Rectangle())
            }.buttonStyle(.plain).panel()
            Label("Mở menu VI/EN trong từng ứng dụng để chọn kiểu gõ và chế độ riêng.",
                  systemImage: "info.circle").font(.callout).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var shortcuts: some View {
        let disabled = model.keyboard.bool(forKey: "disableControlShift")
        return VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 8) {
                Spacer()
                ForEach(model.shortcut.title.components(separatedBy: " + "), id: \.self) { key in
                    Text(key).font(.system(size: 19, weight: .medium, design: .rounded))
                        .padding(.horizontal, 18).frame(minWidth: 56, minHeight: 48)
                        .background(Color(nsColor: .controlBackgroundColor), in: RoundedRectangle(cornerRadius: 10))
                        .shadow(color: .black.opacity(0.16), radius: 1, y: 2)
                }
                Spacer()
            }.padding(.vertical, 22).background(brand.opacity(0.11), in: RoundedRectangle(cornerRadius: 14))
            VStack(spacing: 0) {
                option("Chuyển Việt – Anh", "Dùng khi NhipKey là nguồn nhập đang chọn.", key: "disableControlShift")
                Divider()
                HStack {
                    Picker("Tổ hợp", selection: $model.shortcut.pair) {
                        ForEach(SwitchShortcut.Pair.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    Picker("Phím thêm", selection: $model.shortcut.key) {
                        Text("Không").tag("")
                        Text("Space").tag("Space")
                        Divider()
                        ForEach(SwitchShortcut.keys.keys.sorted().filter { $0 != "Space" }, id: \.self) { Text($0).tag($0) }
                    }
                    Button("Mặc định") { model.shortcut = SwitchShortcut() }
                }.disabled(disabled).padding(.vertical, 13)
            }.panel()
            Text(model.shortcut.key.isEmpty ? "Nhấn rồi thả cả hai phím. Gõ thêm phím khác sẽ huỷ lần chuyển."
                 : "Giữ hai phím bổ trợ rồi nhấn phím thêm theo vị trí bàn phím Mỹ.")
            Text("macOS hoặc ứng dụng có thể dùng tổ hợp này trước NhipKey. Nếu gặp xung đột, hãy chọn tổ hợp khác.")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            option("Giữ Fn để gõ tiếng Anh", "Thả Fn để trở về chế độ đang dùng nếu ứng dụng hỗ trợ.", key: "disableHoldFn").panel()
        }.onChange(of: model.shortcut) { model.save($0, key: KeyboardOptions.shortcut) }
    }
}
