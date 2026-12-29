import Foundation
import FlekaCore
import WidgetKit

/// What a lesson session plays: its exercises, plus the chapters that own their sentences and word forms.
struct LessonPlan: Identifiable {
    enum Kind { case lesson, review, practice, test }

    /// Where a passed test takes you, and how many mistakes end it.
    struct Jump: Equatable {
        let chapterID: String
        let step: Int
        let hearts: Int
    }

    let id = UUID()
    let kind: Kind
    let title: String
    let exercises: [Exercise]
    let chapters: [Chapter]
    let chapterID: String?
    let step: Int?
    /// Steps in the lesson's chapter, so finishing the last one stamps the town.
    var chapterSteps: Int? = nil
    /// The weak spot this session practises.
    var spotKey: String? = nil
    /// The weak spots a mixed session practises.
    var spotKeys: [String] = []
    /// Set for a test: the locked step it opens.
    var jump: Jump? = nil
    /// A writing task picked in Practice.
    var prompt: WritingPrompt? = nil

    /// The chapter this step belongs to, and the step itself.
    var chapter: Chapter? { chapterID.flatMap { id in chapters.first { $0.id == id } } }
    private var pathStep: Step? {
        guard let step, let chapter else { return nil }
        let steps = LessonPlanner.steps(for: chapter)
        return steps.indices.contains(step) ? steps[step] : nil
    }
    /// The story this step tells, if it is one.
    var story: Story? {
        if case let .story(story)? = pathStep { return story }
        return nil
    }
    /// What to say or write, if this is your turn.
    var tasks: [WritingPrompt]? {
        if let prompt { return [prompt] }
        if case let .yourTurn(tasks)? = pathStep { return tasks }
        return nil
    }
    /// The chapters this step repeats, if it is a review on the path.
    var reviewed: ClosedRange<Int>? {
        if case let .review(range)? = pathStep { return range }
        return nil
    }
    /// The chapter a passed test opens.
    var target: Chapter? { jump.flatMap { jump in chapters.first { $0.id == jump.chapterID } } }
    /// The grammar point this step teaches, if it is a learn step.
    var learnedPoint: GrammarPoint? {
        if case let .learn(point)? = pathStep { return point }
        return nil
    }

    static var speaking: Bool { Settings.speakingAllowed }

    /// Drops listening items while "Can't listen now" is on.
    private static func playable(_ exercises: [Exercise]) -> [Exercise] {
        guard !Settings.listeningAllowed else { return exercises }
        return exercises.filter { $0.mode != .listen }
    }

    /// One step of a chapter; `chapters` is the whole course, so older rules can come back in it.
    static func lesson(_ chapter: Chapter, step: Int, in chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary,
                       seed: UInt64 = .random(in: 0...UInt64.max)) -> LessonPlan {
        let steps = LessonPlanner.steps(for: chapter)
        let index = min(max(step, 0), steps.count - 1)
        let earlier = chapters.filter { $0.number < chapter.number }
        let exercises = LessonPlanner.lesson(chapter: chapter, step: index, seed: seed, learner: Learner(progress), earlier: earlier,
                                             vocabulary: vocabulary, speaking: speaking)
        return LessonPlan(kind: .lesson, title: steps[index].title, exercises: playable(exercises),
                          chapters: earlier + [chapter], chapterID: chapter.id, step: index, chapterSteps: steps.count)
    }

    /// The test that opens a locked step: it covers everything you'd skip.
    static func test(to chapter: Chapter, step: Int, in chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary,
                     seed: UInt64 = .random(in: 0...UInt64.max)) -> LessonPlan? {
        let points = progress.skipped(to: chapter, step: step, in: chapters)
        let exercises = LessonPlanner.test(points: points, chapters: chapters, seed: seed, learner: Learner(progress), vocabulary: vocabulary)
        guard !exercises.isEmpty else { return nil }
        return LessonPlan(kind: .test, title: "Test: \(Journey.stop(chapter: chapter.number).town)", exercises: exercises,
                          chapters: chapters, chapterID: nil, step: nil,
                          jump: Jump(chapterID: chapter.id, step: step, hearts: LessonPlanner.testSize(points: points.count).hearts))
    }

