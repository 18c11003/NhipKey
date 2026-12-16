// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import SwiftUI
import WebKit
import AVFoundation
import UniformTypeIdentifiers

struct LearningView: NSViewRepresentable {
    func makeCoordinator() -> Bridge { Bridge() }

    func makeNSView(context: Context) -> WKWebView {
        Self.makeWeb(context.coordinator)
    }

    func updateNSView(_ view: WKWebView, context: Context) {}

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
            panel.allowedContentTypes = [.json, .commaSeparatedText, .mp3, .wav] +
                ["srt", "vtt"].compactMap { UTType(filenameExtension: $0) }
            panel.allowsMultipleSelection = false
            panel.canChooseDirectories = false
            panel.beginSheetModal(for: window) { result in
                completionHandler(result == .OK ? panel.urls : nil)
            }
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            voice.discard()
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
                guard value.utf8.count <= 3_145_728 else { return }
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
                      value.utf8.count <= 512_000 else { return }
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
                save(data, type: .png, name: "NhipKey-Personal-Coach.png", window: window)
            default: break
            }
        }
    }
}
