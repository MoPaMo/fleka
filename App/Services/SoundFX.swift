import AVFoundation

/// Short sound effects, synthesized by tools/art/make_sounds.py. Switch off in Settings.
@MainActor
final class SoundFX {
    static let shared = SoundFX()

    enum Effect: String, CaseIterable {
        case correct, wrong, combo, finish, tap, match, chest

        /// Measured against the voice (`Loudness`), so that nothing hurts when you turn it up to understand a sentence: the chimes stay
        /// about 10 decibels below it, the combo 12, because it's the highest.
        var volume: Float {
            switch self {
            case .correct: return 0.24
            case .wrong: return 0.6
            case .combo: return 0.18
            case .finish: return 0.34
            case .tap: return 0.4
            case .match: return 0.33
            case .chest: return 0.27
            }
        }
    }

    private var players: [Effect: AVAudioPlayer] = [:]

    var enabled: Bool { UserDefaults.standard.object(forKey: Settings.sounds) as? Bool ?? true }

    private init() {
        for effect in Effect.allCases {
            guard let url = Bundle.main.url(forResource: effect.rawValue, withExtension: "wav"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.volume = effect.volume
            player.prepareToPlay()
            players[effect] = player
        }
    }

    func play(_ effect: Effect) {
        guard enabled, let player = players[effect] else { return }
        let session = AVAudioSession.sharedInstance()
        if session.category != .playback {
            try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try? session.setActive(true)
        }
        player.currentTime = 0
        player.play()
    }
}

/// UserDefaults keys for the settings screen.

