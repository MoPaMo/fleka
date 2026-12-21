import Foundation

/// First-try results for one grammar point in one lesson.
public struct PointResult: Codable, Sendable, Equatable {
    public var correct: Int
    public var total: Int

    public init(correct: Int = 0, total: Int = 0) {
        self.correct = correct
        self.total = total
    }

    public var accuracy: Double { total == 0 ? 0 : Double(correct) / Double(total) }
}

/// What one finished lesson adds to your progress.
public struct LessonSummary: Sendable, Equatable {
    public var chapterID: String?
    public var step: Int?
    public var xp: Int
    public var results: [String: PointResult]
    public var seen: Set<String>
    public var introduced: Set<String>
    public var bestCombo: Int
    public var accuracy: Double
    public var isReview: Bool
    public var spoken: Int
    /// Exercise ids missed on the first try, and ids answered right on the first try.
    public var missed: Set<String>
    public var correct: Set<String>

    public init(chapterID: String? = nil, step: Int? = nil, xp: Int = 0, results: [String: PointResult] = [:],
                seen: Set<String> = [], introduced: Set<String> = [], bestCombo: Int = 0, accuracy: Double = 1,
                isReview: Bool = false, spoken: Int = 0, missed: Set<String> = [], correct: Set<String> = []) {
        self.chapterID = chapterID
        self.step = step
        self.xp = xp
        self.results = results
        self.seen = seen
        self.introduced = introduced
        self.bestCombo = bestCombo
        self.accuracy = accuracy
        self.isReview = isReview
        self.spoken = spoken
        self.missed = missed
        self.correct = correct
    }
}

/// One day's activity, for the daily goal and quests.
public struct DayStats: Codable, Sendable, Equatable {
    public var xp = 0
    public var lessons = 0
    public var bestCombo = 0
    public var goodLessons = 0
    public var reviews = 0
    public var newPoints = 0
    public var spoken = 0

    public init() {}
}

public struct Quest: Sendable, Equatable, Identifiable {
    public let id: String
    public let title: String
    public let target: Int
    public let progress: Int

    public var done: Bool { progress >= target }
    public var fraction: Double { target == 0 ? 1 : min(1, Double(progress) / Double(target)) }
}

public struct ChestReward: Sendable, Equatable {
    public let xp: Int
    public let freeze: Bool
}

/// Everything Fleka remembers about you; saved as one JSON file on the phone.
public struct CourseProgress: Codable, Sendable, Equatable {
    /// 2 = steps per grammar point; 1 = the first three-level builds.
    public static let currentVersion = 2
    public static let maxFreezes = 2

    public var version = CourseProgress.currentVersion
    public var xp = 0
    public var streak = 0
    public var lastPracticeDay: String?
    /// Completed steps per chapter id.
    public var levels: [String: Int] = [:]
    /// FSRS memory per grammar point id.
    public var memory: [String: MemoryState] = [:]
    public var lessonsDone = 0
    /// Lemmas you have met in an exercise.
    public var seenWords: Set<String> = []
    /// Grammar points whose teaching cards you have been through.
    public var introducedPoints: Set<String> = []
    public var days: [String: DayStats] = [:]
    /// XP per day; a lesson earns roughly 10 to 20.
    public var dailyGoal = 20
    public var streakFreezes = 0
    public var chestsOpened: Set<String> = []
    /// Exercise id -> when you last got it wrong. Cleared when you get it right.
    public var mistakes: [String: Date] = [:]

