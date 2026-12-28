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
    private var observing = false
    private var retry: DispatchWorkItem?
    private var retryDelay: TimeInterval = 0.5
    private var pending = false
    private var requested = false
    private let queue = DispatchQueue(label: "NhipKey.terminalFocus", qos: .userInitiated)
    var changed: ((TypingPreferences.Focus) -> Void)?

    // Swift builds on older SDKs must also request the narrow scope when
    // running on 27.3+. The option key is kAXTrustedCheckOptionTargetBundleIdentifier.
    static func authorized(for target: String, prompt: Bool = false) -> Bool {
        guard TypingPreferences.codeApps.contains(target) else { return false }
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
        retry?.cancel()
        retry = nil
        retryDelay = 0.5
        observing = false
        detach()
        process = pid
        pending = false
        requested = false
        changed?(.editor)
        guard let pid, let target = NSRunningApplication(processIdentifier: pid)?.bundleIdentifier,
              Self.authorized(for: target) else { process = nil; return }
        // Electron may be frontmost before its accessibility tree is ready.
        // Until an actual notification arrives, check at 60 Hz while Code is frontmost.
        prepareAccessibility(pid)
        scheduleSamples()
        attach(pid)
        sample()
    }

    // Electron can accept focus subscriptions before exposing the renderer's
    // DOM classes. Request its accessibility tree even without a screen reader.
    private func prepareAccessibility(_ pid: pid_t, attempt: Int = 0) {
        guard process == pid, NSWorkspace.shared.frontmostApplication?.processIdentifier == pid else { return }
        let ticket = generation
        queue.async { [weak self] in
            let app = AXUIElementCreateApplication(pid)
            AXUIElementSetMessagingTimeout(app, 0.05)
            let key = "AXManualAccessibility" as CFString
            var enabled: CFTypeRef?
            if AXUIElementCopyAttributeValue(app, key, &enabled) == .success, enabled as? Bool == true { return }
            let result = AXUIElementSetAttributeValue(app, key, kCFBooleanTrue)
            guard result != .success, result != .apiDisabled, attempt < 3 else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5 * Double(attempt + 1)) { [weak self] in
                guard let self, self.generation == ticket else { return }
                self.prepareAccessibility(pid, attempt: attempt + 1)
            }
        }
    }

    private func detach() {
        if let observer {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(observer), .commonModes)
        }
        observer = nil
    }

    private func attach(_ pid: pid_t) {
        let ticket = generation
        var source: AXObserver?
        let status = AXObserverCreate(pid, { _, _, _, context in
            guard let context else { return }
            Unmanaged<TerminalFocus>.fromOpaque(context).takeUnretainedValue().focusChanged()
        }, &source)
        if status == .success, let source {
            let app = AXUIElementCreateApplication(pid)
            AXUIElementSetMessagingTimeout(app, 0.05)
            let result = AXObserverAddNotification(source, app, kAXFocusedUIElementChangedNotification as CFString,
                                                   Unmanaged.passUnretained(self).toOpaque())
            if result == .success {
                observer = source
                CFRunLoopAddSource(CFRunLoopGetMain(), AXObserverGetRunLoopSource(source), .commonModes)
                return
            }
            if result == .apiDisabled,
               let id = NSRunningApplication(processIdentifier: pid)?.bundleIdentifier,
               !Self.authorized(for: id) {
                follow(nil)
                return
            }
        }
        // A failed first subscription must not leave Code in slow polling mode.
        let task = DispatchWorkItem { [weak self] in
            guard let self, self.generation == ticket, self.process == pid else { return }
            self.attach(pid)
        }
        retry = task
        DispatchQueue.main.asyncAfter(deadline: .now() + retryDelay, execute: task)
        retryDelay = min(8, retryDelay * 2)
    }

    private func scheduleSamples() {
        timer?.invalidate()
        let interval = observing ? 0.5 : 1.0 / 60
        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            // Polls must not invalidate an in-flight focus event on a busy client.
            guard let self, !self.pending else { return }
            self.sample()
        }
        self.timer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func focusChanged() {
        if !observing {
            observing = true
            scheduleSamples()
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
            let match = Self.focus(pid)
            DispatchQueue.main.async { [weak self] in
                guard let self, ticket == self.generation else { return }
                self.pending = false
                if self.requested {
                    self.requested = false
                    self.sample()
                } else if let match {
                    self.changed?(match)
                }
            }
        }
    }

    // A timeout during fast input is not evidence that focus moved to the editor.
    private static func focus(_ pid: pid_t) -> TypingPreferences.Focus? {
        let app = AXUIElementCreateApplication(pid)
        AXUIElementSetMessagingTimeout(app, 0.05)
        var focused: CFTypeRef?
        let focusResult = AXUIElementCopyAttributeValue(app, kAXFocusedUIElementAttribute as CFString, &focused)
        guard focusResult != .cannotComplete else { return nil }
        guard focusResult == .success,
              let focused, CFGetTypeID(focused) == AXUIElementGetTypeID() else { return .editor }
        var field = focused as! AXUIElement
        // Monaco often puts the identifying class on a container.
        for _ in 0..<7 {
            AXUIElementSetMessagingTimeout(field, 0.05)
            var classes: CFTypeRef?
            let result = AXUIElementCopyAttributeValue(field, "AXDOMClassList" as CFString, &classes)
            guard result != .cannotComplete else { return nil }
            if let list = classes as? [String] {
                let match = TypingPreferences.Focus.classify(list)
                if match != .editor { return match }
            }
            var parent: CFTypeRef?
            let status = AXUIElementCopyAttributeValue(field, kAXParentAttribute as CFString, &parent)
            guard status != .cannotComplete else { return nil }
            guard status == .success, let parent, CFGetTypeID(parent) == AXUIElementGetTypeID() else { break }
            field = parent as! AXUIElement
        }
        return .editor
    }
}
