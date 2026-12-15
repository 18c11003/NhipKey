// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import AppKit

/// One toggle on release of both modifiers, in either order.
struct ControlShift {
    private static let pair: NSEvent.ModifierFlags = [.control, .shift]
    private var armedAt: UInt32?
    private var cancelled = false

    mutating func cancel() {
        if armedAt != nil { cancelled = true }
    }

    mutating func changed(_ flags: NSEvent.ModifierFlags, keyDownCount: UInt32) -> Bool {
        let held = flags.intersection(Self.pair)
        if !flags.isDisjoint(with: [.command, .option, .function]) { cancelled = true }
        if held.isEmpty {
            defer { self = Self() }
            return !cancelled && armedAt == keyDownCount
        }
        if held == Self.pair && armedAt == nil { armedAt = keyDownCount }
        return false
    }
}
