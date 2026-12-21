import Foundation
import FlekaCore

/// What a lesson session plays: its exercises, plus the chapters that own their sentences and word forms.
struct LessonPlan: Identifiable {
    let id = UUID()
    let title: String
    let exercises: [Exercise]
    let chapters: [Chapter]
    let chapterID: String?
    let step: Int?

    static func lesson(_ chapter: Chapter, step: Int, progress: CourseProgress, vocabulary: Vocabulary,
                       seed: UInt64 = .random(in: 0...UInt64.max)) -> LessonPlan {
        let steps = LessonPlanner.steps(for: chapter)
        let index = min(max(step, 0), steps.count - 1)
        return LessonPlan(title: steps[index].title,
                          exercises: LessonPlanner.lesson(chapter: chapter, step: index, seed: seed,
                                                          known: progress.seenWords, vocabulary: vocabulary),
                          chapters: [chapter], chapterID: chapter.id, step: index)
    }

    static func review(_ chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary, now: Date = .now) -> LessonPlan? {
        let exercises = LessonPlanner.review(chapters: chapters, memory: progress.memory, now: now, seed: .random(in: 0...UInt64.max),
                                             known: progress.seenWords, vocabulary: vocabulary)
        guard !exercises.isEmpty else { return nil }
        return LessonPlan(title: "Review", exercises: exercises, chapters: chapters, chapterID: nil, step: nil)
    }
}

/// Loads and saves progress.json in Application Support.
@MainActor
final class ProgressStore: ObservableObject {
    @Published private(set) var progress: CourseProgress
    private let url: URL

    init() {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        url = directory.appendingPathComponent("progress.json")
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-demoProgress") {
            var demo = CourseProgress()
            demo.levels = ["ec01": 4, "ec02": 2]
            demo.xp = 840
            demo.streak = 4
            demo.lastPracticeDay = CourseProgress.day(.now, .current)
            demo.memory["ec02.pres1"] = MemoryState(stability: 1, difficulty: 5, lastReview: .now.addingTimeInterval(-172_800),
                                                    due: .now.addingTimeInterval(-3600), reps: 1, lapses: 0)
            progress = demo
        } else if let data = try? Data(contentsOf: url), let saved = try? JSONDecoder().decode(CourseProgress.self, from: data) {
            progress = saved
        } else {
            // Carry over XP and streak from the Phase 0 builds.
            var migrated = CourseProgress()
            let defaults = UserDefaults.standard
            migrated.xp = defaults.integer(forKey: "xp")
            migrated.streak = defaults.integer(forKey: "streak")
            migrated.lastPracticeDay = defaults.string(forKey: "lastPracticeDay")
            progress = migrated
        }
    }

    /// Books a finished lesson; returns true when the chapter reached a new step.
    @discardableResult
    func finish(_ model: LessonModel) -> Bool {
        let plan = model.plan
        let before = plan.chapterID.map { progress.level($0) } ?? 0
        progress.finishLesson(chapterID: plan.chapterID, step: plan.step, xp: model.xp, results: model.results,
                              seen: model.seenNow, introduced: model.introducedNow, now: .now)
        save()
        guard let chapterID = plan.chapterID else { return false }
        return progress.level(chapterID) > before
    }

    private func save() {
        guard !ProcessInfo.processInfo.arguments.contains("-demoProgress") else { return }
        if let data = try? JSONEncoder().encode(progress) {
            try? data.write(to: url, options: .atomic)
        }
    }
}
