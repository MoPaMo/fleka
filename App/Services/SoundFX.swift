import AVFoundation

/// Short sound effects, synthesized by tools/art/make_sounds.py. Switch off in Settings.
@MainActor
final class SoundFX {
    static let shared = SoundFX()

    enum Effect: String, CaseIterable {
        case correct, wrong, combo, finish, tap, match, chest
    }

    private var players: [Effect: AVAudioPlayer] = [:]

    var enabled: Bool { UserDefaults.standard.object(forKey: Settings.sounds) as? Bool ?? true }

    private init() {
        for effect in Effect.allCases {
            guard let url = Bundle.main.url(forResource: effect.rawValue, withExtension: "wav"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.volume = effect == .tap ? 0.3 : 0.6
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
enum Settings {
    static let sounds = "soundsOn"
    static let speaking = "speakingOn"
}
