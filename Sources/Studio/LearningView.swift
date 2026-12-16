// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI
import WebKit
import PDFKit
import AVFoundation
import UniformTypeIdentifiers

// Services and the Studio button share one progress writer and one lesson.
@MainActor final class LearningWindow: NSObject, NSWindowDelegate {
    static let shared = LearningWindow()
    private var window: NSWindow?
    private var bridge: LearningView.Bridge?

    func show(_ word: String? = nil) {
        if window == nil {
            let controller = LearningView.Bridge()
            let panel = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 960, height: 780),
                                 styleMask: [.titled, .resizable, .closable, .miniaturizable],
                                 backing: .buffered, defer: false)
            panel.title = "NhipKey · English Mastery"
            panel.contentMinSize = NSSize(width: 740, height: 600)
            panel.isRestorable = false
            panel.isReleasedWhenClosed = false
            panel.delegate = self
            panel.contentView = LearningView.makeWeb(controller)
            panel.center()
            window = panel
            bridge = controller
        }
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
        if let word, let web = window?.contentView as? WKWebView {
            bridge?.lookup(word, in: web)
        }
    }

    func windowWillClose(_ notification: Notification) {
        if let web = window?.contentView as? WKWebView, let bridge {
            LearningView.dismantleNSView(web, coordinator: bridge)
        }
        window = nil
        bridge = nil
    }
}

@MainActor enum LearningView {
    static func dismantleNSView(_ view: WKWebView, coordinator: Bridge) {
        view.configuration.userContentController.removeScriptMessageHandler(forName: "nhipLearn")
        coordinator.voice.discard()
        coordinator.speech.stopSpeaking(at: .immediate)
    }

