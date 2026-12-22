import Foundation
import FlekaCore

/// What a lesson session plays: its exercises, plus the chapters that own their sentences and word forms.
struct LessonPlan: Identifiable {
    enum Kind { case lesson, review, mistakes, practice }

    let id = UUID()
    let kind: Kind
    let title: String
    let exercises: [Exercise]
    let chapters: [Chapter]
    let chapterID: String?
    let step: Int?
    /// Steps in the lesson's chapter, so finishing the last one stamps the town.
    var chapterSteps: Int? = nil

    static var speaking: Bool { Settings.speakingAllowed }

    /// Drops listening items while "Can't listen now" is on.
    private static func playable(_ exercises: [Exercise]) -> [Exercise] {
        guard !Settings.listeningAllowed else { return exercises }
        return exercises.filter { $0.type != .hear && $0.type != .listen }
    }

    static func lesson(_ chapter: Chapter, step: Int, progress: CourseProgress, vocabulary: Vocabulary,
                       seed: UInt64 = .random(in: 0...UInt64.max)) -> LessonPlan {
        let steps = LessonPlanner.steps(for: chapter)
        let index = min(max(step, 0), steps.count - 1)
        let exercises = LessonPlanner.lesson(chapter: chapter, step: index, seed: seed, known: progress.seenWords,
                                             vocabulary: vocabulary, speaking: speaking)
        return LessonPlan(kind: .lesson, title: steps[index].title, exercises: playable(exercises),
                          chapters: [chapter], chapterID: chapter.id, step: index, chapterSteps: steps.count)
    }

    static func review(_ chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary) -> LessonPlan? {
        let exercises = LessonPlanner.review(chapters: chapters, memory: progress.memory, now: .now,
                                             seed: .random(in: 0...UInt64.max), known: progress.seenWords,
                                             vocabulary: vocabulary, speaking: speaking)
        guard !playable(exercises).isEmpty else { return nil }
        return LessonPlan(kind: .review, title: "Review", exercises: playable(exercises), chapters: chapters,
                          chapterID: nil, step: nil)
    }

    static func mistakes(_ chapters: [Chapter], progress: CourseProgress) -> LessonPlan? {
        let exercises = LessonPlanner.mistakes(chapters: chapters, mistakes: progress.mistakes, seed: .random(in: 0...UInt64.max))
            .filter { speaking || $0.stage < 3 }
        guard !playable(exercises).isEmpty else { return nil }
        return LessonPlan(kind: .mistakes, title: "Fix your mistakes", exercises: playable(exercises), chapters: chapters,
                          chapterID: nil, step: nil)
    }

    static func practice(_ kind: PracticeKind, chapters: [Chapter], progress: CourseProgress) -> LessonPlan? {
        let exercises = LessonPlanner.practice(kind, chapters: chapters, progress: progress, seed: .random(in: 0...UInt64.max))
        guard !exercises.isEmpty else { return nil }
        return LessonPlan(kind: .practice, title: kind == .listening ? "Listening workout" : "Speaking workout",
                          exercises: exercises, chapters: chapters, chapterID: nil, step: nil)
    }

    static func point(_ point: GrammarPoint, chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary) -> LessonPlan? {
        let exercises = LessonPlanner.point(point.id, chapters: chapters, seed: .random(in: 0...UInt64.max),
                                            known: progress.seenWords, vocabulary: vocabulary, speaking: speaking)
        guard !playable(exercises).isEmpty else { return nil }
        return LessonPlan(kind: .practice, title: point.title, exercises: playable(exercises), chapters: chapters,
                          chapterID: nil, step: nil)
    }
}

/// Loads and saves progress.json in Application Support.
@MainActor
final class ProgressStore: ObservableObject {
    /// What the finish screen shows after a lesson is booked.
    struct Outcome {
        let stepUnlocked: Bool
        let streakExtended: Bool
        let streak: Int
        let todayXP: Int
        let goal: Int
        let quests: [Quest]
        /// The quests as they stood before this lesson, to show what moved.
        var questsBefore: [Quest] = []
        let chestReady: Bool
        let levelBefore: PlayerLevel
        let levelAfter: PlayerLevel
        /// The chapter whose town stamp you just collected.
        let stampChapter: Int?
        let unlocks: [AchievementUnlock]
        let monthly: MonthlyChallenge?

        var leveledUp: Bool { levelAfter.number > levelBefore.number }
    }

    /// What the result screen shows after a mini-game or a writing task.
    struct ActivityOutcome {
        let xp: Int
        let best: Int
        let newBest: Bool
        let streakExtended: Bool
        let streak: Int
        let levelBefore: PlayerLevel
        let levelAfter: PlayerLevel
        let unlocks: [AchievementUnlock]
        let monthly: MonthlyChallenge?
    }

