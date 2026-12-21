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

/// Everything Fleka remembers about you; saved as one JSON file on the phone.
public struct CourseProgress: Codable, Sendable, Equatable {
    /// 2 = steps per grammar point (Phase 1.1); 1 = the first three-level builds.
    public static let currentVersion = 2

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
    /// Grammar points whose intro you have read.
    public var introducedPoints: Set<String> = []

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
        if version < 2 {
            // Old levels counted three rounds per chapter; steps now go per grammar point.
            levels = [:]
            version = CourseProgress.currentVersion
        }
    }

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

    /// The streak as it stands today: it lapses if the last lesson was before yesterday.
    public func currentStreak(now: Date, calendar: Calendar = .current) -> Int {
        guard let last = lastPracticeDay else { return 0 }
        let today = CourseProgress.day(now, calendar)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now).map { CourseProgress.day($0, calendar) }
        return last == today || last == yesterday ? streak : 0
    }

    /// Books a finished lesson: XP, streak, step, words met, intros read, and FSRS memory per grammar point.
    public mutating func finishLesson(chapterID: String?, step: Int?, xp gained: Int, results: [String: PointResult],
                                      seen: Set<String> = [], introduced: Set<String> = [],
                                      now: Date, calendar: Calendar = .current, fsrs: FSRS = FSRS()) {
        xp += gained
        lessonsDone += 1
        seenWords.formUnion(seen)
        introducedPoints.formUnion(introduced)
        let today = CourseProgress.day(now, calendar)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now).map { CourseProgress.day($0, calendar) }
        if lastPracticeDay == yesterday {
            streak += 1
        } else if lastPracticeDay != today {
            streak = 1
        }
        lastPracticeDay = today
        if let chapterID, let step {
            levels[chapterID] = max(level(chapterID), step + 1)
        }
        for (point, result) in results where result.total > 0 {
            let rating = Rating(accuracy: result.accuracy)
            if let state = memory[point] {
                memory[point] = fsrs.next(state, rating, now: now)
            } else {
                memory[point] = fsrs.first(rating, now: now)
            }
        }
    }

    public static func day(_ date: Date, _ calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
