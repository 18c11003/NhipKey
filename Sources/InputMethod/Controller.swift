// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Cocoa
import InputMethodKit

@objc(NhipKeyController)
final class NhipKeyController: IMKInputController {
    private lazy var session: InputSession = {
        let input = InputSession()
        input.recoveredWord = { [weak self] word in
            guard let self, let id = self.appID else { return }
            self.bar.suggest(word, in: id)
        }
        return input
    }()
    private var chord = ControlShift()
    private var bar: ModeBar { .shared }
    private var surface = TextClient.standard
    private(set) var appID: String? {
        didSet { surface = TextClient(appID) }
    }

    override func activateServer(_ sender: Any!) {
        super.activateServer(sender)
        chord = ControlShift()
        let nextID = client()?.bundleIdentifier() ?? NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        if nextID != appID || surface == .spotlight { session.reset() }
        appID = nextID
        bar.preferences.reloadExceptions()
        bar.activate(self)
    }

    override func recognizedEvents(_ sender: Any!) -> Int {
        Int(NSEvent.EventTypeMask([.keyDown, .flagsChanged, .leftMouseDown, .rightMouseDown, .otherMouseDown]).rawValue)
    }

    override func handle(_ event: NSEvent!, client sender: Any!) -> Bool {
        guard let event, let input = client() else { return false }
        if appID == nil {
            appID = input.bundleIdentifier() ?? NSWorkspace.shared.frontmostApplication?.bundleIdentifier
            bar.activate(self)
        }
        let prefs = bar.preferences
        switch event.type {
        case .flagsChanged:
            // Some editors consume the first Command shortcut to close an
            // inline composition. Finish before the shortcut key arrives.
            if event.modifierFlags.contains(.command) { session.commit(input) }
            // System shortcuts can consume a key before IMK gets it. Only
            // compare the count of key-downs, without reading other keys.
            let count = CGEventSource.counterForEventType(.combinedSessionState, eventType: .keyDown)
            if prefs.shortcutEnabled, prefs.shortcut.key.isEmpty,
               chord.changed(event.modifierFlags, keyDownCount: count, pair: prefs.shortcut.pair.flags) {
                bar.perform(.language, in: appID)
            }
            return false
        case .keyDown:
            chord.cancel()
            if prefs.shortcutEnabled, prefs.shortcut.matches(event) {
                if !event.isARepeat { bar.perform(.language, in: appID) }
                return true
            }
            let temporaryEnglish = prefs.holdFn && event.modifierFlags.contains(.function)
            return session.handle(event, client: input, settings: prefs.composer(in: appID),
                                  direct: temporaryEnglish || prefs.english(in: appID),
                                  macros: prefs.macros(in: appID), guarded: prefs.guardComposition(in: appID),
                                  deferredRanges: surface == .chromium, checkSelection: surface != .chromium,
                                  mixedNormalization: surface == .word,
                                  quietComposition: prefs.quietComposition, inlineTyping: prefs.inlineTyping(in: appID),
                                  completesSearch: appID == "com.apple.Safari" || appID == "com.apple.SafariTechnologyPreview" ||
                                      appID == "com.google.Chrome" || appID == "com.google.Chrome.beta",
                                  searchPanel: surface == .spotlight, quickRecovery: prefs.quickRecovery && surface != .spotlight &&
                                      !prefs.isTerminal(appID ?? "") &&
                                      !TypingPreferences.codeApps.contains(appID ?? ""),
                                  allowLiteralShortcut: prefs.literalShortcut && !prefs.isTerminal(appID ?? "") &&
                                      !prefs.terminalMode(in: appID))
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            chord.cancel()
            finishWord()
            session.reset()
            return false
        default: return false
        }
    }

    // Focus has already moved. Never commit the old word into the new field.
    func discardContext() {
        chord = ControlShift()
        session.reset()
    }

    func finishWord() {
        chord = ControlShift()
        session.commit(client())
    }

    override func commitComposition(_ sender: Any!) { session.commit(client()) }

    override func cancelComposition() {
        // Spotlight can cancel a query as its panel disappears. Never reinsert
        // the original query into a closing panel. A typed Esc is handled in-session.
        if surface == .spotlight { session.reset() }
        else { session.commit(client(), original: true) }
    }

    override func deactivateServer(_ sender: Any!) {
        finishWord()
        bar.deactivate(self)
        appID = nil
        super.deactivateServer(sender)
    }

    override func menu() -> NSMenu! {
        let menu = NSMenu()
        bar.populate(menu, for: appID, target: self)
        return menu
    }

    // IMK dispatches menu commands to the active input controller.
    @objc private func allowTerminal(_ sender: Any?) { bar.requestAccess(in: appID) }
    @objc private func terminal(_ sender: Any?) { bar.perform(.terminal, in: appID) }
    @objc private func smart(_ sender: Any?) { bar.perform(.smart, in: appID) }
    @objc private func developer(_ sender: Any?) { bar.perform(.developer, in: appID) }
    @objc private func vietnamese(_ sender: Any?) { bar.perform(.vietnamese, in: appID) }
    @objc private func holdFn(_ sender: Any?) { bar.perform(.holdFn, in: appID) }
    @objc private func language(_ sender: Any?) { bar.perform(.language, in: appID) }
    @objc private func telex(_ sender: Any?) { bar.perform(.telex, in: appID) }
    @objc private func vni(_ sender: Any?) { bar.perform(.vni, in: appID) }
    @objc private func memory(_ sender: Any?) { bar.perform(.memory, in: appID) }
    @objc private func shortcut(_ sender: Any?) { bar.perform(.shortcut, in: appID) }
    @objc private func modern(_ sender: Any?) { bar.perform(.modern, in: appID) }
    @objc private func restore(_ sender: Any?) { bar.perform(.restore, in: appID) }
    @objc private func settings(_ sender: Any?) { bar.openSettings(sender) }
    @objc private func license(_ sender: Any?) { bar.perform(.license, in: appID) }
}
