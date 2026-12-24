import AVFoundation
import FlekaCore
import UIKit

/// Speaks Croatian with the best iOS Croatian voice on the device, or with Supertonic if that is switched on in Settings. Both work offline.
/// A bundled recording plays instead if a sentence ever ships with one.
@MainActor
final class Speaker: NSObject, ObservableObject {
    let supertonic = SupertonicVoice()
    private let synthesizer = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?
    /// Goes up whenever the voice should stop or say something else, so a sentence that is ready too late stays silent.
    private var turn = 0
    /// True while the voice is reading, so the speaker on screen can move their mouth.
    @Published private(set) var isSpeaking = false

    override init() {
        super.init()
        synthesizer.delegate = self
        // A better voice may have been installed in the meantime.
        NotificationCenter.default.addObserver(self, selector: #selector(forgetVoice),
                                               name: UIApplication.willEnterForegroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(saveMemory),
                                               name: UIApplication.didReceiveMemoryWarningNotification, object: nil)
        supertonic.keepAwake = { UIApplication.shared.isIdleTimerDisabled = $0 }
        // Also fetches what an update of the app has added.
        if Settings.flag(Settings.supertonic, default: false) { supertonic.start() }
    }

    private var usesSupertonic: Bool { Settings.flag(Settings.supertonic, default: false) && supertonic.state == .ready }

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

    @objc private func saveMemory() { supertonic.unload() }

    /// `cast` is who says it on screen: with Supertonic, everyone has a voice of their own. `delay` leaves room for a sound effect
    /// first, e.g. the "correct" chime.
    func say(_ text: String, by cast: Cast? = nil, recording: URL? = nil, slow: Bool = false, delay: TimeInterval = 0) {
        stop()
        activatePlayback()
        if let recording, let player = try? AVAudioPlayer(contentsOf: recording) {
            return play(player, slow: slow, delay: delay)
        }
        if usesSupertonic {
            sayWithSupertonic(text, by: cast, slow: slow, delay: delay)
        } else {
            sayWithPhone(text, slow: slow, delay: delay)
        }
    }

    private func sayWithPhone(_ text: String, slow: Bool, delay: TimeInterval) {
        if voice == nil { voice = croatianVoice }
        guard let voice else { return }  // never read Croatian with an English voice
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        let factor: Float = slow ? 0.7 : 0.95
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * factor
        utterance.preUtteranceDelay = delay
        synthesizer.speak(utterance)
    }

    /// Supertonic needs a moment for each sentence. That moment counts towards the delay.
    private func sayWithSupertonic(_ text: String, by cast: Cast?, slow: Bool, delay: TimeInterval) {
        let start = Date(), mine = turn
        Task {
            let wav = try? await supertonic.wav(text, by: cast?.voice ?? .narrator)
            guard mine == turn else { return }
            let left = max(0, delay + start.timeIntervalSinceNow)
            guard let wav, let player = try? AVAudioPlayer(data: wav) else { return sayWithPhone(text, slow: slow, delay: left) }
            play(player, slow: slow, delay: left)
        }
    }

    private func play(_ player: AVAudioPlayer, slow: Bool, delay: TimeInterval) {
        self.player = player
        player.delegate = self
        if slow {
            player.enableRate = true
            player.rate = 0.75
        }
        if delay > 0 { player.play(atTime: player.deviceCurrentTime + delay) } else { player.play() }
        Task {
            try? await Task.sleep(for: .seconds(delay))
            if self.player === player { isSpeaking = true }
        }
    }

    func stop() {
        turn += 1
        if player != nil {
            player?.stop()
            player = nil
            isSpeaking = false
        }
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
        Task { @MainActor in self.isSpeaking = self.synthesizer.isSpeaking || self.player?.isPlaying == true }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in self.isSpeaking = self.synthesizer.isSpeaking || self.player?.isPlaying == true }
    }
}

extension Speaker: AVAudioPlayerDelegate {
    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            guard self.player === player else { return }
            self.player = nil
            self.isSpeaking = false
        }
    }
}
