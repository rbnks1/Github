import AVFoundation
import Speech

/// Push-to-talk speech recognition using macOS's built-in recognizer (on-device when available).
final class SpeechInput {
    private let recognizer = SFSpeechRecognizer()
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var latest = ""
    private var isFinal = false

    static func requestPermissions(_ done: @escaping (_ speech: Bool, _ mic: Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { status in
            AVCaptureDevice.requestAccess(for: .audio) { mic in
                DispatchQueue.main.async { done(status == .authorized, mic) }
            }
        }
    }

    var isAvailable: Bool { recognizer?.isAvailable ?? false }

    func start(onPartial: @escaping (String) -> Void) throws {
        cancel()
        latest = ""
        isFinal = false
        guard let recognizer, recognizer.isAvailable else {
            throw NSError(domain: "Halo", code: 1, userInfo: [NSLocalizedDescriptionKey: "Speech recognition is unavailable. Check System Settings → Privacy & Security → Speech Recognition."])
        }
        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition { req.requiresOnDeviceRecognition = true }
        request = req

        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak req] buffer, _ in
            req?.append(buffer)
        }
        engine.prepare()
        try engine.start()

        task = recognizer.recognitionTask(with: req) { [weak self] result, error in
            guard let self else { return }
            if let result {
                let text = result.bestTranscription.formattedString
                DispatchQueue.main.async {
                    self.latest = text
                    if result.isFinal { self.isFinal = true }
                    onPartial(text)
                }
            }
            if error != nil { DispatchQueue.main.async { self.isFinal = true } }
        }
    }

    /// Stops listening and returns the transcript, waiting briefly for the final result.
    @MainActor
    func stop() async -> String {
        guard request != nil else { return latest }
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        let deadline = Date().addingTimeInterval(1.5)
        while !isFinal && Date() < deadline {
            try? await Task.sleep(nanoseconds: 50_000_000)
        }
        task?.cancel()
        task = nil
        request = nil
        return latest.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func cancel() {
        if engine.isRunning {
            engine.stop()
            engine.inputNode.removeTap(onBus: 0)
        }
        request?.endAudio()
        task?.cancel()
        task = nil
        request = nil
    }
}
