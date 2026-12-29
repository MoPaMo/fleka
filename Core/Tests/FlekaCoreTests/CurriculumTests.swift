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
                // The phrase step can be left out, so no later lesson leans on its words.
                if case .phrases = step { continue }
                learner.words.formUnion(items.flatMap { vocabulary.lemmas(of: $0) })
                learner.sentences.formUnion(items.compactMap(\.sentence))
                if case let .story(story) = step { learner.words.formUnion(story.lines.flatMap { vocabulary.lemmas(in: $0.hr, senses: $0.senses) }) }
            }
        }
        return lessons
    }

    func testLessonsBringFewNewWordsAndNoneToWrite() {
        for seed in [1, 2, 3, 4, 5] as [UInt64] {
            for lesson in Self.walk(seed: seed) {
                if lesson.step.isOptional { continue }
                var known = lesson.learner.words
                var new: [String] = []
                for item in lesson.items {
                    let unknown = Self.vocabulary.lemmas(of: item).filter { !known.contains($0) }
                    if item.needsEveryWord {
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
                case .review: limit = 0
                default: limit = LessonPlanner.maxNewWords
                }
                XCTAssertLessThanOrEqual(new.count, limit, "\(lesson.label): \(new)")
            }
        }
    }

    func testMeaningsAreForNewWords() {
        var guesses = 0, turned = 0, lessons = 0
        for seed in [1, 2, 3] as [UInt64] {
            for lesson in Self.walk(seed: seed) where !lesson.step.isOptional {
                lessons += 1
                var known = lesson.learner.words
                for item in lesson.items {
                    let unknown = Self.vocabulary.lemmas(of: item).filter { !known.contains($0) }
                    known.formUnion(unknown)
                    if item.type == .meaning && unknown.isEmpty { guesses += 1 }
                    guard item.type == .pickSentence else { continue }
                    turned += 1
                    XCTAssertTrue(Self.vocabulary.canPick(item.sentence, known: known), "\(lesson.label) \(item.id): a wrong sentence has a word nobody has met")
                }
            }
        }
        // Without close Croatian sentences, or when a word in them is new, it stays the way it was.
        XCTAssertGreaterThan(turned, 5 * guesses, "\(turned) to pick, \(guesses) to guess")
        XCTAssertGreaterThan(2 * turned, lessons, "\(turned) in \(lessons) lessons")
    }

    func testALessonEndsOnSentencesYouHaveNotSeen() {
        var lessons = 0, ended = 0, older = 0, repeatable = 0
        for seed in [1, 2, 3] as [UInt64] {
            for lesson in Self.walk(seed: seed) {
                guard case let .learn(point) = lesson.step else { continue }
                // The last two before the one said aloud.
                let written = lesson.items.prefix { $0.stage < 3 }
                let end = written.indices.suffix(2)
                let new = end.filter { index in
                    !written[..<index].contains { $0.sentence == written[index].sentence }
                }
                lessons += 1
                if new.count == 2 { ended += 1 }
                guard lesson.chapter.number > 3 else { continue }
                repeatable += 1
                if end.contains(where: { !(written[$0].points ?? []).contains(point.id) }) { older += 1 }
            }
        }
        XCTAssertGreaterThan(Double(ended) / Double(lessons), 0.9, "\(ended) of \(lessons) end on two new sentences")
        XCTAssertGreaterThan(Double(older) / Double(repeatable), 0.9, "\(older) of \(repeatable) bring back an older rule")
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
                // Sentences kept for practice turn up only at the end, as ones you haven't seen.
                XCTAssertFalse(lesson.items.dropLast(3).contains { $0.extra == true && $0.points?.first == point.id }, "\(lesson.label): extra sentence")
            }
        }
    }

    func testTypingListeningAndSpeakingHaveTheirPlace() {
        var learned = 0, typed = 0, rounds = 0, said = 0, ended = 0
        for lesson in Self.walk(seed: 4) {
            let kinds = Set(lesson.items.compactMap(\.type))
            XCTAssertLessThanOrEqual(lesson.items.count, 16, "\(lesson.label) is too long")
            switch lesson.step {
            case let .learn(point):
                learned += 1
                if kinds.contains(.fill) { typed += 1 }
                XCTAssertFalse(lesson.items.contains { $0.type == .heard && ($0.points ?? []).contains(point.id) }, "\(lesson.label): see it first")
                // One sentence said aloud, at the very end: you've just built or written it.
                let aloud = lesson.items.indices.filter { lesson.items[$0].stage == 3 }
                XCTAssertLessThanOrEqual(aloud.count, 1, lesson.label)
                if let last = aloud.first {
                    ended += 1
                    XCTAssertEqual(last, lesson.items.count - 1, "\(lesson.label): speaking comes last")
                    XCTAssertTrue(lesson.items[..<last].contains { $0.sentence == lesson.items[last].sentence }, "\(lesson.label): not met before")
                    XCTAssertNotEqual(lesson.items[last - 1].sentence, lesson.items[last].sentence, "\(lesson.label): just answered")
                }
            case .practice(1):
                XCTAssertTrue(kinds.isDisjoint(with: [.speak, .say]), "\(lesson.label): speaking comes in the second round")
                // After the lessons, picking the right one of three would be a step back.
                XCTAssertGreaterThanOrEqual(lesson.items.filter { $0.bucket >= 2 }.count, 6, "\(lesson.label): too little to build or write")
                XCTAssertTrue(Set(lesson.chapter.grammarPoints.map(\.id)).isSubset(of: lesson.items.flatMap { $0.points ?? [] }), "\(lesson.label): a rule is missing")
            case .practice:
                XCTAssertTrue(kinds.contains(.speak), lesson.label)
                // Reading aloud comes before saying it unaided. EC 1 is all single words.
                if let aloud = lesson.items.lastIndex(where: { $0.type == .speak }), let first = lesson.items.firstIndex(where: { $0.type == .say }) {
                    XCTAssertLessThan(aloud, first, lesson.label)
                }
                rounds += 1
                if kinds.contains(.say) { said += 1 }
            case .review:
                XCTAssertTrue(kinds.contains(.say), lesson.label)
                XCTAssertTrue(kinds.isDisjoint(with: [.speak, .heard]), "\(lesson.label): too easy")
            case .phrases, .story, .yourTurn: break
            }
        }
        XCTAssertGreaterThan(Double(ended) / Double(learned), 0.95, "nearly every rule ends with a sentence said aloud")
        XCTAssertGreaterThan(Double(typed) / Double(learned), 0.75, "most rules have a gap to type")
        XCTAssertGreaterThanOrEqual(said, rounds - 1, "every chapter but EC 1")
    }

    func testLessonsGetHarder() {
        var bites = 0, turned = 0, learned = 0, tested = 0
        for seed in [1, 4, 8] as [UInt64] {
            for lesson in Self.walk(seed: seed) where !lesson.step.isOptional {
                // Help on screen, then whole sentences, then speaking, and never back.
                XCTAssertEqual(lesson.items.map(\.phase), lesson.items.map(\.phase).sorted(), lesson.label)
                guard case let .learn(point) = lesson.step else { continue }
                learned += 1
                if lesson.items.filter({ $0.phase == 1 }).count >= 3 { tested += 1 }
                let own = lesson.items.filter { $0.points?.first == point.id && $0.phase == 0 }
                for bite in 1...point.bites {
                    let ranks = own.filter { $0.part == bite }.map(\.rank)
                    bites += 1
                    if ranks != ranks.sorted() { turned += 1 }
                }
            }
        }
        // Keeping a sentence away from itself may swap two neighbours.
        XCTAssertLessThan(Double(turned) / Double(bites), 0.05, "after a card, it starts easy and gets harder")
        XCTAssertGreaterThan(Double(tested) / Double(learned), 0.95, "the end of a lesson tests it with whole sentences")
    }

    func testAMistakeBringsAnotherItemLikeIt() {
        var asked = 0, found = 0, sameKind = 0
        for lesson in Self.walk(seed: 9) where !lesson.step.isOptional && lesson.chapter.number % 3 == 0 {
            let pool = Self.chapters.filter { $0.number <= lesson.chapter.number }.flatMap(\.exercises)
            let learning: GrammarPoint?
            if case let .learn(point) = lesson.step { learning = point } else { learning = nil }
            var words = lesson.learner.words, bite = 0
            for (index, item) in lesson.items.enumerated() {
                words.formUnion(Self.vocabulary.lemmas(of: item))
                if item.points?.first == learning?.id { bite = max(bite, item.part) }
                guard item.stage < 3, item.type != .match, item.type != .picture else { continue }
                asked += 1
                var generator = SeededGenerator(seed: UInt64(index))
                let missed = Attempt(exercise: item, right: false, findings: [Finding(key: "point:" + (item.points?.first ?? ""), cause: .form)])
                let similar = Comeback.item(like: missed, in: pool, queue: lesson.items, index: index, learning: learning?.id,
                                            vocabulary: Self.vocabulary, using: &generator) { other in
                    (other.points ?? []).allSatisfy { lesson.learner.points.contains($0) || ($0 == learning?.id && other.part <= bite) }
                        && Self.vocabulary.lemmas(of: other).allSatisfy(words.contains)
                }
                if let similar {
                    found += 1
                    if similar.type == item.type { sameKind += 1 }
                    XCTAssertEqual(similar.points?.first, item.points?.first, "\(lesson.label) \(item.id): the same rule")
                    XCTAssertEqual(similar.bucket, item.bucket, "\(lesson.label) \(item.id): just as hard")
                    XCTAssertNotEqual(similar.sentence, item.sentence, "\(lesson.label) \(item.id): another sentence")
                    XCTAssertFalse(lesson.items.contains { $0.id == similar.id }, "\(lesson.label) \(item.id): not one the lesson has anyway")
                }
                let queue = Comeback.requeue(lesson.items, missedAt: index, similar: similar)
                XCTAssertEqual(queue.count, lesson.items.count + (similar == nil ? 1 : 2))
                if let similar { XCTAssertEqual(queue[index + 1].id, similar.id) }
                let again = queue.lastIndex { $0.id == item.id } ?? 0
                let next = index + (similar == nil ? 1 : 2)
                // Two others in between, or one if you're about to say the sentence.
                if lesson.items.count > index + 2, !lesson.items[(index + 1)...].contains(where: { $0.sentence == item.sentence }) {
                    XCTAssertGreaterThanOrEqual(again, next + 2, "\(lesson.label) \(item.id): too soon")
                }
                XCTAssertNotEqual(again, index + 1, "\(lesson.label) \(item.id): the answer is still on your mind")
                if again < queue.count - 1, again > next + 2 {
                    XCTAssertGreaterThan(queue[again + 1].phase, item.phase, "\(lesson.label) \(item.id): at the end of its part")
                }
            }
        }
        XCTAssertGreaterThan(Double(found) / Double(asked), 0.9, "\(found) of \(asked)")
        XCTAssertGreaterThan(Double(sameKind) / Double(found), 0.8, "\(sameKind) of \(found)")
    }

    func testOlderRulesComeBack() {
        let lessons = Self.walk(seed: 7)
        for lesson in lessons where lesson.chapter.number >= 3 {
            if lesson.step.isOptional { continue }
            let older = lesson.items.filter { ($0.points ?? []).allSatisfy { !$0.hasPrefix(lesson.chapter.id + ".") } && $0.type != .match }
            XCTAssertGreaterThanOrEqual(older.count, 1, "\(lesson.label): nothing from earlier chapters")
        }
    }

    func testReviewsRepeatTheFourChaptersBefore() throws {
        var reviewed: [Int: Int] = [:]
        for lesson in Self.walk(seed: 3) {
            guard case let .review(range) = lesson.step else { continue }
            XCTAssertEqual(range.upperBound, lesson.chapter.number - 1)
            XCTAssertEqual(lesson.items.count, LessonPlanner.lookBackLength, lesson.label)
            XCTAssertTrue(lesson.items.allSatisfy { $0.bucket > 0 }, "\(lesson.label): recognising a meaning is too easy here")
            let chapters = lesson.items.compactMap { $0.points?.first?.prefix(4) }.compactMap { Int($0.dropFirst(2)) }
            XCTAssertEqual(Set(chapters), Set(range), "\(lesson.label): every chapter comes up")
            XCTAssertGreaterThanOrEqual(Set(lesson.items.compactMap { $0.points?.first }).count, 12, "\(lesson.label): too few rules")
            for number in range { reviewed[number, default: 0] += 1 }
        }
        XCTAssertEqual(reviewed[8], 2, "each chapter is repeated twice")
        XCTAssertEqual(LessonPlanner.reviewRange(in: try XCTUnwrap(Self.chapters.first { $0.number == 9 })), 5...8)
        XCTAssertNil(LessonPlanner.reviewRange(in: try XCTUnwrap(Self.chapters.first { $0.number == 10 })))
    }

    func testReviewsTakeTheShakiestRulesFirst() throws {
        let ec13 = try XCTUnwrap(Self.chapters.first { $0.number == 13 })
        let earlier = Self.chapters.filter { $0.number < 13 }
        let points = earlier.filter { $0.number >= 9 }.flatMap(\.grammarPoints).map(\.id)
        let shaky = Set(["ec09.at", "ec10.before", "ec11.fleeting", "ec11.how", "ec12.name"])
        XCTAssertTrue(shaky.isSubset(of: points))
        let learner = Learner(words: Set(earlier.flatMap { $0.words ?? [] }.map(\.lemma)), points: Set(earlier.flatMap(\.grammarPoints).map(\.id)),
                              strength: Dictionary(uniqueKeysWithValues: points.map { ($0, shaky.contains($0) ? 0.2 : 0.95) }))
        let step = LessonPlanner.reviewPosition(in: ec13)
        for seed in 1...6 as ClosedRange<UInt64> {
            let lesson = LessonPlanner.lesson(chapter: ec13, step: step, seed: seed, learner: learner, earlier: earlier, vocabulary: Self.vocabulary)
            XCTAssertTrue(shaky.isSubset(of: lesson.compactMap { $0.points?.first }), "seed \(seed)")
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

    func testSentencesGrow() {
        // From EC 10 on, both practice rounds have two sentences with more to them: with ali, ili or jer, or six words long.
        for seed in [2, 6] as [UInt64] {
            for lesson in Self.walk(seed: seed) where lesson.chapter.number >= 10 {
                guard case .practice = lesson.step else { continue }
                let own = lesson.items.filter { $0.points?.first?.hasPrefix(lesson.chapter.id + ".") ?? false }
                XCTAssertGreaterThanOrEqual(own.filter { LessonPlanner.isLong($0, Self.vocabulary) }.count, 2, lesson.label)
            }
        }
    }

    func testStoriesUseTheCoursesWords() {
        var known: Set<String> = []
        for chapter in Self.chapters {
            known.formUnion(chapter.sentences.flatMap { Self.vocabulary.lemmas(in: $0.hr, senses: $0.senses) })
            guard let story = chapter.story else {
                XCTAssertEqual(chapter.number, 1, "\(chapter.id) has no story")
                continue
            }
            XCTAssertGreaterThanOrEqual(story.lines.count, 5, "\(chapter.id): a short story, but not that short")
            XCTAssertGreaterThanOrEqual(story.questions, 2, "\(chapter.id): ask something")
            XCTAssertEqual(Set(story.lines.map(\.id)).count, story.lines.count)
            for line in story.lines {
                if let who = line.who { XCTAssertNotNil(Cast(who: who), "\(line.id): who is \(who)?") }
                if let ask = line.ask { XCTAssertTrue(ask.options.contains(ask.answer), line.id) }
            }
            let new = Set(story.lines.flatMap { Self.vocabulary.lemmas(in: $0.hr, senses: $0.senses) }).subtracting(known)
            XCTAssertLessThanOrEqual(new.count, 2, "\(chapter.id): the story needs words nobody has taught: \(new)")
            known.formUnion(new)
        }
    }

    func testJumpingAheadStillGivesALesson() {
        // Someone who starts at a later chapter knows none of its words.
        for chapter in Self.chapters.dropFirst(4) {
            for (index, step) in LessonPlanner.steps(for: chapter).enumerated() {
                switch step {
                case .learn, .practice: break
                default: continue
                }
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
        XCTAssertEqual(progress.version, CourseProgress.currentVersion)
        XCTAssertEqual(progress.xp, 300)
        XCTAssertTrue(progress.isPractised(Self.chapters[0]))
        XCTAssertEqual(progress.level("ec02"), LessonPlanner.steps(for: Self.chapters[1]).count - 2, "only the story and your turn are left")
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
        XCTAssertEqual(progress.level("ec13"), ec13.grammarPoints.count + 2, "one practice round was done, and the new review counts as done")
    }

    func testChaptersJumpedOverCountAsKnown() throws {
        // Jumped straight to EC 10 in an early build, with a peek at EC 14.
        var progress = try saved(["ec01": 1, "ec10": 5, "ec14": 1])
        let now = Date()
        for id in ["ec01.cc", "ec10.fem", "ec10.neut", "ec10.masc", "ec10.i-nouns", "ec10.before", "ec14.fem-u"] {
            progress.memory[id] = MemoryState(stability: 2, difficulty: 5, lastReview: now, due: now, reps: 1, lapses: 0)
        }
        progress.upgrade(for: Self.chapters)
        XCTAssertTrue(Self.chapters.filter { $0.number < 10 }.allSatisfy(progress.isDone))
        XCTAssertEqual(progress.level("ec11"), 0, "a peek ahead doesn't skip anything")
        let next = try XCTUnwrap(progress.next(in: Self.chapters))
        XCTAssertEqual(next.chapter.id, "ec10")
        XCTAssertEqual(next.step, 5)
    }

    func testFinishedChaptersStayFinishedWithTheNewReview() throws {
        // Saved by 0.1.34, before reviews were on the path.
        let ec11 = try XCTUnwrap(Self.chapters.first { $0.number == 11 }), ec13 = try XCTUnwrap(Self.chapters.first { $0.number == 13 })
        var progress = CourseProgress()
        progress.version = 3
        progress.levels = ["ec11": ec11.grammarPoints.count + 3, "ec13": 2]
        progress.upgrade(for: Self.chapters)
        XCTAssertEqual(progress.level("ec11"), LessonPlanner.steps(for: ec11).count - 1, "all but your turn")
        XCTAssertEqual(progress.level("ec13"), 2, "the review is still ahead")
        XCTAssertEqual(LessonPlanner.steps(for: ec13)[LessonPlanner.reviewPosition(in: ec13)], .review(9...12))
    }

    func testTheStoryIsNextOnceItsChapterIsPractised() {
        var progress = CourseProgress()
        progress.levels = ["ec01": 6, "ec02": LessonPlanner.steps(for: Self.chapters[1]).count - 2]
        XCTAssertEqual(progress.next(in: Self.chapters)?.chapter.id, "ec02")
        XCTAssertTrue(progress.isUnlocked(Self.chapters[2], in: Self.chapters))
        progress.levels["ec03"] = 1
        XCTAssertEqual(progress.next(in: Self.chapters)?.chapter.id, "ec03", "a skipped story doesn't hold you up")
    }
}
