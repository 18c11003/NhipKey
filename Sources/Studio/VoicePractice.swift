// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only
import AppKit
import AVFoundation
import Speech
import WebKit

/// Owns a single take for the learning window. Never linked into the input method.
@MainActor final class VoicePractice: NSObject, AVAudioRecorderDelegate {
    weak var web: WKWebView?
    private var recorder: AVAudioRecorder?
    private var timer: Timer?
    private var recognition: SFSpeechRecognitionTask?
    private var generation = UUID()
    private var url: URL?
    private var hearing: UUID?

    private var testing = false

    override init() {
        super.init()
        let nc = NotificationCenter.default
        nc.addObserver(self, selector: #selector(closeWindow(_:)), name: NSWindow.willCloseNotification, object: nil)
        nc.addObserver(self, selector: #selector(shutdown), name: NSApplication.willTerminateNotification, object: nil)
    }

    @objc private func closeWindow(_ note: Notification) {
        if let window = note.object as? NSWindow, window === web?.window { discard() }
    }

    @objc private func shutdown() { discard() }

    private func emit(_ name: String, _ value: String = "") {
        guard let data = try? JSONEncoder().encode([name, value]),
              let args = String(data: data, encoding: .utf8) else { return }
        web?.evaluateJavaScript("window.voiceEvent(...\(args))", completionHandler: nil)
    }

    func discard() {
        generation = UUID()
        hearing = nil
        recognition?.cancel()
        recognition = nil
        let current = recorder
        recorder = nil
        timer?.invalidate()
        timer = nil
        current?.stop()
        if let url { try? FileManager.default.removeItem(at: url) }
        url = nil
    }

    func start(seconds: Int, test: Bool = false) {
        guard [4, 15, 30].contains(seconds) else { return }
        discard()
        testing = test
        let token = generation
        Task { @MainActor [weak self] in
            let allowed = await AVCaptureDevice.requestAccess(for: .audio)
            if allowed && self?.web?.window?.isKeyWindow != true {
                try? await Task.sleep(nanoseconds: 400_000_000)
            }
            guard let self, token == self.generation else { return }
            guard allowed, self.web?.window?.isKeyWindow == true else {
                self.emit("failed", "Kiểm tra quyền micrô và đưa cửa sổ học ra trước.")
                return
            }
            do {
                let file = FileManager.default.temporaryDirectory
                    .appendingPathComponent("NhipKey-\(token).m4a")
                self.url = file
                let settings: [String: Any] = [
                    AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44100,
                    AVNumberOfChannelsKey: 1, AVEncoderBitRateKey: 96000
                ]
                let mic = try AVAudioRecorder(url: file, settings: settings)
                mic.delegate = self
                mic.isMeteringEnabled = true
                self.recorder = mic
                guard mic.record(forDuration: Double(seconds)) else { throw CocoaError(.fileWriteUnknown) }
                self.emit("recording", self.testing ? "test" : "")
                self.timer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
                    Task { @MainActor in self?.sample() }
                }
            } catch {
                self.discard()
                self.emit("failed", "Không mở được micrô. Kiểm tra thiết bị đầu vào.")
            }
        }
    }

    private func sample() {
        guard let mic = recorder else { return }
        guard web?.window?.isKeyWindow == true else {
            discard()
            emit("failed", "Đã huỷ ghi khi rời cửa sổ.")
            return
        }
        mic.updateMeters()
        emit("level", String(pow(10, mic.averagePower(forChannel: 0) / 20)))
    }

    func finish() { recorder?.stop() }

    nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        let id = ObjectIdentifier(recorder)
        Task { @MainActor [weak self] in
            guard let self, let current = self.recorder, ObjectIdentifier(current) == id else { return }
            self.timer?.invalidate()
            self.timer = nil
            self.recorder = nil
            if self.testing, let path = self.url?.path {
                self.discard()
                if FileManager.default.fileExists(atPath: path) {
                    self.emit("failed", "Không xoá được tệp tạm của micrô.")
                } else if flag {
                    self.emit("tested")
                } else {
                    self.emit("failed", "Ghi âm bị gián đoạn. Đã xoá tệp tạm.")
                }
                return
            }
            guard flag, let url = self.url, let data = try? Data(contentsOf: url), data.count > 0 else {
                self.discard()
                self.emit("failed", "Không thu được âm thanh.")
                return
            }
            self.emit("take", data.base64EncodedString())
        }
    }

    func transcribe(_ language: String) {
        guard let url, recorder == nil, ["en-US","en-GB"].contains(language) else { return }
        guard let engine = SFSpeechRecognizer(locale: Locale(identifier: language)),
              engine.supportsOnDeviceRecognition else {
            emit("unavailable", "Máy chưa có nhận diện ngoại tuyến cho giọng này.")
            return
        }
        let token = UUID()
        hearing = token
        recognition?.cancel()
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            Task { @MainActor in
                guard let self, self.hearing == token else { return }
                guard status == .authorized else {
                    self.emit("unavailable", "Chưa được cấp quyền nhận diện lời nói.")
                    return
                }
                let request = SFSpeechURLRecognitionRequest(url: url)
                request.requiresOnDeviceRecognition = true
                request.shouldReportPartialResults = false
                self.recognition = engine.recognitionTask(with: request) { [weak self] result, error in
                    let text = result?.isFinal == true ? result?.bestTranscription.formattedString : nil
                    guard text != nil || error != nil else { return }
                    Task { @MainActor in
                        guard let self, self.hearing == token else { return }
                        self.hearing = nil
                        self.recognition = nil
                        if let text, !text.isEmpty { self.emit("text", text) }
                        else { self.emit("unavailable", "Chưa nhận diện được. Hãy nghe lại và thử lần nữa.") }
                    }
                }
            }
        }
    }
}
