import Foundation

/// UserDefaults keys and the switches built on them.
enum Settings {
    static let sounds = "soundsOn"
    static let haptics = "hapticsOn"
    static let speaking = "speakingOn"
    static let listening = "listeningOn"
    static let german = "germanOn"
    /// The trial voice, off until you switch it on.
    static let supertonic = "supertonicOn"
    /// The pictures before and after a story, also on trial: they can give something away.
    static let storyPictures = "storyPicturesOn"
    static let speakingOffUntil = "speakingOffUntil"
    static let listeningOffUntil = "listeningOffUntil"
    static let onboarded = "onboarded"
    static let remindersOn = "remindersOn"
    static let reminderMinutes = "reminderMinutes"

    private static var defaults: UserDefaults { .standard }

    static func flag(_ key: String, default value: Bool = true) -> Bool {
        defaults.object(forKey: key) as? Bool ?? value
    }

    /// Speaking exercises are on, and not paused with "Can't speak now".
    static var speakingAllowed: Bool {
        flag(speaking) && Date().timeIntervalSince1970 >= defaults.double(forKey: speakingOffUntil)
    }

    /// Listening exercises are on, and not paused with "Can't listen now".
    static var listeningAllowed: Bool {
        flag(listening) && Date().timeIntervalSince1970 >= defaults.double(forKey: listeningOffUntil)
    }

    /// "Can't speak now" / "Can't listen now": pause for an hour.
    static func pauseSpeaking() { defaults.set(Date().addingTimeInterval(3600).timeIntervalSince1970, forKey: speakingOffUntil) }
    static func pauseListening() { defaults.set(Date().addingTimeInterval(3600).timeIntervalSince1970, forKey: listeningOffUntil) }

    /// Minutes after midnight for the daily reminder (default 19:00).
    static var reminderTime: Int {
        get { defaults.object(forKey: reminderMinutes) as? Int ?? 19 * 60 }
        set { defaults.set(newValue, forKey: reminderMinutes) }
    }
}