    static func review(_ chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary) -> LessonPlan? {
        let exercises = LessonPlanner.review(chapters: chapters, memory: progress.memory,
                                             mistakes: earlierMistakes(chapters, progress: progress), now: .now,
                                             seed: .random(in: 0...UInt64.max), learner: Learner(progress),
                                             vocabulary: vocabulary, speaking: speaking)
        guard !playable(exercises).isEmpty else { return nil }
        return LessonPlan(kind: .review, title: "Review", exercises: playable(exercises), chapters: chapters,
                          chapterID: nil, step: nil)
    }

    /// The mistakes that come back in the next review.
    static func earlierMistakes(_ chapters: [Chapter], progress: CourseProgress) -> [Exercise] {
        LessonPlanner.earlierMistakes(chapters: chapters, progress: progress, now: .now, speaking: speaking, listening: Settings.listeningAllowed)
    }

    /// One writing task as a chat with Grandma. It's no step of the path, which stays where it is.
    static func writing(_ prompt: WritingPrompt, in chapter: Chapter, chapters: [Chapter]) -> LessonPlan {
        LessonPlan(kind: .practice, title: "Write", exercises: [], chapters: chapters.filter { $0.number <= chapter.number },
                   chapterID: chapter.id, step: nil, prompt: prompt)
    }

    static func practice(_ kind: PracticeKind, chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary) -> LessonPlan? {
        let exercises = LessonPlanner.practice(kind, chapters: chapters, progress: progress, vocabulary: vocabulary,
                                               seed: .random(in: 0...UInt64.max))
        guard !exercises.isEmpty else { return nil }
        return LessonPlan(kind: .practice, title: kind == .listening ? "Listening workout" : "Speaking workout",
                          exercises: exercises, chapters: chapters, chapterID: nil, step: nil)
    }

    /// Practice for a weak spot; falls back to its grammar point when there are too few new sentences.
    static func weakSpot(_ spot: WeakSpot, chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary,
                         analyzer: ErrorAnalyzer) -> LessonPlan? {
        var exercises = LessonPlanner.weakSpot(spot, chapters: chapters, progress: progress, analyzer: analyzer,
                                               seed: .random(in: 0...UInt64.max), speaking: speaking,
                                               listening: Settings.listeningAllowed)
        if exercises.isEmpty {
            let id: String? = switch SpotKey(spot.key) {
            case let .point(id): id
            case let .skill(id): Skill.with(id: id)?.points.first
            case .word: nil
            }
            guard let id else { return nil }
            exercises = playable(LessonPlanner.point(id, chapters: chapters, seed: .random(in: 0...UInt64.max),
                                                     learner: Learner(progress), vocabulary: vocabulary, speaking: speaking))
        }
        guard !exercises.isEmpty else { return nil }
        return LessonPlan(kind: .practice, title: SpotInfo(key: spot.key, chapters: chapters)?.title ?? "Weak spot",
                          exercises: exercises, chapters: chapters, chapterID: nil, step: nil, spotKey: spot.key)
    }

    /// One session for all weak spots that can move forward today. If there's only one, that's its own practice.
    static func weakSpots(chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary, analyzer: ErrorAnalyzer) -> LessonPlan? {
        let open = progress.openSpots(now: .now)
        if open.count == 1 {
            return weakSpot(open[0], chapters: chapters, progress: progress, vocabulary: vocabulary, analyzer: analyzer)
        }
        let exercises = LessonPlanner.weakSpots(chapters: chapters, progress: progress, analyzer: analyzer, now: .now,
                                                seed: .random(in: 0...UInt64.max), speaking: speaking,
                                                listening: Settings.listeningAllowed)
        guard !exercises.isEmpty else { return nil }
        let tested = exercises.reduce(into: Set<String>()) { $0.formUnion(analyzer.tested($1)) }
        return LessonPlan(kind: .practice, title: "Weak spots", exercises: exercises, chapters: chapters, chapterID: nil, step: nil,
                          spotKeys: open.map(\.key).filter(tested.contains))
    }

