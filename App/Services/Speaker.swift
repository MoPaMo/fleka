import AVFoundation

/// Plays a sentence: recorded ElevenLabs audio when available, otherwise the iOS Croatian voice.
@MainActor
final class Speaker: NSObject, ObservableObject {
    private let synthesizer = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?

    /// The built-in Croatian voice, if one is installed on this device.
    var croatianVoice: AVSpeechSynthesisVoice? {
        AVSpeechSynthesisVoice(language: "hr-HR")
    }

    func say(_ text: String, recording: URL? = nil, slow: Bool = false) {
        stop()
        activatePlayback()
        if let recording, let player = try? AVAudioPlayer(contentsOf: recording) {
            player.enableRate = true
            player.rate = slow ? 0.75 : 1
            self.player = player
            player.play()
            return
        }
        guard let voice = croatianVoice else { return }  // never read Croatian with an English voice
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * (slow ? 0.7 : 0.95)
        synthesizer.speak(utterance)
    }

    func stop() {
        player?.stop()
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
    }

    private func activatePlayback() {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
    }
}
