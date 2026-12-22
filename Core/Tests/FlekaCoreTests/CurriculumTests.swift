import Foundation
import XCTest
@testable import FlekaCore

/// Walks through the whole course the way a learner does and checks what comes when: how many new words a lesson
/// brings, that you never have to write something you haven't met, and that each bite's cards are followed by practice.
final class CurriculumTests: XCTestCase {
    struct Lesson {
        let chapter: Chapter
        let index: Int
        let step: Step
        let items: [Exercise]
        /// What you knew when it began.
        let learner: Learner
        var label: String { "\(chapter.id) step \(index + 1)" }
    }

    private static let chapters = (try? ContentTests.loadChapters()) ?? []
    private static let vocabulary = Vocabulary(chapters: chapters)

    /// Every lesson in order, with what the learner knows by then.
    static func walk(seed: UInt64) -> [Lesson] {
        var learner = Learner()
        var lessons: [Lesson] = []
        for (number, chapter) in chapters.enumerated() {
            for (index, step) in LessonPlanner.steps(for: chapter).enumerated() {
                let items = LessonPlanner.lesson(chapter: chapter, step: index, seed: seed &+ UInt64(number * 100 + index), learner: learner,
                                                 earlier: Array(chapters.prefix(number)), vocabulary: vocabulary)
                lessons.append(Lesson(chapter: chapter, index: index, step: step, items: items, learner: learner))
                if case let .learn(point) = step { learner.points.insert(point.id) }
                learner.words.formUnion(items.flatMap { vocabulary.lemmas(of: $0) })
                learner.sentences.formUnion(items.compactMap(\.sentence))
                if case let .story(story) = step { learner.words.formUnion(story.lines.flatMap { vocabulary.lemmas(in: $0.hr) }) }
            }
        }
        return lessons
    }

    func testLessonsBringFewNewWordsAndNoneToWrite() {
        for seed in [1, 2, 3, 4, 5] as [UInt64] {
            for lesson in Self.walk(seed: seed) {
                if case .story = lesson.step { continue }
                var known = lesson.learner.words
                var new: [String] = []
                for item in lesson.items {
                    let unknown = Self.vocabulary.lemmas(of: item).filter { !known.contains($0) }
                    if item.stage > 1 || item.type == .spot {
                        XCTAssertTrue(unknown.isEmpty, "\(lesson.label): \(item.id) asks for unseen words \(unknown)")
                    }
                    XCTAssertLessThanOrEqual(unknown.count, 3, "\(lesson.label): \(item.id) brings \(unknown) at once")
                    new += unknown
                    known.formUnion(unknown)
                }
                let limit: Int
                switch lesson.step {
                case .practice(1): limit = 4
                case .practice: limit = 0
                default: limit = LessonPlanner.maxNewWords
                }
                XCTAssertLessThanOrEqual(new.count, limit, "\(lesson.label): \(new)")
            }
        }
    }

    func testEveryBiteIsPractisedInOrder() {
        for seed in [1, 2, 3] as [UInt64] {
            for lesson in Self.walk(seed: seed) {
                guard case let .learn(point) = lesson.step else { continue }
                XCTAssertGreaterThanOrEqual(lesson.items.count, 11, "\(lesson.label) is too short")
                let own = lesson.items.filter { $0.points?.first == point.id }
                var last = 0
                for bite in 1...point.bites {
                    XCTAssertGreaterThanOrEqual(own.filter { $0.part == bite }.count, 3, "\(lesson.label): bite \(bite) is hardly practised")
                    if let first = own.firstIndex(where: { $0.part == bite }) {
                        XCTAssertGreaterThanOrEqual(first, last, "\(lesson.label): bite \(bite) comes too early")
                        last = first
                    }
                }
                XCTAssertFalse(lesson.items.contains { $0.extra == true && $0.points?.first == point.id }, "\(lesson.label): extra sentence")
            }
        }
    }

    func testOlderRulesComeBack() {
        let lessons = Self.walk(seed: 7)
        for lesson in lessons where lesson.chapter.number >= 3 {
            if case .story = lesson.step { continue }
            let older = lesson.items.filter { ($0.points ?? []).allSatisfy { !$0.hasPrefix(lesson.chapter.id + ".") } && $0.type != .match }
            XCTAssertGreaterThanOrEqual(older.count, 1, "\(lesson.label): nothing from earlier chapters")
        }
    }

    func testTilesAreFamiliarAndCantBeGuessed() {
        for lesson in Self.walk(seed: 11) {
            var known = lesson.learner.words
            let all = known.union(lesson.items.flatMap { Self.vocabulary.lemmas(of: $0) })
            let phrases = Set(all.filter { $0.contains(" ") }.flatMap { $0.lowercased().split(separator: " ").map(String.init) })
            for item in lesson.items {
                known.formUnion(Self.vocabulary.lemmas(of: item))
                guard item.type == .build || item.type == .hear, let tiles = item.tiles, let sentence = lesson.chapter.sentence(item.sentence) else { continue }
                let needed = Normalizer.displayTokens(sentence.hr)
                XCTAssertGreaterThan(tiles.count, needed.count, "\(item.id): no tile too many")
                if needed.count == 2 { XCTAssertGreaterThanOrEqual(tiles.count, 4, "\(item.id): only \(tiles.count) tiles") }
                let strange = tiles.filter { tile in
                    guard !needed.contains(tile), !phrases.contains(tile.lowercased()), let word = Self.vocabulary.entry(tile), !word.isName else { return false }
                    return !known.contains(word.lemma)
                }
                XCTAssertTrue(strange.isEmpty, "\(lesson.label) \(item.id): tiles nobody has met: \(strange)")
            }
        }
    }

