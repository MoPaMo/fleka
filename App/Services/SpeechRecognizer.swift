import AVFoundation
import Speech

/// Apple's speech recognizer set to Croatian. Croatian has no on-device model, so it needs internet.
@MainActor
final class SpeechRecognizer: ObservableObject {
    enum State: Equatable {
        case idle
        case listening
        case denied
        case unavailable(String)
    }

    @Published var transcript = ""
    @Published var state: State = .idle

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "hr-HR"))
    private var engine: AVAudioEngine?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    /// Goes up with every stop, so a late result can't end or change the next recording.
    private var round = 0

    var isListening: Bool { state == .listening }

    func requestAccess() async -> Bool {
        let speech: Bool = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
        let microphone: Bool = await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
        if !(speech && microphone) { state = .denied }
        return speech && microphone
    }

    func start() async {
        guard await requestAccess() else { return }
        guard let recognizer, recognizer.isAvailable else {
            state = .unavailable("Croatian speech recognition isn't available right now. It needs an internet connection.")
            return
        }
        stop()
        transcript = ""
        let current = round
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
            try? session.setAllowHapticsAndSystemSoundsDuringRecording(true)
            try session.setActive(true, options: .notifyOthersOnDeactivation)

            let engine = AVAudioEngine()
            let request = SFSpeechAudioBufferRecognitionRequest()
            request.shouldReportPartialResults = true
            let input = engine.inputNode
            input.installTap(onBus: 0, bufferSize: 1024, format: input.outputFormat(forBus: 0)) { buffer, _ in
                request.append(buffer)
            }
            self.engine = engine
            self.request = request
            engine.prepare()
            try engine.start()
            state = .listening

            task = recognizer.recognitionTask(with: request) { [weak self] result, error in
                let text = result?.bestTranscription.formattedString
                let done = error != nil || (result?.isFinal ?? false)
                Task { @MainActor in
                    guard let self, self.round == current else { return }
                    if let text { self.transcript = text }
                    if done { self.cleanUp() }
                }
            }
        } catch {
            state = .unavailable(error.localizedDescription)
            cleanUp()
        }
    }

    /// Stops the microphone and lets the recognizer deliver its final text.
    func finish() {
        engine?.stop()
        engine?.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        if state == .listening { state = .idle }
    }

    func stop() {
        round += 1
        task?.cancel()
        cleanUp()
    }

    private func cleanUp() {
        // Long after a recording, the voice may be reading the next sentence: then the audio isn't ours to stop.
        let wasRecording = engine != nil
        engine?.stop()
        engine?.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        engine = nil
        request = nil
        task = nil
        if state == .listening { state = .idle }
        if wasRecording { try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation) }
    }
}