    public init() {}

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        version = try c.decodeIfPresent(Int.self, forKey: .version) ?? 1
        xp = try c.decodeIfPresent(Int.self, forKey: .xp) ?? 0
        streak = try c.decodeIfPresent(Int.self, forKey: .streak) ?? 0
        lastPracticeDay = try c.decodeIfPresent(String.self, forKey: .lastPracticeDay)
        levels = try c.decodeIfPresent([String: Int].self, forKey: .levels) ?? [:]
        memory = try c.decodeIfPresent([String: MemoryState].self, forKey: .memory) ?? [:]
        lessonsDone = try c.decodeIfPresent(Int.self, forKey: .lessonsDone) ?? 0
        seenWords = try c.decodeIfPresent(Set<String>.self, forKey: .seenWords) ?? []
        introducedPoints = try c.decodeIfPresent(Set<String>.self, forKey: .introducedPoints) ?? []
        days = try c.decodeIfPresent([String: DayStats].self, forKey: .days) ?? [:]
        dailyGoal = try c.decodeIfPresent(Int.self, forKey: .dailyGoal) ?? 20
        streakFreezes = try c.decodeIfPresent(Int.self, forKey: .streakFreezes) ?? 0
        chestsOpened = try c.decodeIfPresent(Set<String>.self, forKey: .chestsOpened) ?? []
        mistakes = try c.decodeIfPresent([String: Date].self, forKey: .mistakes) ?? [:]
        if version < 2 {
            // Old levels counted three rounds per chapter; steps now go per grammar point.
            levels = [:]
            version = CourseProgress.currentVersion
        }
    }

    // MARK: - Path

    public func level(_ chapterID: String) -> Int { levels[chapterID] ?? 0 }

    /// The first chapter is open; each next one opens once every grammar point of the one before is learned.
    public func isUnlocked(_ chapter: Chapter, in chapters: [Chapter]) -> Bool {
        guard let index = chapters.firstIndex(where: { $0.id == chapter.id }), index > 0 else { return true }
        let previous = chapters[index - 1]
        return level(previous.id) >= previous.grammarPoints.count
    }

    public func isDone(_ chapter: Chapter) -> Bool {
        level(chapter.id) >= LessonPlanner.steps(for: chapter).count
    }

    // MARK: - Streak

    /// The streak as it stands today. Missed days are covered by streak freezes, if you have enough.
    public func currentStreak(now: Date, calendar: Calendar = .current) -> Int {
        guard let gap = CourseProgress.daysSince(lastPracticeDay, now: now, calendar: calendar) else { return 0 }
        if gap <= 1 { return streak }
        return gap - 1 <= streakFreezes ? streak : 0
    }

    public func practisedToday(now: Date, calendar: Calendar = .current) -> Bool {
        lastPracticeDay == CourseProgress.day(now, calendar)
    }

    // MARK: - Lessons

    /// Books a finished lesson: XP, streak, step, words, intros, mistakes, day stats and FSRS memory.
    public mutating func finish(_ summary: LessonSummary, now: Date, calendar: Calendar = .current, fsrs: FSRS = FSRS()) {
        bookDay(now: now, calendar: calendar)
        xp += summary.xp
        lessonsDone += 1
        seenWords.formUnion(summary.seen)
        let newPoints = summary.introduced.subtracting(introducedPoints).count
        introducedPoints.formUnion(summary.introduced)
        if let chapterID = summary.chapterID, let step = summary.step {
            levels[chapterID] = max(level(chapterID), step + 1)
        }
        for (point, result) in summary.results where result.total > 0 {
            let rating = Rating(accuracy: result.accuracy)
            if let state = memory[point] {
                memory[point] = fsrs.next(state, rating, now: now)
            } else {
                memory[point] = fsrs.first(rating, now: now)
            }
        }
        for id in summary.correct { mistakes.removeValue(forKey: id) }
        for id in summary.missed { mistakes[id] = now }
        if mistakes.count > 60 {
            for (id, _) in mistakes.sorted(by: { $0.value < $1.value }).prefix(mistakes.count - 60) {
                mistakes.removeValue(forKey: id)
            }
        }
        let today = CourseProgress.day(now, calendar)
        var stats = days[today] ?? DayStats()
        stats.xp += summary.xp
        stats.lessons += 1
        stats.bestCombo = max(stats.bestCombo, summary.bestCombo)
        if summary.accuracy >= 0.9 { stats.goodLessons += 1 }
        if summary.isReview { stats.reviews += 1 }
        stats.newPoints += newPoints
        stats.spoken += summary.spoken
        days[today] = stats
        pruneDays(now: now, calendar: calendar)
    }

    /// Kept for callers and tests that book a lesson field by field.
    public mutating func finishLesson(chapterID: String?, step: Int?, xp gained: Int, results: [String: PointResult],
                                      seen: Set<String> = [], introduced: Set<String> = [],
                                      now: Date, calendar: Calendar = .current, fsrs: FSRS = FSRS()) {
        finish(LessonSummary(chapterID: chapterID, step: step, xp: gained, results: results, seen: seen, introduced: introduced),
               now: now, calendar: calendar, fsrs: fsrs)
    }

    private mutating func bookDay(now: Date, calendar: Calendar) {
        let today = CourseProgress.day(now, calendar)
        guard lastPracticeDay != today else { return }
        if let gap = CourseProgress.daysSince(lastPracticeDay, now: now, calendar: calendar), gap >= 1 {
            let missed = gap - 1
            if missed == 0 {
                streak += 1
            } else if missed <= streakFreezes {
                streakFreezes -= missed
                streak += 1
            } else {
                streak = 1
            }
        } else {
            streak = 1
        }
        lastPracticeDay = today
    }

    private mutating func pruneDays(now: Date, calendar: Calendar) {
        guard days.count > 40 else { return }
        for key in days.keys.sorted().prefix(days.count - 35) { days.removeValue(forKey: key) }
    }

    // MARK: - Daily goal and quests

    public func today(now: Date, calendar: Calendar = .current) -> DayStats {
        days[CourseProgress.day(now, calendar)] ?? DayStats()
    }

    /// Three quests a day: the daily goal, plus two that change from day to day.
    public func quests(now: Date, calendar: Calendar = .current) -> [Quest] {
        let stats = today(now: now, calendar: calendar)
        let pool: [Quest] = [
            Quest(id: "lessons2", title: "Finish 2 lessons", target: 2, progress: stats.lessons),
            Quest(id: "combo8", title: "Get 8 right in a row", target: 8, progress: stats.bestCombo),
            Quest(id: "good", title: "Score 90% or more in a lesson", target: 1, progress: stats.goodLessons),
            Quest(id: "review", title: "Do a review or fix your mistakes", target: 1, progress: stats.reviews),
            Quest(id: "speak", title: "Say 3 sentences out loud", target: 3, progress: stats.spoken),
            Quest(id: "new", title: "Learn a new grammar point", target: 1, progress: stats.newPoints),
            Quest(id: "lessons3", title: "Finish 3 lessons", target: 3, progress: stats.lessons),
        ]
        let seed = CourseProgress.stableHash(CourseProgress.day(now, calendar))
        let first = pool[seed % pool.count]
        var second = pool[(seed / 7) % pool.count]
        if second.id == first.id || (first.id.hasPrefix("lessons") && second.id.hasPrefix("lessons")) {
            second = pool[(seed % pool.count + 3) % pool.count]
        }
        let goal = Quest(id: "goal", title: "Earn \(dailyGoal) XP", target: dailyGoal, progress: stats.xp)
        return [goal, first, second]
    }

    public func canOpenChest(now: Date, calendar: Calendar = .current) -> Bool {
        !chestsOpened.contains(CourseProgress.day(now, calendar)) && quests(now: now, calendar: calendar).allSatisfy(\.done)
    }

    /// Opens today's chest: bonus XP, and a streak freeze while you hold fewer than two.
    @discardableResult
    public mutating func openChest(now: Date, calendar: Calendar = .current) -> ChestReward? {
        guard canOpenChest(now: now, calendar: calendar) else { return nil }
        let today = CourseProgress.day(now, calendar)
        chestsOpened.insert(today)
        let bonus = 5 + CourseProgress.stableHash(today + "chest") % 11
        xp += bonus
        var stats = days[today] ?? DayStats()
        stats.xp += bonus
        days[today] = stats
        let freeze = streakFreezes < CourseProgress.maxFreezes
        if freeze { streakFreezes += 1 }
        return ChestReward(xp: bonus, freeze: freeze)
    }

    // MARK: - Days

    public static func day(_ date: Date, _ calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// Whole days from a saved day string to now, in the calendar's time zone.
    static func daysSince(_ day: String?, now: Date, calendar: Calendar) -> Int? {
        guard let day else { return nil }
        let parts = day.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3,
              let then = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])) else { return nil }
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: then), to: calendar.startOfDay(for: now)).day
    }

    /// A hash that stays the same across launches (String.hashValue does not).
    static func stableHash(_ text: String) -> Int {
        var hash: UInt64 = 1_469_598_103_934_665_603
        for byte in text.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 1_099_511_628_211
        }
        return Int(hash % 1_000_003)
    }
}
