import AVFoundation
import UIKit

/// Speaks Croatian with the best iOS Croatian voice on the device, offline.
/// A bundled recording plays instead if a sentence ever ships with one.
@MainActor
final class Speaker: NSObject, ObservableObject {
    private let synthesizer = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?
    /// True while the voice is reading, so the speaker on screen can move their mouth.
    @Published private(set) var isSpeaking = false

    override init() {
        super.init()
        synthesizer.delegate = self
        // A better voice may have been installed in the meantime.
        NotificationCenter.default.addObserver(self, selector: #selector(forgetVoice),
                                               name: UIApplication.willEnterForegroundNotification, object: nil)
    }

    /// The voice in use. Listing the installed ones takes a moment, too long for every tap on a word.
    private var voice: AVSpeechSynthesisVoice?

    /// The highest-quality Croatian voice installed: premium, then enhanced, then the default one.
    var croatianVoice: AVSpeechSynthesisVoice? {
        let croatian = AVSpeechSynthesisVoice.speechVoices().filter { $0.language.lowercased().hasPrefix("hr") }
        let best = croatian.max { (a: AVSpeechSynthesisVoice, b: AVSpeechSynthesisVoice) -> Bool in
            a.quality.rawValue < b.quality.rawValue
        }
        return best ?? AVSpeechSynthesisVoice(language: "hr-HR")
    }

    nonisolated static func qualityName(_ quality: AVSpeechSynthesisVoiceQuality) -> String {
        switch quality {
        case .premium: return "premium"
        case .enhanced: return "enhanced"
        default: return "standard"
        }
    }

    @objc private func forgetVoice() { voice = nil }

    /// `delay` leaves room for a sound effect first, e.g. the "correct" chime.
    func say(_ text: String, recording: URL? = nil, slow: Bool = false, delay: TimeInterval = 0) {
        stop()
        activatePlayback()
        if let recording, let player = try? AVAudioPlayer(contentsOf: recording) {
            player.enableRate = true
            player.rate = slow ? 0.75 : 1
            self.player = player
            player.play(atTime: player.deviceCurrentTime + delay)
            return
        }
        if voice == nil { voice = croatianVoice }
        guard let voice else { return }  // never read Croatian with an English voice
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        let factor: Float = slow ? 0.7 : 0.95
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * factor
        utterance.preUtteranceDelay = delay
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
        if session.category != .playback || session.mode != .spokenAudio {
            try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        }
        try? session.setActive(true)
    }
}

extension Speaker: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = true }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = self.synthesizer.isSpeaking }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = self.synthesizer.isSpeaking }
    }
}
