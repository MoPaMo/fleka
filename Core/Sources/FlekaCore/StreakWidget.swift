import Foundation

/// What the app hands to the Home Screen widgets: just enough for them to work out any later moment by themselves,
/// since the app may stay closed for days.
public struct StreakSnapshot: Codable, Sendable, Equatable {
    public var streak: Int
    public var lastPracticeDay: String?
    public var freezes: Int
    /// Recent days with a lesson or a game, and recent days a freeze covered.
    public var practisedDays: Set<String>
    public var frozenDays: Set<String>

    public init(streak: Int, lastPracticeDay: String?, freezes: Int,
                practisedDays: Set<String> = [], frozenDays: Set<String> = []) {
        self.streak = streak
        self.lastPracticeDay = lastPracticeDay
        self.freezes = freezes
        self.practisedDays = practisedDays
        self.frozenDays = frozenDays
    }

    public init(_ progress: CourseProgress) {
        // Day keys sort by date, so the last ones are the newest.
        self.init(streak: progress.streak, lastPracticeDay: progress.lastPracticeDay, freezes: progress.streakFreezes,
                  practisedDays: Set(progress.days.keys.sorted().suffix(14)),
                  frozenDays: Set(progress.frozenDays.sorted().suffix(14)))
    }
}

/// What a widget shows at one moment.
public struct StreakWidget: Sendable, Equatable {
    /// How Fleka takes it. The longer the day goes without a lesson, the more he minds.
    public enum Mood: String, Sendable, CaseIterable { case calm, nudge, urgent, lastChance, done, frozen, asleep }
    public enum Mark: Sendable, Equatable { case done, frozen, missed, open }

    public struct Day: Sendable, Equatable {
        public let letter: String
        public let mark: Mark
    }

    /// The hours at which an unpractised day turns from calm to a nudge, to urgent, to the last chance.
    static let nudgeHour = 14, urgentHour = 19, lastHour = 22

    public let mood: Mood
    public let streak: Int
    public let practisedToday: Bool
    public let line: String
    /// The last five days, today last.
    public let week: [Day]

    public init(_ snapshot: StreakSnapshot, now: Date, calendar: Calendar = .current) {
        var progress = CourseProgress()
        progress.streak = snapshot.streak
        progress.lastPracticeDay = snapshot.lastPracticeDay
        progress.streakFreezes = snapshot.freezes

        let today = CourseProgress.day(now, calendar)
        let gap = CourseProgress.daysSince(snapshot.lastPracticeDay, now: now, calendar: calendar)
        let streak = progress.currentStreak(now: now, calendar: calendar)
        // A gap below zero: you flew west, and the day is already booked as tomorrow.
        let practised = gap.map { $0 <= 0 } ?? false
        let hour = calendar.component(.hour, from: now)

        let mood: Mood = if practised {
            .done
        } else if streak == 0 {
            .asleep
        } else if hour >= Self.lastHour {
            .lastChance
        } else if hour >= Self.urgentHour {
            .urgent
        } else if (gap ?? 0) >= 2 {
            .frozen
        } else if hour >= Self.nudgeHour {
            .nudge
        } else {
            .calm
        }

        // Missing today too is still safe while a freeze is left for it.
        let covered = (gap ?? 1) <= snapshot.freezes
        let lines: [String] = switch mood {
        case .done: ["Bravo! Do sutra.", "Good human!", "Odlično!"]
        case .calm: ["Idemo!", "Malo hrvatskog?", "Bok! A lesson?"]
        case .nudge: ["Fetch me a lesson?", "Throw me a lesson!", "One little lesson?"]
        case .urgent: ["Sun's going down…", "I'm still waiting…", "No lesson yet?"]
        case .lastChance: covered ? ["Save that freeze!"] : ["Auuu! Save it!"]
        case .frozen: ["A freeze saved you"]
        case .asleep: [snapshot.lastPracticeDay == nil ? "Light a flame!" : "Wake me up!"]
        }

        self.mood = mood
        self.streak = streak
        self.practisedToday = practised
        self.line = lines[CourseProgress.stableHash(today) % lines.count]
        self.week = (0..<5).reversed().map { back in
            let date = calendar.date(byAdding: .day, value: -back, to: now) ?? now
            let key = CourseProgress.day(date, calendar)
            let mark: Mark = if snapshot.practisedDays.contains(key) || key == snapshot.lastPracticeDay {
                .done
            } else if snapshot.frozenDays.contains(key) {
                .frozen
            } else if back == 0 {
                .open
            } else if streak > 0, let last = snapshot.lastPracticeDay, key > last {
                .frozen  // a freeze covers it; the app books it with your next lesson
            } else {
                .missed
            }
            let weekday = calendar.component(.weekday, from: date)
            return Day(letter: ["S", "M", "T", "W", "T", "F", "S"][weekday - 1], mark: mark)
        }
    }

    /// The moments after `now` at which a widget may look different: each midnight and mood hour of the next days.
    public static func changes(after now: Date, calendar: Calendar = .current, days: Int = 3) -> [Date] {
        let start = calendar.startOfDay(for: now)
        return (0..<days).flatMap { offset -> [Date] in
            guard let day = calendar.date(byAdding: .day, value: offset, to: start) else { return [] }
            return [0, nudgeHour, urgentHour, lastHour].compactMap {
                calendar.date(bySettingHour: $0, minute: 0, second: 0, of: day)
            }
        }
        .filter { $0 > now }
    }
}
