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
    public var xp = 0
    public var streak = 0
    public var lastPracticeDay: String?
    /// Completed levels per chapter id, 0...3.
    public var levels: [String: Int] = [:]
    /// FSRS memory per grammar point id.
    public var memory: [String: MemoryState] = [:]
    public var lessonsDone = 0

    public init() {}

    public func level(_ chapterID: String) -> Int { levels[chapterID] ?? 0 }

    /// The first chapter is open; each next one opens once the one before has level 1.
    public func isUnlocked(_ chapter: Chapter, in chapters: [Chapter]) -> Bool {
        guard let index = chapters.firstIndex(where: { $0.id == chapter.id }), index > 0 else { return true }
        return level(chapters[index - 1].id) >= 1
    }

    /// The streak as it stands today: it lapses if the last lesson was before yesterday.
    public func currentStreak(now: Date, calendar: Calendar = .current) -> Int {
        guard let last = lastPracticeDay else { return 0 }
        let today = CourseProgress.day(now, calendar)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now).map { CourseProgress.day($0, calendar) }
        return last == today || last == yesterday ? streak : 0
    }

    /// Books a finished lesson: XP, streak, chapter level, and FSRS memory per grammar point.
    public mutating func finishLesson(chapterID: String?, level: Int?, xp gained: Int, results: [String: PointResult],
                                      now: Date, calendar: Calendar = .current, fsrs: FSRS = FSRS()) {
        xp += gained
        lessonsDone += 1
        let today = CourseProgress.day(now, calendar)
        let yesterday = calendar.date(byAdding: .day, value: -1, to: now).map { CourseProgress.day($0, calendar) }
        if lastPracticeDay == yesterday {
            streak += 1
        } else if lastPracticeDay != today {
            streak = 1
        }
        lastPracticeDay = today
        if let chapterID, let level {
            levels[chapterID] = min(LessonPlanner.maxLevel, max(self.level(chapterID), level))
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
