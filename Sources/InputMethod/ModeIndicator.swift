// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import InputMethodKit

/// A transient, click-through badge. Never changes the key window.
final class ModeIndicator {
    private let panel = NSPanel(contentRect: NSRect(x: 0, y: 0, width: 46, height: 27),
                                styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
    private let label = NSTextField(labelWithString: "")
    private var dismissal: Timer?

    init() {
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.level = .popUpMenu
        panel.ignoresMouseEvents = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient, .ignoresCycle]
        let view = panel.contentView!
        view.wantsLayer = true
        view.layer?.cornerRadius = 9
        label.font = .monospacedSystemFont(ofSize: 13, weight: .bold)
        label.textColor = .white
        label.alignment = .center
        label.frame = NSRect(x: 0, y: 5, width: 46, height: 18)
        view.addSubview(label)
    }

    func hide() {
        dismissal?.invalidate()
        dismissal = nil
        panel.orderOut(nil)
    }

    func show(english: Bool, client: IMKTextInput?) {
        var rect = NSRect.zero
        if let client {
            let range = client.selectedRange()
            if range.location != NSNotFound {
                _ = client.attributes(forCharacterIndex: range.location, lineHeightRectangle: &rect)
            }
        }
        let screen = NSScreen.screens.first { rect.height > 0 && rect.height < 180 && $0.frame.intersects(rect) }
        let pointer = NSEvent.mouseLocation
        guard let frame = (screen ?? NSScreen.screens.first { $0.frame.contains(pointer) })?.visibleFrame else { return }
        let anchor = screen == nil ? NSRect(origin: pointer, size: .zero) : rect
        let x = min(max(frame.minX + 4, anchor.minX + 8), frame.maxX - 50)
        let y = anchor.minY - 34 < frame.minY ? min(frame.maxY - 31, anchor.maxY + 6) : anchor.minY - 34
        label.stringValue = english ? "EN" : "VI"
        let color = english ? NSColor(red: 0.20, green: 0.26, blue: 0.43, alpha: 0.96)
                            : NSColor(red: 0.02, green: 0.43, blue: 0.38, alpha: 0.96)
        panel.contentView?.layer?.backgroundColor = color.cgColor
        panel.setFrameOrigin(NSPoint(x: x, y: y))
        panel.orderFrontRegardless()
        dismissal?.invalidate()
        dismissal = Timer.scheduledTimer(withTimeInterval: 0.65, repeats: false) { [weak self] _ in self?.hide() }
    }
}