    /// Practice for the words you keep looking up or, before there are any, for the ones you looked up once.
    static func words(_ list: [LookedUpWord], chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary) -> LessonPlan? {
        let weak = list.filter(\.lookup.isWeak)
        let exercises = LessonPlanner.words((weak.isEmpty ? list : weak).map(\.id), chapters: chapters, progress: progress,
                                            vocabulary: vocabulary, seed: .random(in: 0...UInt64.max), speaking: speaking,
                                            listening: Settings.listeningAllowed)
        guard !exercises.isEmpty else { return nil }
        return LessonPlan(kind: .practice, title: "Your words", exercises: exercises, chapters: chapters, chapterID: nil, step: nil)
    }

    static func point(_ point: GrammarPoint, chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary) -> LessonPlan? {
        let exercises = LessonPlanner.point(point.id, chapters: chapters, seed: .random(in: 0...UInt64.max),
                                            learner: Learner(progress), vocabulary: vocabulary, speaking: speaking)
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
        /// Weak spots this lesson fixed, and ones it brought to light.
        var fixedSpots: [String] = []
        var foundSpots: [String] = []
        /// Rules you still knew after a week or more.
        var kept: [Recall] = []

        var leveledUp: Bool { levelAfter.number > levelBefore.number }
    }

    /// What the result screen shows after a mini-game.
    struct ActivityOutcome {
        let xp: Int
        let best: Int
        let newBest: Bool
        let newStar: Bool
        let streakExtended: Bool
        let streak: Int
        let levelBefore: PlayerLevel
        let levelAfter: PlayerLevel
        let unlocks: [AchievementUnlock]
    }