    @Published private(set) var progress: CourseProgress
    private let url: URL
    private let demo: Bool
    private let arguments = ProcessInfo.processInfo.arguments

    init() {
        let arguments = ProcessInfo.processInfo.arguments
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        url = directory.appendingPathComponent("progress.json")
        demo = arguments.contains("-demoProgress") || arguments.contains("-freshStart")
        if arguments.contains("-freshStart") {
            progress = CourseProgress()
        } else if demo {
            progress = ProgressStore.demoProgress()
        } else if let data = try? Data(contentsOf: url), let saved = try? JSONDecoder().decode(CourseProgress.self, from: data) {
            progress = saved
        } else {
            // Carry over XP and streak from the first builds.
            var migrated = CourseProgress()
            let defaults = UserDefaults.standard
            migrated.xp = defaults.integer(forKey: "xp")
            migrated.streak = defaults.integer(forKey: "streak")
            migrated.bestStreak = migrated.streak
            migrated.lastPracticeDay = defaults.string(forKey: "lastPracticeDay")
            progress = migrated
        }
        // Badges for totals reached before achievements existed are recorded quietly, without a celebration.
        if progress.achievements.isEmpty && progress.lessonsDone > 0 {
            _ = progress.claimAchievements()
            save()
        }
    }

    // MARK: - Lessons and activities

    /// Books a finished lesson and reports what changed.
    func finish(_ model: LessonModel) -> Outcome {
        let before = model.plan.chapterID.map { progress.level($0) } ?? 0
        let levelBefore = progress.playerLevel
        let stampsBefore = Set(progress.stamps.keys)
        let practisedBefore = progress.practisedToday(now: .now)
        let questsBefore = progress.quests(now: .now)
        progress.finish(model.summary, now: .now)
        let unlocks = progress.claimAchievements()
        let monthly = progress.claimMonthlyBadge(now: .now)
        save()
        let after = model.plan.chapterID.map { progress.level($0) } ?? 0
        let newStamp = Set(progress.stamps.keys).subtracting(stampsBefore).first
        let stampChapter = newStamp.flatMap { id in model.plan.chapters.first { $0.id == id }?.number }
        let today = progress.today(now: .now)
        if arguments.contains("-celebrate") {
            return Outcome(stepUnlocked: true, streakExtended: true, streak: progress.streak, todayXP: today.xp,
                           goal: progress.dailyGoal, quests: progress.quests(now: .now),
                           questsBefore: progress.quests(now: .now).map {
                               Quest(id: $0.id, title: $0.title, target: $0.target, progress: max(0, $0.progress - 1))
                           },
                           chestReady: true,
                           levelBefore: PlayerLevel.of(xp: 1100), levelAfter: PlayerLevel.of(xp: 1130),
                           stampChapter: model.plan.chapters.first?.number ?? 3,
                           unlocks: [AchievementUnlock(achievementID: "perfect", title: "Flawless", icon: "sparkles", tier: 2,
                                                       detail: "Finish 10 lessons without a mistake")],
                           monthly: nil)
        }
        return Outcome(stepUnlocked: after > before, streakExtended: !practisedBefore, streak: progress.streak,
                       todayXP: today.xp, goal: progress.dailyGoal, quests: progress.quests(now: .now),
                       questsBefore: questsBefore, chestReady: progress.canOpenChest(now: .now), levelBefore: levelBefore,
                       levelAfter: progress.playerLevel, stampChapter: stampChapter, unlocks: unlocks, monthly: monthly)
    }

    /// Books a mini-game or writing task: XP, streak, daily goal, bests and badges.
    func finishActivity(_ activity: Activity, score: Int, xp: Int) -> ActivityOutcome {
        let levelBefore = progress.playerLevel
        let practisedBefore = progress.practisedToday(now: .now)
        let bestKey = activity == .speed ? "speedBest" : "sortBest"
        let bestBefore = progress.counter(bestKey)
        progress.finishActivity(activity, score: score, xp: xp, now: .now)
        let unlocks = progress.claimAchievements()
        let monthly = progress.claimMonthlyBadge(now: .now)
        save()
        let best = progress.counter(bestKey)
        return ActivityOutcome(xp: xp, best: best, newBest: activity != .writing && score > bestBefore && score > 0,
                               streakExtended: !practisedBefore, streak: progress.streak, levelBefore: levelBefore,
                               levelAfter: progress.playerLevel, unlocks: unlocks, monthly: monthly)
    }

    func isWritingDone(_ id: String) -> Bool { progress.counters["w:" + id] != nil }

