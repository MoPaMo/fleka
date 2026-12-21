import Foundation
import FlekaCore

/// What a lesson session plays: its exercises, plus the chapters that own their sentences and word forms.
struct LessonPlan: Identifiable {
    let id = UUID()
    let exercises: [Exercise]
    let chapters: [Chapter]
    let chapterID: String?
    let level: Int?
    let tip: TipCard?
    let tipChapter: Chapter?

    static func lesson(_ chapter: Chapter, level: Int, showTip: Bool, seed: UInt64 = .random(in: 0...UInt64.max)) -> LessonPlan {
        LessonPlan(exercises: LessonPlanner.lesson(chapter: chapter, level: level, seed: seed),
                   chapters: [chapter], chapterID: chapter.id, level: level,
                   tip: showTip ? chapter.tip : nil, tipChapter: chapter)
    }

    static func review(_ chapters: [Chapter], memory: [String: MemoryState], now: Date = .now) -> LessonPlan? {
        let exercises = LessonPlanner.review(chapters: chapters, memory: memory, now: now, seed: .random(in: 0...UInt64.max))
        guard !exercises.isEmpty else { return nil }
        return LessonPlan(exercises: exercises, chapters: chapters, chapterID: nil, level: nil, tip: nil, tipChapter: nil)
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
            demo.levels = ["ec01": 3, "ec02": 2, "ec03": 1]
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

    /// Books a finished lesson; returns true when the chapter reached a new level.
    @discardableResult
    func finish(chapterID: String?, level: Int?, xp: Int, results: [String: PointResult]) -> Bool {
        guard let chapterID else {
            progress.finishLesson(chapterID: nil, level: nil, xp: xp, results: results, now: .now)
            save()
            return false
        }
        let before = progress.level(chapterID)
        progress.finishLesson(chapterID: chapterID, level: level, xp: xp, results: results, now: .now)
        save()
        return progress.level(chapterID) > before
    }

    private func save() {
        guard !ProcessInfo.processInfo.arguments.contains("-demoProgress") else { return }
        if let data = try? JSONEncoder().encode(progress) {
            try? data.write(to: url, options: .atomic)
        }
    }
}