    @Published private(set) var progress: CourseProgress
    private let url: URL
    private let demo: Bool
    /// Screenshots run without network or saved progress.
    var isDemo: Bool { demo }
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
            // A file this build can't read is set aside, never overwritten. Without a file this does nothing.
            try? FileManager.default.moveItem(at: url, to: directory.appendingPathComponent("progress-unreadable-\(Int(Date().timeIntervalSince1970)).json"))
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
        // Widgets added before an update, or before this launch, get today's numbers.
        shareWithWidgets()
    }

    // MARK: - Lessons and activities

    /// Books a finished lesson and reports what changed.
    func finish(_ model: LessonModel) -> Outcome {
        let before = model.plan.chapterID.map { progress.level($0) } ?? 0
        let levelBefore = progress.playerLevel
        let stampsBefore = Set(progress.stamps.keys)
        let practisedBefore = progress.practisedToday(now: .now)
        let questsBefore = progress.quests(now: .now)
        let weakBefore = progress.weakSpots().map(\.key)
        let kept = progress.finish(model.summary, now: .now)
        if let jump = model.plan.jump, let target = model.plan.target, model.testPassed {
            progress.jump(to: target, step: jump.step, in: model.plan.chapters, now: .now)
        }
        let weakAfter = progress.weakSpots().map(\.key)
        let unlocks = progress.claimAchievements()
        save()
        backUp()
        let after = model.plan.chapterID.map { progress.level($0) } ?? 0
        let newStamp = Set(progress.stamps.keys).subtracting(stampsBefore).first
        // A passed test stamps every town on the way: no single one to celebrate.
        let stampChapter = model.isTest ? nil : newStamp.flatMap { id in model.plan.chapters.first { $0.id == id }?.number }
        let today = progress.today(now: .now)
        if arguments.contains("-celebrate") {
            return Outcome(stepUnlocked: true, streakExtended: true, streak: progress.streak, todayXP: today.xp,
                           goal: progress.dailyGoal, quests: progress.quests(now: .now),
                           questsBefore: progress.quests(now: .now).map {
                               Quest(id: $0.id, title: $0.title, target: $0.target, progress: max(0, $0.progress - 1))
                           },
                           chestReady: true,
                           levelBefore: PlayerLevel.of(xp: 1100), levelAfter: PlayerLevel.of(xp: 1130),
                           stampChapter: model.plan.chapter?.number ?? 3,
                           unlocks: [AchievementUnlock(achievementID: "perfect", title: "Flawless", icon: "sparkles", tier: 2,
                                                       detail: "Finish 10 lessons without a mistake")],
                           kept: [Recall(day: CourseProgress.day(.now, .current), point: "ec05.no-change", gap: 16, knew: true, mode: .type)])
        }
        return Outcome(stepUnlocked: after > before, streakExtended: !practisedBefore, streak: progress.streak,
                       todayXP: today.xp, goal: progress.dailyGoal, quests: progress.quests(now: .now),
                       questsBefore: questsBefore, chestReady: progress.canOpenChest(now: .now), levelBefore: levelBefore,
                       levelAfter: progress.playerLevel, stampChapter: stampChapter, unlocks: unlocks,
                       fixedSpots: weakBefore.filter { !weakAfter.contains($0) },
                       foundSpots: weakAfter.filter { !weakBefore.contains($0) }, kept: kept)
    }

    /// Files what Gemini found in a writing task, so it counts towards weak spots.
    func fileWriting(_ errors: [GradeResult.Fix], prompt: String, analyzer: ErrorAnalyzer) {
        let findings = errors.map {
            analyzer.writingFinding(wrong: $0.wrong, right: $0.right, category: $0.category, known: progress.introducedPoints)
        }
        progress.bookWriting(findings, prompt: prompt, now: .now)
        save()
    }

    /// Books a round of a mini-game: XP, streak, daily goal, bests, badges and the star, if you made it.
    func finish(_ game: MiniGame, level: GameLevel, at spot: String, score: Int) -> ActivityOutcome {
        let bestKey: String? = switch game {
        case .speed: "speedBest"
        case .sort: "sortBest"
        case .lives: "livesBest"
        default: nil
        }
        return book(bestKey: bestKey, score: score, xp: level.xp(for: score)) {
            $0.finish(game, level: level, at: spot, score: score, now: .now)
        }
    }

    /// Books a round of Cyrillic.
    func finishActivity(_ activity: Activity, score: Int, xp: Int) -> ActivityOutcome {
        book(bestKey: nil, score: score, xp: xp) {
            $0.finishActivity(activity, score: score, xp: xp, now: .now)
            return false
        }
    }

    /// `change` books it and says whether it won a star.
    private func book(bestKey: String?, score: Int, xp: Int, change: (inout CourseProgress) -> Bool) -> ActivityOutcome {
        let levelBefore = progress.playerLevel
        let practisedBefore = progress.practisedToday(now: .now)
        let bestBefore = bestKey.map(progress.counter) ?? 0
        let newStar = change(&progress)
        let unlocks = progress.claimAchievements()
        save()
        backUp()
        return ActivityOutcome(xp: xp, best: bestKey.map(progress.counter) ?? 0, newBest: bestKey != nil && score > bestBefore,
                               newStar: newStar, streakExtended: !practisedBefore, streak: progress.streak, levelBefore: levelBefore,
                               levelAfter: progress.playerLevel, unlocks: unlocks)
    }

    // MARK: - Flags

    func add(flag: ItemFlag) {
        progress.add(flag: flag)
        save()
    }

    func removeFlag(_ id: String) {
        progress.removeFlag(id)
        save()
    }

    func isWritingDone(_ id: String) -> Bool { progress.counters["w:" + id] != nil }

    func markWritingDone(_ id: String) {
        progress.counters["w:" + id] = 1
        save()
    }

    func isCyrillicDone(_ group: Int) -> Bool { progress.counters["cyr:\(group)"] != nil }

    func markCyrillicDone(_ group: Int) {
        progress.counters["cyr:\(group)"] = 1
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

    /// Fits progress from an earlier build to the course as it is now.
    func upgrade(for chapters: [Chapter]) {
        let flagged = progress.weakSpots().count
        progress.flagPatterns(now: .now)
        if progress.weakSpots().count != flagged { save() }
        guard progress.version < CourseProgress.currentVersion else { return }
        progress.upgrade(for: chapters)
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

    private var today: String { CourseProgress.day(.now, .current) }

    private func exportData() -> Data? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(progress)
    }

    /// A copy of your progress for the share sheet.
    func exportFile() -> URL? {
        guard let data = exportData() else { return nil }
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(Backup.fileName(today))
        do {
            try data.write(to: file, options: .atomic)
            return file
        } catch {
            return nil
        }
    }

    /// Copies your progress to the backup folder, if you have picked one.
    func backUp(done: (@Sendable () -> Void)? = nil) {
        guard !demo, Backup.folder != nil, let data = exportData() else { return }
        Backup.save(data, day: today, done: done)
    }

    /// Reads a progress file picked in Files, without applying it.
    func readBackup(at file: URL) throws -> CourseProgress {
        let scoped = file.startAccessingSecurityScopedResource()
        defer { if scoped { file.stopAccessingSecurityScopedResource() } }
        return try JSONDecoder().decode(CourseProgress.self, from: Data(contentsOf: file))
    }

    func replace(with backup: CourseProgress, chapters: [Chapter]) {
        progress = backup
        progress.upgrade(for: chapters)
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
        shareWithWidgets()
    }

    /// Hands the widgets your streak and has them redraw.
    private func shareWithWidgets() {
        guard !demo else { return }
        WidgetShare.write(StreakSnapshot(progress))
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// Hands the learning widgets words and questions out of what you've covered. Called as you leave the app.
    func shareDeck(_ chapters: [Chapter], vocabulary: Vocabulary) {
        guard !demo, !chapters.isEmpty else { return }
        WidgetShare.write(WidgetDeck(progress, chapters: chapters, vocabulary: vocabulary, now: .now))
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Demo

    /// For CI screenshots: a learner who has visited the towns of EC 1–9 and is two steps into EC 10,
    /// or as far as -demoChapter and -demoStep say.
    private static func demoProgress() -> CourseProgress {
        var demo = CourseProgress()
        let calendar = Calendar.current
        let arguments = ProcessInfo.processInfo.arguments
        func number(after flag: String) -> Int? {
            guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return nil }
            return Int(arguments[index + 1])
        }
        let current = number(after: "-demoChapter") ?? 10
        let stepsDone = number(after: "-demoStep") ?? 2
        let chapters = (Bundle.main.urls(forResourcesWithExtension: "json", subdirectory: "chapters") ?? [])
            .compactMap { try? JSONDecoder().decode(Chapter.self, from: Data(contentsOf: $0)) }
            .sorted { $0.number < $1.number }
        func daysAgo(_ n: Int) -> Date { calendar.date(byAdding: .day, value: -n, to: .now) ?? .now }
        var pointIndex = 0
        for chapter in chapters where chapter.number <= current {
            let steps = LessonPlanner.steps(for: chapter).count
            let done = chapter.number < current
            demo.levels[chapter.id] = done ? steps : stepsDone
            let points = done ? chapter.grammarPoints : Array(chapter.grammarPoints.prefix(max(1, stepsDone - 1)))
            demo.introducedPoints.formUnion(points.map(\.id))
            demo.seenWords.formUnion((chapter.words ?? []).map(\.lemma))
            if done { demo.stamps[chapter.id] = CourseProgress.day(daysAgo(max(0, 40 - chapter.number * 4)), calendar) }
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
                         "speedBest": 17, "speedRounds": 4, "sorted": 64, "sortBest": 18, "written": 3, "early": 1,
                         "pairsRounds": 3, "stars:ec09-2": 3, "stars:ec09-6": 1, "stars:ec08-2": 2, "stars:pairs": 1]
        if ProcessInfo.processInfo.arguments.contains("-demoFlags") {
            for (id, reason, note, typed) in [("ec05.s22.translate", ItemFlag.Reason.croatian, "Does anyone say this?", "Ana vidi magarca."),
                                              ("ec07.s26.translate", .answer, "", "Sutra dolazim natrag.")] {
                let chapter = chapters.first { $0.exercises.contains { $0.id == id } }
                guard let chapter, let item = chapter.exercises.first(where: { $0.id == id }) else { continue }
                demo.add(flag: ItemFlag(exercise: item, sentence: chapter.sentence(item.sentence), reason: reason, note: note,
                                        typed: typed, date: .now, version: "0.1.30"))
            }
        }
        if !ProcessInfo.processInfo.arguments.contains("-noSpots") { demoErrors(into: &demo, chapters: chapters) }
        demo.mistakes = ["ec02.s15.pick": .now, "ec03.s3.pick": .now, "ec03.s7.translate": .now]
        _ = demo.claimAchievements()
        return demo
    }
    /// For CI screenshots: a few typical errors, booked the way real lessons book them.
    private static func demoErrors(into demo: inout CourseProgress, chapters: [Chapter]) {
        let analyzer = ErrorAnalyzer(chapters: chapters)
        let typing = chapters.filter { $0.number <= 9 }.flatMap(\.exercises).filter { $0.type == .translate }
        func make(_ key: String, _ swap: (String) -> String?, wrong: Int, right: Int, daysAgo: Double) {
            let pool = typing.filter { analyzer.tested($0).contains(key) }
            let missed = pool.compactMap { exercise -> Attempt? in
                guard let answer = exercise.acceptedAnswers.first, let typed = swap(answer), typed != answer else { return nil }
                let result = AnswerChecker.check(typed, accepted: exercise.acceptedAnswers, lexicon: analyzer.lexicon)
                let findings = analyzer.findings(for: exercise, typed: typed, result: result, known: demo.introducedPoints)
                guard !result.accepted, findings.contains(where: { $0.key == key }) else { return nil }
                return Attempt(exercise: exercise, right: false, seconds: 14, findings: findings)
            }.prefix(wrong)
            let used = Set(missed.map(\.exercise.id))
            let good = pool.filter { !used.contains($0.id) }.prefix(right)
                .map { Attempt(exercise: $0, right: true, seconds: 9, tested: [key]) }
            demo.bookAttempts(Array(missed) + good, now: .now.addingTimeInterval(-daysAgo * 86_400))
        }
        func replace(_ pairs: [String: String]) -> (String) -> String? {
            { answer in
                var words = answer.split(separator: " ").map(String.init)
                guard let i = words.firstIndex(where: { pairs[$0.trimmingCharacters(in: .punctuationCharacters)] != nil }) else { return nil }
                let core = words[i].trimmingCharacters(in: .punctuationCharacters)
                words[i] = words[i].replacingOccurrences(of: core, with: pairs[core] ?? core)
                return words.joined(separator: " ")
            }
        }
        make("acc-live", replace(["brata": "brat", "psa": "pas", "Ivana": "Ivan", "konobara": "konobar", "Marka": "Marko",
                                  "Gorana": "Goran", "magarca": "magarac", "konja": "konj"]), wrong: 4, right: 2, daysAgo: 2)
        make("se", { $0.contains(" se ") ? $0.replacingOccurrences(of: " se ", with: " ") : nil }, wrong: 3, right: 1, daysAgo: 1)
        make("prep", { $0.contains(" na ") ? $0.replacingOccurrences(of: " na ", with: " u ") : nil }, wrong: 3, right: 0, daysAgo: 1)
    }
}
