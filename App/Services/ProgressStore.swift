import Foundation
import FlekaCore

/// What a lesson session plays: its exercises, plus the chapters that own their sentences and word forms.
struct LessonPlan: Identifiable {
    enum Kind { case lesson, review, mistakes }

    let id = UUID()
    let kind: Kind
    let title: String
    let exercises: [Exercise]
    let chapters: [Chapter]
    let chapterID: String?
    let step: Int?

    static var speaking: Bool { UserDefaults.standard.object(forKey: Settings.speaking) as? Bool ?? true }

    static func lesson(_ chapter: Chapter, step: Int, progress: CourseProgress, vocabulary: Vocabulary,
                       seed: UInt64 = .random(in: 0...UInt64.max)) -> LessonPlan {
        let steps = LessonPlanner.steps(for: chapter)
        let index = min(max(step, 0), steps.count - 1)
        let exercises = LessonPlanner.lesson(chapter: chapter, step: index, seed: seed, known: progress.seenWords,
                                             vocabulary: vocabulary, speaking: speaking)
        return LessonPlan(kind: .lesson, title: steps[index].title, exercises: exercises,
                          chapters: [chapter], chapterID: chapter.id, step: index)
    }

    static func review(_ chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary) -> LessonPlan? {
        let exercises = LessonPlanner.review(chapters: chapters, memory: progress.memory, now: .now,
                                             seed: .random(in: 0...UInt64.max), known: progress.seenWords,
                                             vocabulary: vocabulary, speaking: speaking)
        guard !exercises.isEmpty else { return nil }
        return LessonPlan(kind: .review, title: "Review", exercises: exercises, chapters: chapters, chapterID: nil, step: nil)
    }

    static func mistakes(_ chapters: [Chapter], progress: CourseProgress) -> LessonPlan? {
        let exercises = LessonPlanner.mistakes(chapters: chapters, mistakes: progress.mistakes, seed: .random(in: 0...UInt64.max))
            .filter { speaking || $0.stage < 3 }
        guard !exercises.isEmpty else { return nil }
        return LessonPlan(kind: .mistakes, title: "Fix your mistakes", exercises: exercises, chapters: chapters,
                          chapterID: nil, step: nil)
    }
}

/// Loads and saves progress.json in Application Support.
@MainActor
final class ProgressStore: ObservableObject {
    /// What the finish screen shows after a lesson is booked.
    struct Outcome {
        let levelUp: Bool
        let streakExtended: Bool
        let streak: Int
        let todayXP: Int
        let goal: Int
        let quests: [Quest]
        let chestReady: Bool
    }

    @Published private(set) var progress: CourseProgress
    private let url: URL
    private let demo: Bool

    init() {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        url = directory.appendingPathComponent("progress.json")
        let arguments = ProcessInfo.processInfo.arguments
        demo = arguments.contains("-demoProgress")
        if demo {
            progress = ProgressStore.demoProgress()
        } else if let data = try? Data(contentsOf: url), let saved = try? JSONDecoder().decode(CourseProgress.self, from: data) {
            progress = saved
        } else {
            // Carry over XP and streak from the first builds.
            var migrated = CourseProgress()
            let defaults = UserDefaults.standard
            migrated.xp = defaults.integer(forKey: "xp")
            migrated.streak = defaults.integer(forKey: "streak")
            migrated.lastPracticeDay = defaults.string(forKey: "lastPracticeDay")
            progress = migrated
        }
    }

    /// Books a finished lesson and reports what changed.
    func finish(_ model: LessonModel) -> Outcome {
        let before = model.plan.chapterID.map { progress.level($0) } ?? 0
        let practisedBefore = progress.practisedToday(now: .now)
        progress.finish(model.summary, now: .now)
        save()
        let after = model.plan.chapterID.map { progress.level($0) } ?? 0
        let today = progress.today(now: .now)
        return Outcome(levelUp: after > before, streakExtended: !practisedBefore, streak: progress.streak,
                       todayXP: today.xp, goal: progress.dailyGoal, quests: progress.quests(now: .now),
                       chestReady: progress.canOpenChest(now: .now))
    }

    func openChest() -> ChestReward? {
        let reward = progress.openChest(now: .now)
        save()
        return reward
    }

    func setDailyGoal(_ goal: Int) {
        progress.dailyGoal = goal
        save()
    }

    private func save() {
        guard !demo else { return }
        if let data = try? JSONEncoder().encode(progress) {
            try? data.write(to: url, options: .atomic)
        }
    }

    /// For CI screenshots: a learner part-way through unit 1 with a chest almost ready.
    private static func demoProgress() -> CourseProgress {
        var demo = CourseProgress()
        demo.levels = ["ec01": 4, "ec02": 6, "ec03": 2]
        demo.xp = 1240
        demo.streak = 6
        demo.streakFreezes = 1
        demo.lastPracticeDay = CourseProgress.day(.now, .current)
        var today = DayStats()
        today.xp = 35
        today.lessons = 1
        today.bestCombo = 6
        demo.days[CourseProgress.day(.now, .current)] = today
        demo.memory["ec02.pres1"] = MemoryState(stability: 1, difficulty: 5, lastReview: .now.addingTimeInterval(-172_800),
                                                due: .now.addingTimeInterval(-3600), reps: 1, lapses: 0)
        demo.mistakes = ["ec02.s15.pick": .now, "ec03.s3.pick": .now, "ec03.s7.translate": .now]
        return demo
    }
}
