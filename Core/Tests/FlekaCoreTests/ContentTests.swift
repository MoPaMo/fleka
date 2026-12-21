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

    func testEveryWordHasAMeaningAndEveryPointAnIntro() throws {
        let chapters = try loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        for chapter in chapters {
            for sentence in chapter.sentences {
                for token in Normalizer.displayTokens(sentence.hr) {
                    XCTAssertNotNil(vocabulary.entry(token), "\(sentence.id): no meaning for \(token)")
                }
            }
            for point in chapter.grammarPoints {
                let intro = try XCTUnwrap(point.intro, point.id)
                XCTAssertTrue((1...3).contains(intro.count), "\(point.id): intro should be 1 to 3 lines")
                XCTAssertNotNil(chapter.sentence(point.example), "\(point.id): example sentence missing")
            }
        }
    }

    func testLessonsIntroduceOnePointAtATimeAndOnlyKnownWordsForWriting() throws {
        let chapters = try loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        for chapter in chapters {
            let steps = LessonPlanner.steps(for: chapter)
            XCTAssertEqual(steps.count, chapter.grammarPoints.count + LessonPlanner.practiceRounds)
            for (index, step) in steps.enumerated() {
                let lesson = LessonPlanner.lesson(chapter: chapter, step: index, seed: 42, known: [], vocabulary: vocabulary)
                XCTAssertFalse(lesson.isEmpty, "\(chapter.id) step \(index)")
                XCTAssertEqual(lesson, LessonPlanner.lesson(chapter: chapter, step: index, seed: 42, known: [], vocabulary: vocabulary))
                if case let .learn(point) = step {
                    let allowed = Set(chapter.grammarPoints.prefix(index + 1).map(\.id))
                    XCTAssertTrue(lesson.allSatisfy { Set($0.points ?? []).isSubset(of: allowed) }, "\(point.id): a later point leaked in")
                    XCTAssertTrue(lesson.contains { ($0.points ?? []).contains(point.id) })
                    XCTAssertFalse(lesson.contains { $0.stage == 3 }, "no speaking while learning")
                    XCTAssertLessThanOrEqual(lesson.count, LessonPlanner.learnLength)
                }
                // Starting from zero words, every writing item uses only words met earlier in the lesson.
                var met: Set<String> = []
                for exercise in lesson {
                    if exercise.stage > 1 {
                        let missing = Set(vocabulary.lemmas(of: exercise)).subtracting(met)
                        XCTAssertTrue(missing.isEmpty, "\(exercise.id) asks for unseen words \(missing)")
                    }
                    met.formUnion(vocabulary.lemmas(of: exercise))
                }
            }
        }
    }

    func testReviewDrawsOnlyDuePoints() throws {
        let chapters = try loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        let everything = Set(chapters.flatMap { $0.words ?? [] }.map(\.lemma))
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let past = now.addingTimeInterval(-86_400), future = now.addingTimeInterval(86_400 * 5)
        let due = chapters[2].grammarPoints[0].id, later = chapters[2].grammarPoints[1].id
        let memory = [
            due: MemoryState(stability: 1, difficulty: 5, lastReview: past, due: past, reps: 1, lapses: 0),
            later: MemoryState(stability: 5, difficulty: 5, lastReview: past, due: future, reps: 1, lapses: 0),
        ]
        XCTAssertEqual(LessonPlanner.duePoints(chapters: chapters, memory: memory, now: now), [due])
        let review = LessonPlanner.review(chapters: chapters, memory: memory, now: now, seed: 1, known: everything, vocabulary: vocabulary)
        XCTAssertFalse(review.isEmpty)
        XCTAssertTrue(review.allSatisfy { ($0.points ?? []).contains(due) })
        XCTAssertTrue(LessonPlanner.review(chapters: chapters, memory: [:], now: now, seed: 1, known: everything, vocabulary: vocabulary).isEmpty)
    }

    func testProgressBooksStreakStepsWordsAndMemory() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let day1 = Date(timeIntervalSince1970: 1_800_000_000)
        var progress = CourseProgress()
        progress.finishLesson(chapterID: "ec02", step: 0, xp: 120, results: ["ec02.pres3": PointResult(correct: 3, total: 3)],
                              seen: ["čitati", "Ana"], introduced: ["ec02.pres3"], now: day1, calendar: calendar)
        XCTAssertEqual(progress.streak, 1)
        XCTAssertEqual(progress.level("ec02"), 1)
        XCTAssertEqual(progress.seenWords, ["čitati", "Ana"])
        XCTAssertEqual(progress.introducedPoints, ["ec02.pres3"])
        let firstDue = try XCTUnwrap(progress.memory["ec02.pres3"]?.due)
        XCTAssertGreaterThan(firstDue, day1)

        progress.finishLesson(chapterID: "ec02", step: 0, xp: 50, results: [:], now: day1.addingTimeInterval(3600), calendar: calendar)
        XCTAssertEqual(progress.streak, 1, "same day keeps the streak")
        progress.finishLesson(chapterID: "ec02", step: 1, xp: 50, results: ["ec02.pres3": PointResult(correct: 1, total: 4)],
                              now: day1.addingTimeInterval(86_400), calendar: calendar)
        XCTAssertEqual(progress.streak, 2, "next day extends it")
        XCTAssertEqual(progress.level("ec02"), 2)
        XCTAssertEqual(progress.memory["ec02.pres3"]?.lapses, 1, "a bad review counts as a lapse")
        XCTAssertEqual(progress.xp, 220)
        XCTAssertEqual(progress.currentStreak(now: day1.addingTimeInterval(86_400 * 4), calendar: calendar), 0)

        let chapters = try loadChapters()
        var learner = CourseProgress()
        XCTAssertTrue(learner.isUnlocked(chapters[0], in: chapters))
        XCTAssertFalse(learner.isUnlocked(chapters[1], in: chapters))
        learner.levels[chapters[0].id] = chapters[0].grammarPoints.count
        XCTAssertTrue(learner.isUnlocked(chapters[1], in: chapters))
        XCTAssertFalse(learner.isDone(chapters[0]), "practice rounds still open")
    }

    func testOldProgressFilesKeepXPButResetLevels() throws {
        let old = #"{"xp": 300, "streak": 2, "lastPracticeDay": "2026-12-21", "levels": {"ec02": 3}, "memory": {}, "lessonsDone": 4}"#
        let progress = try JSONDecoder().decode(CourseProgress.self, from: Data(old.utf8))
        XCTAssertEqual(progress.xp, 300)
        XCTAssertEqual(progress.streak, 2)
        XCTAssertEqual(progress.levels, [:])
        XCTAssertEqual(progress.version, CourseProgress.currentVersion)
        let again = try JSONDecoder().decode(CourseProgress.self, from: JSONEncoder().encode(progress))
        XCTAssertEqual(again, progress)
    }
}