    func markWritingDone(_ id: String) {
        progress.counters["w:" + id] = 1
        save()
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

    /// Stamps for towns finished in builds that had no stamps yet, recorded quietly.
    func backfillStamps(chapters: [Chapter]) {
        let day = progress.lastPracticeDay ?? CourseProgress.day(.now, .current)
        var changed = false
        for chapter in chapters where progress.isDone(chapter) && progress.stamps[chapter.id] == nil {
            progress.stamps[chapter.id] = day
            changed = true
        }
        guard changed else { return }
        _ = progress.claimAchievements()
        save()
    }

    /// Starts the journey at a later chapter: everything before it counts as done.
    func start(atChapter number: Int, chapters: [Chapter]) {
        progress.markDone(before: number, in: chapters, now: .now)
        _ = progress.claimAchievements()
        save()
    }

    // MARK: - Backup

    /// A copy of your progress for the share sheet.
    func exportFile() -> URL? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let data = try? encoder.encode(progress) else { return nil }
        let name = "Fleka progress \(CourseProgress.day(.now, .current)).json"
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        do {
            try data.write(to: file, options: .atomic)
            return file
        } catch {
            return nil
        }
    }

    /// Reads a progress file picked in Files, without applying it.
    func readBackup(at file: URL) throws -> CourseProgress {
        let scoped = file.startAccessingSecurityScopedResource()
        defer { if scoped { file.stopAccessingSecurityScopedResource() } }
        return try JSONDecoder().decode(CourseProgress.self, from: Data(contentsOf: file))
    }

    func replace(with backup: CourseProgress) {
        progress = backup
        save()
    }

    /// Deletes all progress; the welcome screens come back on the next launch.
    func reset() {
        progress = CourseProgress()
        UserDefaults.standard.set(false, forKey: Settings.onboarded)
        save()
    }

    private func save() {
        guard !demo else { return }
        if let data = try? JSONEncoder().encode(progress) {
            try? data.write(to: url, options: .atomic)
        }
    }

    // MARK: - Demo

    /// For CI screenshots: a learner who has visited the towns of EC 1–9 and is two steps into EC 10.
    private static func demoProgress() -> CourseProgress {
        var demo = CourseProgress()
        let calendar = Calendar.current
        let chapters = (Bundle.main.urls(forResourcesWithExtension: "json", subdirectory: "chapters") ?? [])
            .compactMap { try? JSONDecoder().decode(Chapter.self, from: Data(contentsOf: $0)) }
            .sorted { $0.number < $1.number }
        func daysAgo(_ n: Int) -> Date { calendar.date(byAdding: .day, value: -n, to: .now) ?? .now }
        var pointIndex = 0
        for chapter in chapters where chapter.number <= 10 {
            let steps = LessonPlanner.steps(for: chapter).count
            let done = chapter.number < 10
            demo.levels[chapter.id] = done ? steps : 2
            let points = done ? chapter.grammarPoints : Array(chapter.grammarPoints.prefix(1))
            demo.introducedPoints.formUnion(points.map(\.id))
            demo.seenWords.formUnion((chapter.words ?? []).map(\.lemma))
            if done { demo.stamps[chapter.id] = CourseProgress.day(daysAgo(40 - chapter.number * 4), calendar) }
            for point in points {
                pointIndex += 1
                let age = Double(pointIndex % 9 + 1)
                let stability = Double(pointIndex % 5) * 3 + 1
                demo.memory[point.id] = MemoryState(stability: stability, difficulty: 5,
                                                    lastReview: .now.addingTimeInterval(-age * 86_400),
                                                    due: .now.addingTimeInterval((stability - age) * 86_400),
                                                    reps: 2, lapses: pointIndex % 3 == 0 ? 1 : 0)
            }
        }
        demo.xp = 1240
        demo.lessonsDone = 57
        demo.streak = 9
        demo.bestStreak = 12
        demo.streakFreezes = 1
        demo.dailyGoal = 20
        demo.lastPracticeDay = CourseProgress.day(.now, calendar)
        for n in 0..<24 where n != 10 && n != 15 && n != 16 {
            var stats = DayStats()
            stats.xp = n == 0 ? 12 : 14 + (n * 7) % 23
            stats.lessons = n == 0 ? 1 : 2
            stats.bestCombo = 6
            demo.days[CourseProgress.day(daysAgo(n), calendar)] = stats
        }
        demo.frozenDays = [CourseProgress.day(daysAgo(10), calendar)]
        demo.counters = ["perfect": 6, "spoken": 48, "bestCombo": 14, "reviews": 9, "fixed": 23,
                         "speedBest": 17, "speedRounds": 4, "sorted": 64, "sortBest": 18, "written": 3, "early": 1]
        demo.monthlyBadges = ["2026-11"]
        demo.mistakes = ["ec02.s15.pick": .now, "ec03.s3.pick": .now, "ec03.s7.translate": .now]
        _ = demo.claimAchievements()
        return demo
    }
}
