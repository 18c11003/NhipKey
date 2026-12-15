// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import AppKit
import ApplicationServices

/// Observe only the frontmost Code process and only while explicitly enabled.
/// Never ask for AXValue, a selection, a title or the terminal's accessible name.
final class TerminalFocus {
    private var observer: AXObserver?
    private var timer: Timer?
    private var process: pid_t?
    private var generation = 0
    private var pending = false
    private var requested = false
    private let queue = DispatchQueue(label: "NhipKey.terminalFocus", qos: .userInitiated)
    var changed: ((Bool) -> Void)?

    // Swift builds on older SDKs must also request the narrow scope when
    // running on 27.3+. The option key is kAXTrustedCheckOptionTargetBundleIdentifier.
    static func authorized(for target: String, prompt: Bool = false) -> Bool {
        guard target == "com.microsoft.VSCode" || target == "com.microsoft.VSCodeInsiders" else { return false }
        var options: [String: Any] = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: prompt]
        if #available(macOS 27.3, *) {
            options["AXTrustedCheckOptionTargetBundleIdentifier"] = target
        }
        return AXIsProcessTrustedWithOptions(options as CFDictionary)
    }

    func follow(_ pid: pid_t?) {
        guard process != pid else { return }
        generation &+= 1
        timer?.invalidate()
        timer = nil
        if let observer {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .commonModes)
        }
        observer = nil
        process = pid
        pending = false
        requested = false
        changed?(false)
        guard let pid, let target = NSRunningApplication(processIdentifier: pid)?.bundleIdentifier,
              Self.authorized(for: target) else { process = nil; return }
        var source: AXObserver?
        let status = AXObserverCreate(pid, { _, _, _, context in
            guard let context else { return }
            Unmanaged<TerminalFocus>.fromOpaque(context).takeUnretainedValue().sample()
        }, &source)
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.05)
        if status == .success, let source,
           AXObserverAddNotification(source, app, kAXFocusedUIElementChangedNotification as CFString,
                                     Unmanaged.passUnretained(self).toOpaque()) == .success {
            observer = source
            CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(source), .commonModes)
        }
        // Recover from dropped notifications and accessibility tree startup.
        timer = Timer.scheduledTimer(withTimeInterval: observer == nil ? 0.12 : 0.5, repeats: true) {
            [weak self] _ in self?.sample()
        }
        sample()
    }

    deinit {
        changed = nil
        follow(nil)
    }

    private func sample() {
        guard let pid = process else { return }
        if pending { requested = true; return }
        pending = true
        let ticket = generation
        queue.async { [weak self] in
            let match = Self.isTerminal(pid)
            DispatchQueue.main.async { [weak self] in
                guard let self, ticket == self.generation else { return }
                self.pending = false
                if self.requested {
                    self.requested = false
                    self.sample()
                } else {
                    self.changed?(match)
                }
            }
        }
    }

    private static func isTerminal(_ pid: pid_t) -> Bool {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.05)
        var focused: CFTypeRef?
        guard AXUIElementCopyAttributeValue(app, kAXFocusedUIElementAttribute as CFString, &focused) == .success,
              let focused, CFGetTypeID(focused) == AXUIElementGetTypeID() else { return false }
        let field = focused as! AXUIElement
        AXUIElementSetMessagingTimeout(field, 0.05)
        var classes: CFTypeRef?
        guard AXUIElementCopyAttributeValue(field, "AXDOMClassList" as CFString, &classes) == .success,
              let list = classes as? [String] else { return false }
        return list.contains("xterm-helper-textarea")
    }
}
