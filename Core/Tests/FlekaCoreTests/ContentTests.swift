import Foundation
import XCTest
@testable import FlekaCore

/// Checks every shipped chapter file, and the lesson planner and progress logic built on them.
final class ContentTests: XCTestCase {
    static let chaptersURL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().appendingPathComponent("content/chapters")

    func loadChapters() throws -> [Chapter] {
        let files = try FileManager.default.contentsOfDirectory(at: Self.chaptersURL, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
        XCTAssertFalse(files.isEmpty, "no chapter files at \(Self.chaptersURL.path)")
        return try files.map { try JSONDecoder().decode(Chapter.self, from: Data(contentsOf: $0)) }
            .sorted { $0.number < $1.number }
    }

    func testEveryExerciseIsConsistent() throws {
        for chapter in try loadChapters() {
            let pointIDs = Set(chapter.grammarPoints.map(\.id))
            XCTAssertEqual(Set(chapter.exercises.map(\.id)).count, chapter.exercises.count, "\(chapter.id): duplicate ids")
            for exercise in chapter.exercises {
                let label = "\(exercise.id)"
                XCTAssertNotNil(exercise.type, "\(label): unknown kind")
                let sentence = try XCTUnwrap(chapter.sentence(exercise.sentence), "\(label): missing sentence")
                let points = exercise.points ?? []
                XCTAssertFalse(points.isEmpty, "\(label): no grammar point")
                XCTAssertTrue(points.allSatisfy(pointIDs.contains), "\(label): unknown grammar point")
                switch exercise.type {
                case .pickForm?, .chips?:
                    let answer = try XCTUnwrap(exercise.answer, label)
                    let options = exercise.options ?? []
                    XCTAssertTrue(options.contains(answer), "\(label): answer not among options")
                    XCTAssertEqual(Set(options).count, options.count, "\(label): duplicate options")
                    XCTAssertEqual(Blank.fill(exercise.prompt ?? "", with: answer).sentence, sentence.hr, label)
                case .build?:
                    var tiles = exercise.tiles ?? []
                    for word in Normalizer.displayTokens(sentence.hr) {
                        let index = try XCTUnwrap(tiles.firstIndex(of: word), "\(label): no tile for \(word)")
                        tiles.remove(at: index)
                    }
                    fallthrough
                default:
                    let result = AnswerChecker.check(sentence.hr, accepted: exercise.acceptedAnswers, lexicon: chapter.lexicon)
                    XCTAssertTrue(result.accepted, "\(label): the sentence itself is not accepted")
                }
            }
        }
    }

    func testLessonsAreVariedAndRepeatable() throws {
        for chapter in try loadChapters() {
            for level in 1...3 {
                let lesson = LessonPlanner.lesson(chapter: chapter, level: level, seed: 42)
                XCTAssertEqual(lesson.count, min(LessonPlanner.lessonLength, chapter.exercises.count), chapter.id)
                XCTAssertEqual(lesson, LessonPlanner.lesson(chapter: chapter, level: level, seed: 42))
                XCTAssertEqual(lesson.map(\.stage), lesson.map(\.stage).sorted(), "easier stages come first")
                if level == 1 { XCTAssertFalse(lesson.contains { $0.stage == 3 }, "no speaking at level 1") }
                let sentences = lesson.compactMap(\.sentence)
                if chapter.sentences.count >= LessonPlanner.lessonLength {
                    XCTAssertEqual(Set(sentences).count, sentences.count, "\(chapter.id) level \(level): repeated sentence")
                }
            }
            let quiet = LessonPlanner.lesson(chapter: chapter, level: 3, seed: 7, speaking: false)
            XCTAssertFalse(quiet.contains { $0.stage == 3 })
        }
    }

    func testReviewDrawsOnlyDuePoints() throws {
        let chapters = try loadChapters()
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let past = now.addingTimeInterval(-86_400), future = now.addingTimeInterval(86_400 * 5)
        let due = chapters[2].grammarPoints[0].id, later = chapters[2].grammarPoints[1].id
        let memory = [
            due: MemoryState(stability: 1, difficulty: 5, lastReview: past, due: past, reps: 1, lapses: 0),
            later: MemoryState(stability: 5, difficulty: 5, lastReview: past, due: future, reps: 1, lapses: 0),
        ]
        XCTAssertEqual(LessonPlanner.duePoints(chapters: chapters, memory: memory, now: now), [due])
        let review = LessonPlanner.review(chapters: chapters, memory: memory, now: now, seed: 1)
        XCTAssertFalse(review.isEmpty)
        XCTAssertTrue(review.allSatisfy { ($0.points ?? []).contains(due) })
        XCTAssertTrue(LessonPlanner.review(chapters: chapters, memory: [:], now: now, seed: 1).isEmpty)
    }

    func testProgressBooksStreakLevelsAndMemory() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let day1 = Date(timeIntervalSince1970: 1_800_000_000)
        var progress = CourseProgress()
        progress.finishLesson(chapterID: "ec02", level: 1, xp: 120, results: ["ec02.pres3": PointResult(correct: 3, total: 3)],
                              now: day1, calendar: calendar)
        XCTAssertEqual(progress.streak, 1)
        XCTAssertEqual(progress.level("ec02"), 1)
        let firstDue = try XCTUnwrap(progress.memory["ec02.pres3"]?.due)
        XCTAssertGreaterThan(firstDue, day1)

        progress.finishLesson(chapterID: "ec02", level: 1, xp: 50, results: [:], now: day1.addingTimeInterval(3600), calendar: calendar)
        XCTAssertEqual(progress.streak, 1, "same day keeps the streak")
        progress.finishLesson(chapterID: "ec02", level: 2, xp: 50, results: ["ec02.pres3": PointResult(correct: 1, total: 4)],
                              now: day1.addingTimeInterval(86_400), calendar: calendar)
        XCTAssertEqual(progress.streak, 2, "next day extends it")
        XCTAssertEqual(progress.level("ec02"), 2)
        XCTAssertEqual(progress.memory["ec02.pres3"]?.lapses, 1, "a bad review counts as a lapse")
        XCTAssertEqual(progress.xp, 220)
        XCTAssertEqual(progress.currentStreak(now: day1.addingTimeInterval(86_400 * 4), calendar: calendar), 0)

        let chapters = try loadChapters()
        XCTAssertTrue(progress.isUnlocked(chapters[0], in: chapters))
        let afterTwo = try XCTUnwrap(chapters.first { $0.number == 3 })
        XCTAssertTrue(progress.isUnlocked(afterTwo, in: chapters))
        let afterThree = try XCTUnwrap(chapters.first { $0.number == 4 })
        XCTAssertFalse(progress.isUnlocked(afterThree, in: chapters))
    }
}