    func testStoriesUseTheCoursesWords() {
        var known: Set<String> = []
        for chapter in Self.chapters {
            known.formUnion(chapter.sentences.flatMap { Self.vocabulary.lemmas(in: $0.hr) })
            guard let story = chapter.story else {
                XCTAssertEqual(chapter.number, 1, "\(chapter.id) has no story")
                continue
            }
            XCTAssertGreaterThanOrEqual(story.lines.count, 5, "\(chapter.id): a short story, but not that short")
            XCTAssertGreaterThanOrEqual(story.questions, 2, "\(chapter.id): ask something")
            XCTAssertEqual(Set(story.lines.map(\.id)).count, story.lines.count)
            for line in story.lines {
                if let who = line.who { XCTAssertTrue(["ana", "ivan", "baka", "fleka"].contains(who), "\(line.id): who is \(who)?") }
                if let ask = line.ask { XCTAssertTrue(ask.options.contains(ask.answer), line.id) }
            }
            let new = Set(story.lines.flatMap { Self.vocabulary.lemmas(in: $0.hr) }).subtracting(known)
            XCTAssertLessThanOrEqual(new.count, 2, "\(chapter.id): the story needs words nobody has taught: \(new)")
            known.formUnion(new)
        }
    }

    func testJumpingAheadStillGivesALesson() {
        // Someone who starts at a later chapter knows none of its words.
        for chapter in Self.chapters.dropFirst(4) {
            for index in 0..<(chapter.grammarPoints.count + LessonPlanner.practiceRounds) {
                let lesson = LessonPlanner.lesson(chapter: chapter, step: index, seed: 5, vocabulary: Self.vocabulary)
                XCTAssertGreaterThanOrEqual(lesson.count, 8, "\(chapter.id) step \(index + 1)")
            }
        }
    }

    // MARK: - Saved progress from before the rewrite

    private func saved(_ levels: [String: Int], introduced: Set<String> = []) throws -> CourseProgress {
        let level = levels.map { "\"\($0.key)\": \($0.value)" }.joined(separator: ", ")
        let points = introduced.map { "\"\($0)\"" }.joined(separator: ", ")
        let json = "{\"version\": 2, \"xp\": 300, \"levels\": {\(level)}, \"introducedPoints\": [\(points)]}"
        return try JSONDecoder().decode(CourseProgress.self, from: Data(json.utf8))
    }

    func testOldProgressFitsTheNewSteps() throws {
        // EC 1 and 2 finished, EC 3 learned up to "names" (step 3 of 6), nothing after that.
        var progress = try saved(["ec01": 4, "ec02": 6, "ec03": 3], introduced: ["ec03.a-u", "ec03.no-prep", "ec03.names"])
        progress.upgrade(for: Self.chapters)
        XCTAssertEqual(progress.version, 3)
        XCTAssertEqual(progress.xp, 300)
        XCTAssertTrue(progress.isDone(Self.chapters[0]), "EC 1 has no story, so it stays finished")
        XCTAssertEqual(progress.level("ec02"), LessonPlanner.steps(for: Self.chapters[1]).count - 1, "only the story is left")
        let names = try XCTUnwrap(Self.chapters[2].grammarPoints.firstIndex { $0.id == "ec03.names" })
        XCTAssertEqual(progress.level("ec03"), names + 1)
        XCTAssertTrue(progress.introducedPoints.contains("ec03.have-need"), "split off from a point you knew")
        XCTAssertFalse(progress.introducedPoints.contains("ec03.sto"))
        // The story of EC 2 is open, but the path goes on where you were.
        let next = try XCTUnwrap(progress.next(in: Self.chapters))
        XCTAssertEqual(next.chapter.id, "ec03")
        XCTAssertEqual(next.step, names + 1)

        let once = progress
        progress.upgrade(for: Self.chapters)
        XCTAssertEqual(progress, once, "upgrading twice changes nothing")
    }

    func testNewPointsInFinishedChaptersStillGetTheirCards() throws {
        var progress = try saved(["ec12": 6, "ec13": 5])
        progress.upgrade(for: Self.chapters)
        XCTAssertFalse(progress.introducedPoints.contains("ec12.name"))
        XCTAssertFalse(progress.introducedPoints.contains("ec13.nisam"))
        XCTAssertTrue(progress.introducedPoints.contains("ec12.greet"))
        let ec13 = try XCTUnwrap(Self.chapters.first { $0.id == "ec13" })
        XCTAssertEqual(progress.level("ec13"), ec13.grammarPoints.count + 1, "one practice round was done")
    }

    func testTheStoryIsNextOnceItsChapterIsPractised() {
        var progress = CourseProgress()
        progress.levels = ["ec01": 6, "ec02": LessonPlanner.steps(for: Self.chapters[1]).count - 1]
        XCTAssertEqual(progress.next(in: Self.chapters)?.chapter.id, "ec02")
        progress.levels["ec03"] = 1
        XCTAssertEqual(progress.next(in: Self.chapters)?.chapter.id, "ec03", "a skipped story doesn't hold you up")
    }
}