    // Load the same static lessons as Pages, exclusively from the signed bundle.
    static func makeWeb(_ bridge: Bridge) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .nonPersistent()
        let controller = config.userContentController
        controller.add(bridge, name: "nhipLearn")
        bridge.injectProgress(into: controller)
        let view = WKWebView(frame: .zero, configuration: config)
        view.navigationDelegate = bridge
        view.uiDelegate = bridge
        view.loadFileURL(bridge.page, allowingReadAccessTo: bridge.page.deletingLastPathComponent())
        return view
    }

    @MainActor final class Bridge: NSObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler, AVSpeechSynthesizerDelegate {
        static let key = "learnProgress.v1"
        let page = Bundle.main.bundleURL.appendingPathComponent("Contents/Resources/Learn/index.html")
        let speech = AVSpeechSynthesizer()
        let voice = VoicePractice()

        private var pendingLookup: String?
        private var ready = false

        func lookup(_ word: String, in web: WKWebView) {
            guard ready, web.url?.standardizedFileURL == page.standardizedFileURL else {
                pendingLookup = word
                return
            }
            web.callAsyncJavaScript("window.quickLookup(word)", arguments: ["word": word],
                                    in: nil, in: .page, completionHandler: nil)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            ready = true
            if let word = pendingLookup {
                pendingLookup = nil
                lookup(word, in: webView)
            }
        }

        private weak var player: WKWebView?
        private var active: AVSpeechUtterance?

        nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
            let id = ObjectIdentifier(utterance)
            Task { @MainActor [weak self] in
                guard let self, let current = self.active, ObjectIdentifier(current) == id else { return }
                self.active = nil
                _ = try? await self.player?.evaluateJavaScript("speechEnded()")
            }
        }

        nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer,
            willSpeakRangeOfSpeechString characterRange: NSRange, utterance: AVSpeechUtterance) {
            let id = ObjectIdentifier(utterance)
            Task { @MainActor [weak self] in
                guard let self, let current = self.active, ObjectIdentifier(current) == id else { return }
                _ = try? await self.player?.evaluateJavaScript("highlightSpeech(\(characterRange.location))")
            }
        }

        func injectProgress(into controller: WKUserContentController) {
            controller.removeAllUserScripts()
            let progress = UserDefaults.standard.string(forKey: Bridge.key) ?? ""
            if let data = try? JSONEncoder().encode(progress), let literal = String(data: data, encoding: .utf8) {
                controller.addUserScript(WKUserScript(source: "window.nhipProgress = \(literal)",
                                                      injectionTime: .atDocumentStart, forMainFrameOnly: true))
            }
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            decisionHandler(action.targetFrame?.isMainFrame == true &&
                            action.request.url?.standardizedFileURL == page.standardizedFileURL ? .allow : .cancel)
        }

        func webView(_ webView: WKWebView, runOpenPanelWith parameters: WKOpenPanelParameters,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping ([URL]?) -> Void) {
            guard frame.isMainFrame, webView.url?.standardizedFileURL == page.standardizedFileURL,
                  let window = webView.window, window.attachedSheet == nil else { completionHandler(nil); return }
            let panel = NSOpenPanel()
            panel.allowedContentTypes = [.json, .commaSeparatedText, .mp3, .wav, .mpeg4Movie, .plainText] +
                ["srt", "vtt", "md"].compactMap { UTType(filenameExtension: $0) }
            panel.allowsMultipleSelection = false
            panel.canChooseDirectories = false
            panel.beginSheetModal(for: window) { result in
                completionHandler(result == .OK ? panel.urls : nil)
            }
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            ready = false
            voice.discard()
            webView.reload()
        }

        private func save(_ data: Data, type: UTType, name: String, window: NSWindow) {
            let panel = NSSavePanel()
            panel.allowedContentTypes = [type]
            panel.nameFieldStringValue = name
            panel.beginSheetModal(for: window) { result in
                guard result == .OK, let url = panel.url else { return }
                do { try data.write(to: url, options: .atomic) }
                catch { NSApp.presentError(error) }
            }
        }

        func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
            guard message.frameInfo.isMainFrame, let web = message.webView,
                  web.url?.standardizedFileURL == page.standardizedFileURL,
                  let body = message.body as? [String: String], let value = body["value"] else { return }
            switch body["action"] {
            case "pdf":
                guard let window = web.window, window.attachedSheet == nil else { return }
                let panel = NSOpenPanel()
                panel.allowedContentTypes = [.pdf]
                panel.beginSheetModal(for: window) { [weak web] result in
                    guard result == .OK, let url = panel.url else { return }
                    Task {
                        let text = await Task.detached(priority: .userInitiated) {
                            guard let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize,
                                  size <= 15_000_000, let pdf = PDFDocument(url: url), !pdf.isLocked else { return "" }
                            var text = ""
                            for i in 0..<min(pdf.pageCount, 50) {
                                if let line = pdf.page(at: i)?.string {
                                    text += String(line.prefix(50000)) + "\n"
                                    if text.utf8.count >= 50000 { break }
                                }
                            }
                            return String(text.prefix(50000))
                        }.value
                        web?.callAsyncJavaScript("receiveDocument(text)", arguments: ["text": text],
                                                  in: nil, in: .page, completionHandler: nil)
                    }
                }
            case "reference":
                let hosts = ["oxford": "https://www.oxfordlearnersdictionaries.com/definition/english/",
                             "cambridge": "https://dictionary.cambridge.org/dictionary/english/"]
                guard let base = hosts[body["provider"] ?? ""], (1...50).contains(value.utf8.count),
                      value.utf8.allSatisfy({ (97...122).contains($0) }),
                      let url = URL(string: base + value) else { return }
                NSWorkspace.shared.open(url)
            case "microphone":
                voice.web = web
                switch value {
                case "test": voice.start(seconds: 4, test: true)
                case "record": voice.start(seconds: Int(body["seconds"] ?? "") ?? 0)
                case "finish": voice.finish()
                case "discard": voice.discard()
                case "recognize": voice.transcribe(body["lang"] ?? "")
                default: break
                }
            case "audio":
                guard let window = web.window, window.attachedSheet == nil,
                      value.utf8.count < 1_000_000, let data = Data(base64Encoded: value) else { return }
                save(data, type: .mpeg4Audio, name: "NhipKey.m4a", window: window)
            case "progress":
                guard value.utf8.count <= 8_388_608 else { return }
                UserDefaults.standard.set(value, forKey: Self.key)
                injectProgress(into: controller)
            case "copy":
                guard value.utf8.count < 650,
                      value.contains("https://18c11003.github.io/NhipKey/learn/#race/v1-") || value.contains("https://18c11003.github.io/NhipKey/learn/#daily/") ||
                      value.hasSuffix("](https://18c11003.github.io/NhipKey/learn/#journey)") else { return }
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(value, forType: .string)
            case "export":
                guard let window = web.window, window.attachedSheet == nil,
                      let format = body["format"], ["csv", "json"].contains(format),
                      value.utf8.count <= 1_500_000 else { return }
                save(Data(value.utf8), type: format == "csv" ? .commaSeparatedText : .json,
                     name: "NhipKey." + format, window: window)
            case "stop":
                active = nil
                speech.stopSpeaking(at: .immediate)
            case "speak":
                guard let lang = body["lang"], ["en-GB", "en-US"].contains(lang),
                      let rate = Float(body["rate"] ?? ""), [0.5, 0.75, 0.84, 1, 1.25, 1.5].contains(rate),
                      value.range(of: "^[A-Za-z .,?!']{1,240}$", options: .regularExpression) != nil else { return }
                guard let voice = AVSpeechSynthesisVoice(language: lang) else {
                    web.evaluateJavaScript("speechFailed();haltPlayback();document.getElementById('notice').textContent='Thiếu giọng tiếng Anh trên máy.'")
                    return
                }
                let utterance = AVSpeechUtterance(string: value)
                utterance.voice = voice
                utterance.rate = AVSpeechUtteranceDefaultSpeechRate * rate
                speech.stopSpeaking(at: .immediate)
                speech.delegate = self
                player = web
                active = utterance
                speech.speak(utterance)
            case "png":
                guard let window = web.window, window.attachedSheet == nil, value.utf8.count < 2_000_000,
                      let data = Data(base64Encoded: value), data.starts(with: [137,80,78,71,13,10,26,10]),
                      let image = NSBitmapImageRep(data: data), image.pixelsWide == 1200, image.pixelsHigh == 630 else { return }
                save(data, type: .png, name: "NhipKey-English-Mastery.png", window: window)
            default: break
            }
        }
    }
}
