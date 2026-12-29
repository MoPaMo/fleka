import Foundation
import XCTest
@testable import FlekaCore

final class ProgressTests: XCTestCase {
    var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()
    let day1 = Date(timeIntervalSince1970: 1_800_000_000)
    func day(_ n: Int) -> Date { day1.addingTimeInterval(86_400 * Double(n)) }

    func testBooksStreakStepsWordsAndMemory() throws {
        var progress = CourseProgress()
        progress.finishLesson(chapterID: "ec02", step: 0, xp: 120, results: ["ec02.pres3": PointResult(correct: 3, total: 3)],
                              seen: ["čitati", "Ana"], introduced: ["ec02.pres3"], now: day1, calendar: calendar)
        XCTAssertEqual(progress.streak, 1)
        XCTAssertEqual(progress.level("ec02"), 1)
        XCTAssertEqual(progress.seenWords, ["čitati", "Ana"])
        XCTAssertEqual(progress.introducedPoints, ["ec02.pres3"])
        XCTAssertGreaterThan(try XCTUnwrap(progress.memory["ec02.pres3"]?.due), day1)

        progress.finishLesson(chapterID: "ec02", step: 0, xp: 50, results: [:], now: day1.addingTimeInterval(3600), calendar: calendar)
        XCTAssertEqual(progress.streak, 1, "same day keeps the streak")
        progress.finishLesson(chapterID: "ec02", step: 1, xp: 50, results: ["ec02.pres3": PointResult(correct: 1, total: 4)],
                              now: day(1), calendar: calendar)
        XCTAssertEqual(progress.streak, 2, "next day extends it")
        XCTAssertEqual(progress.level("ec02"), 2)
        XCTAssertEqual(progress.memory["ec02.pres3"]?.lapses, 1, "a bad review counts as a lapse")
        XCTAssertEqual(progress.xp, 220)
        XCTAssertEqual(progress.currentStreak(now: day(4), calendar: calendar), 0)
    }

    func testStreakFreezesCoverMissedDays() {
        var progress = CourseProgress()
        progress.finish(LessonSummary(xp: 10), now: day1, calendar: calendar)
        progress.streakFreezes = 1
        XCTAssertEqual(progress.currentStreak(now: day(2), calendar: calendar), 1, "one missed day, one freeze")
        progress.finish(LessonSummary(xp: 10), now: day(2), calendar: calendar)
        XCTAssertEqual(progress.streak, 2)
        XCTAssertEqual(progress.streakFreezes, 0, "the freeze was used")
        progress.finish(LessonSummary(xp: 10), now: day(5), calendar: calendar)
        XCTAssertEqual(progress.streak, 1, "two missed days without freezes restart it")
    }

    func testUnlocking() throws {
        let chapters = try ContentTests.loadChapters()
        var learner = CourseProgress()
        XCTAssertTrue(learner.isUnlocked(chapters[0], in: chapters))
        XCTAssertFalse(learner.isUnlocked(chapters[1], in: chapters))
        learner.levels[chapters[0].id] = chapters[0].grammarPoints.count
        XCTAssertFalse(learner.isUnlocked(chapters[1], in: chapters), "practice rounds still open")
        learner.levels[chapters[0].id] = LessonPlanner.steps(for: chapters[0]).count
        XCTAssertTrue(learner.isUnlocked(chapters[1], in: chapters))
        learner.levels[chapters[1].id] = LessonPlanner.steps(for: chapters[1]).count - 2
        XCTAssertTrue(learner.isUnlocked(chapters[2], in: chapters), "the story and your turn can wait")
        XCTAssertFalse(learner.isDone(chapters[1]))
    }

    /// Progress is saved as a number of steps, so the order of a chapter's steps is a promise: a new step goes at the end,
    /// or saved progress has to be moved, as `testPhraseStepsMoveWhatComesAfterThem` checks.
    func testStepsKeepTheirPlaces() throws {
        for chapter in try ContentTests.loadChapters() {
            var expected = chapter.grammarPoints.map(Step.learn)
            if chapter.number >= 5 && chapter.number % 2 == 1 {
                expected.insert(.review((chapter.number - 4)...(chapter.number - 1)), at: (chapter.grammarPoints.count + 1) / 2)
            }
            expected += [.practice(1), .practice(2)]
            if let set = chapter.phrases { expected.append(.phrases(set)) }
            if let story = chapter.story { expected.append(.story(story)) }
            expected.append(.yourTurn(try XCTUnwrap(chapter.writing)))
            XCTAssertEqual(LessonPlanner.steps(for: chapter), expected, chapter.id)
        }
    }

    func testPhraseStepsMoveWhatComesAfterThem() throws {
        let chapters = try ContentTests.loadChapters()
        let with = chapters.filter { $0.phrases != nil }
        XCTAssertEqual(with.map(\.id), ["ec12", "ec13", "ec15"])
        let ec12 = with[0], ec13 = with[1], ec15 = with[2]
        func place(_ chapter: Chapter) throws -> Int {
            try XCTUnwrap(LessonPlanner.steps(for: chapter).firstIndex { if case .phrases = $0 { return true } else { return false } })
        }
        var progress = CourseProgress()
        progress.version = 4
        // As saved before: EC 12 all done, EC 13 practised with the story still open, EC 15 in the middle of its rules.
        progress.levels = [ec12.id: LessonPlanner.steps(for: ec12).count - 1, ec13.id: try place(ec13), ec15.id: 2]
        progress.upgrade(for: chapters)
        XCTAssertEqual(progress.version, CourseProgress.currentVersion)
        XCTAssertTrue(progress.isDone(ec12), "what was finished stays finished")
        XCTAssertEqual(progress.level(ec13.id), try place(ec13), "the phrases come next")
        XCTAssertTrue(progress.isPractised(ec13), "and hold nothing up")
        XCTAssertEqual(progress.level(ec15.id), 2)
    }

    func testPhraseStepsShowEveryPhraseOnACardBeforeAskingForIt() throws {
        let chapters = try ContentTests.loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        for chapter in chapters {
            guard let set = chapter.phrases, let index = LessonPlanner.steps(for: chapter).firstIndex(of: .phrases(set)) else { continue }
            let lesson = LessonPlanner.lesson(chapter: chapter, step: index, seed: 1, vocabulary: vocabulary)
            XCTAssertEqual(lesson, set.exercises, chapter.id)
            XCTAssertEqual(lesson.count, 16, chapter.id)
            let quiet = LessonPlanner.lesson(chapter: chapter, step: index, seed: 1, vocabulary: vocabulary, speaking: false)
            XCTAssertEqual(quiet.count, 14, chapter.id)
            let cards = set.point.cards(after: 0, upTo: set.point.bites)
            for exercise in set.exercises {
                let id = try XCTUnwrap(exercise.sentence, exercise.id)
                XCTAssertTrue(cards.contains { $0.part <= exercise.part && ($0.examples ?? []).contains(id) }, "\(exercise.id): no card")
                XCTAssertNotNil(exercise.type, exercise.id)
                XCTAssertEqual(exercise.points, [set.point.id], exercise.id)
                // Wrong options are phrases of this step and nothing else.
                let own = Set(set.sentences.flatMap { [$0.hr, $0.en] })
                XCTAssertTrue((exercise.options ?? []).allSatisfy(own.contains), exercise.id)
            }
            // None of it is where practice, reviews or games would draw on it.
            XCTAssertFalse(chapter.exercises.contains { $0.points?.contains(set.point.id) == true }, chapter.id)
            XCTAssertFalse(chapter.grammarPoints.contains { $0.id == set.point.id }, chapter.id)
        }
    }

    func testFinishedChaptersStayFinishedWithYourTurn() throws {
        // Saved by 0.1.69: EC 1 to 3 finished with their stories, EC 4 under way.
        let chapters = try ContentTests.loadChapters()
        var progress = CourseProgress()
        for chapter in chapters.prefix(3) { progress.levels[chapter.id] = LessonPlanner.steps(for: chapter).count - 1 }
        progress.levels["ec04"] = 2
        let saved = progress
        progress.upgrade(for: chapters)
        XCTAssertEqual(progress, saved, "nothing to convert")
        XCTAssertTrue(chapters.prefix(3).allSatisfy(progress.isPractised))
        let next = try XCTUnwrap(progress.next(in: chapters))
        XCTAssertEqual(next.chapter.id, "ec04", "your turn in EC 1 to 3 is open, but doesn't call you back")
        XCTAssertEqual(next.step, 2)
        // At the end of the last chapter you've begun, it is the next step.
        progress.levels["ec04"] = LessonPlanner.steps(for: chapters[3]).count - 1
        XCTAssertEqual(progress.next(in: chapters)?.chapter.id, "ec04")
        XCTAssertTrue(progress.skipped(to: chapters[3], step: LessonPlanner.steps(for: chapters[3]).count - 1, in: chapters).isEmpty, "no test for it")
    }

    // MARK: - What stays

    private func attempt(_ id: String, _ points: [String], right: Bool, kind: String = "translate", openedRule: Bool = false) -> Attempt {
        var attempt = Attempt(exercise: Exercise(id: id, kind: kind, points: points), right: right,
                              findings: right ? [] : [Finding(key: SpotKey.point(points[0]).raw, cause: .form)])
        attempt.openedRule = openedRule
        return attempt
    }

    private func lesson(_ attempts: [Attempt]) -> LessonSummary {
        var summary = LessonSummary(xp: 10, results: Blame.results(attempts))
        summary.attempts = attempts
        return summary
    }

    func testRulesYouStillKnowAreCounted() {
        var progress = CourseProgress()
        XCTAssertTrue(progress.finish(lesson([attempt("1", ["a"], right: true), attempt("2", ["b"], right: true)]), now: day1, calendar: calendar).isEmpty)
        XCTAssertTrue(progress.recalls.isEmpty, "learned today")
        // Later the same day says nothing either.
        progress.finish(lesson([attempt("1", ["a"], right: true)]), now: day1.addingTimeInterval(600), calendar: calendar)
        XCTAssertTrue(progress.recalls.isEmpty)

        let before = progress.xp, expected = progress.memory["a"]?.stability
        let kept = progress.finish(lesson([attempt("1", ["a"], right: true), attempt("2", ["b"], right: false), attempt("3", ["b"], right: true)]),
                                   now: day(9), calendar: calendar)
        XCTAssertEqual(kept, [Recall(day: CourseProgress.day(day(9), calendar), point: "a", gap: 9, knew: true, mode: .type, stability: expected)])
        XCTAssertEqual(progress.recalls.map(\.point), ["a", "b"])
        XCTAssertEqual(progress.recalls.map(\.knew), [true, false], "only the first question on a rule shows what you remembered")
        XCTAssertEqual(progress.xp - before, 12, "two more for a rule kept over a week")
        let lasting = progress.lasting(now: day(9), calendar: calendar)
        XCTAssertEqual([lasting.knew, lasting.of], [1, 2])
        XCTAssertEqual(progress.lasting(now: day(90), calendar: calendar).of, 0, "the last two months count")
    }

    func testOpeningTheRuleIsHelp() throws {
        var alone = CourseProgress(), helped = CourseProgress()
        for right in [true] {
            alone.finish(lesson([attempt("1", ["a", "b"], right: right)]), now: day1, calendar: calendar)
            helped.finish(lesson([attempt("1", ["a", "b"], right: right)]), now: day1, calendar: calendar)
        }
        alone.finish(lesson([attempt("1", ["a", "b"], right: true)]), now: day(10), calendar: calendar)
        let kept = helped.finish(lesson([attempt("1", ["a", "b"], right: true, openedRule: true)]), now: day(10), calendar: calendar)
        XCTAssertLessThan(try XCTUnwrap(helped.memory["a"]?.due), try XCTUnwrap(alone.memory["a"]?.due), "it comes back sooner")
        XCTAssertEqual(helped.memory["b"]?.due, alone.memory["b"]?.due, "the card was about the other rule")
        XCTAssertEqual(kept.map(\.point), ["b"])
    }

    func testTheBonusForWhatStayedHasALimit() {
        let kept = (1...9).map { Recall(day: "2026-12-24", point: "p\($0)", gap: 8, knew: true, mode: .choose) }
        XCTAssertEqual(CourseProgress.bonus(for: []), 0)
        XCTAssertEqual(CourseProgress.bonus(for: Array(kept.prefix(3))), 6)
        XCTAssertEqual(CourseProgress.bonus(for: kept), 10)
    }

    func testRecallsSurviveSavingAndOldFilesHaveNone() throws {
        var progress = CourseProgress()
        progress.recalls = [Recall(day: "2026-12-24", point: "ec05.add-a", gap: 12, knew: false, mode: .build)]
        progress.lastReviewDay = "2026-12-24"
        XCTAssertEqual(try JSONDecoder().decode(CourseProgress.self, from: JSONEncoder().encode(progress)), progress)
        let old = try JSONDecoder().decode(CourseProgress.self, from: Data(#"{"version": 4, "xp": 10}"#.utf8))
        XCTAssertEqual(old.recalls, [])
        XCTAssertNil(old.lastReviewDay)
    }

    func testTheReviewComesFirstOnceEnoughIsDue() throws {
        let chapters = try ContentTests.loadChapters()
        let rules = chapters.prefix(4).flatMap(\.grammarPoints).map(\.id)
        func remember(_ count: Int, dueDaysAgo: Double) -> CourseProgress {
            var progress = CourseProgress()
            progress.markDone(before: 5, in: chapters, now: day1, calendar: calendar)
            for id in rules.prefix(count) {
                progress.memory[id] = MemoryState(stability: 5, difficulty: 5, lastReview: day1, due: day(30).addingTimeInterval(-dueDaysAgo * 86_400), reps: 1, lapses: 0)
            }
            return progress
        }
        XCTAssertFalse(remember(7, dueDaysAgo: 1).reviewIsNext(in: chapters, now: day(30), calendar: calendar), "too few to stop for")
        XCTAssertTrue(remember(8, dueDaysAgo: 1).reviewIsNext(in: chapters, now: day(30), calendar: calendar))
        XCTAssertTrue(remember(1, dueDaysAgo: 8).reviewIsNext(in: chapters, now: day(30), calendar: calendar), "this one has waited for a week")
        XCTAssertFalse(remember(8, dueDaysAgo: -1).reviewIsNext(in: chapters, now: day(30), calendar: calendar), "not due yet")

        var progress = remember(12, dueDaysAgo: 1)
        var review = LessonSummary(isReview: true)
        progress.finish(review, now: day(30), calendar: calendar)
        XCTAssertTrue(progress.reviewIsNext(in: chapters, now: day(30), calendar: calendar), "a workout isn't the review")
        review.repeatsDue = true
        progress.finish(review, now: day(30), calendar: calendar)
        XCTAssertFalse(progress.reviewIsNext(in: chapters, now: day(30), calendar: calendar), "one a day")
        XCTAssertTrue(progress.reviewIsNext(in: chapters, now: day(31), calendar: calendar))
        // With every chapter practised, any rule will do.
        var finished = remember(1, dueDaysAgo: 1)
        finished.markDone(before: 99, in: chapters, now: day1, calendar: calendar)
        XCTAssertTrue(finished.reviewIsNext(in: chapters, now: day(30), calendar: calendar))
        // Where the path looks back anyway, there's no second review in front of it.
        let ec11 = try XCTUnwrap(chapters.first { $0.number == 11 })
        let lookBack = try XCTUnwrap(LessonPlanner.steps(for: ec11).firstIndex { if case .review = $0 { return true } else { return false } })
        var midway = remember(12, dueDaysAgo: 1)
        midway.markDone(before: 11, in: chapters, now: day1, calendar: calendar)
        midway.levels["ec11"] = lookBack
        XCTAssertFalse(midway.reviewIsNext(in: chapters, now: day(30), calendar: calendar))
        midway.levels["ec11"] = lookBack + 1
        XCTAssertTrue(midway.reviewIsNext(in: chapters, now: day(30), calendar: calendar))
    }

    func testAnswersOfYourOwnCount() {
        var progress = CourseProgress()
        var summary = LessonSummary(chapterID: "ec03", step: 7, xp: 13, spoken: 2, chapterSteps: 8)
        summary.written = 3
        progress.finish(summary, now: day1, calendar: calendar)
        XCTAssertEqual(progress.counter("written"), 3)
        XCTAssertEqual(progress.counter("spoken"), 2)
        XCTAssertNotNil(progress.stamps["ec03"], "the last step stamps the town")
    }

    func testJumpingTakesATestOnEverythingSkipped() throws {
        let chapters = try ContentTests.loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        let ec10 = try XCTUnwrap(chapters.first { $0.number == 10 }), ec12 = try XCTUnwrap(chapters.first { $0.number == 12 })
        let ec11 = try XCTUnwrap(chapters.first { $0.number == 11 })
        var progress = CourseProgress()
        progress.markDone(before: 10, in: chapters, now: day1, calendar: calendar)
        progress.levels["ec10"] = 2
        // Inside a chapter: only the points in between.
        XCTAssertEqual(progress.skipped(to: ec10, step: 4, in: chapters).map(\.id), ec10.grammarPoints[2..<4].map(\.id))
        // Past practice rounds: the whole chapter, and all of the next one.
        let all = progress.skipped(to: ec12, step: 0, in: chapters).map(\.id)
        XCTAssertEqual(all, (ec10.grammarPoints + ec11.grammarPoints).map(\.id))
        // Only a review in between: what it repeats.
        progress.levels["ec10"] = LessonPlanner.steps(for: ec10).count
        let review = try XCTUnwrap(LessonPlanner.steps(for: ec11).firstIndex { if case .review = $0 { return true } else { return false } })
        progress.levels["ec11"] = review
        XCTAssertEqual(progress.skipped(to: ec11, step: review + 1, in: chapters).map(\.id),
                       chapters.filter { (7...10).contains($0.number) }.flatMap(\.grammarPoints).map(\.id))

        let kinds: Set<ExerciseKind> = [.pickForm, .chips, .spot, .build, .translate]
        for count in [1, 3, 5, 9, 14, 40] {
            let points = Array(chapters.flatMap(\.grammarPoints).dropFirst(8).prefix(count))
            let size = LessonPlanner.testSize(points: count)
            for seed in 1...5 as ClosedRange<UInt64> {
                let test = LessonPlanner.test(points: points, chapters: chapters, seed: seed, learner: Learner(), vocabulary: vocabulary)
                XCTAssertEqual(test.count, size.questions, "\(count) points")
                XCTAssertEqual(Set(test.map(\.id)).count, test.count, "a question twice")
                XCTAssertTrue(test.allSatisfy { $0.type.map(kinds.contains) ?? false }, "no listening or guessing")
                XCTAssertTrue(test.allSatisfy { item in points.contains { $0.id == item.points?.first } })
                XCTAssertGreaterThanOrEqual(Set(test.compactMap { $0.points?.first }).count, min(count, size.questions) - 1, "\(count) points")
            }
            XCTAssertLessThanOrEqual(Double(size.hearts - 1), Double(size.questions) * 0.2, "most of it has to be right")
        }

        // A passed test opens the step; what lies before it counts as known.
        var jumped = CourseProgress()
        jumped.jump(to: ec12, step: 2, in: chapters, now: day1, calendar: calendar)
        XCTAssertTrue(jumped.isDone(ec10))
        XCTAssertEqual(jumped.level("ec12"), 2)
        XCTAssertTrue(jumped.introducedPoints.contains(ec12.grammarPoints[1].id))
        XCTAssertFalse(jumped.introducedPoints.contains(ec12.grammarPoints[2].id))
        let next = try XCTUnwrap(jumped.next(in: chapters))
        XCTAssertEqual(next.chapter.id, "ec12")
        XCTAssertEqual(next.step, 2)
    }

    func testWorkoutsStayWithTheEarsOrTheVoice() throws {
        let chapters = try ContentTests.loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        var progress = CourseProgress()
        for chapter in chapters.prefix(4) {
            progress.levels[chapter.id] = LessonPlanner.steps(for: chapter).count
            progress.introducedPoints.formUnion(chapter.grammarPoints.map(\.id))
        }
        // Half of the words are new to you.
        let lemmas = Set(chapters.prefix(4).flatMap { $0.words ?? [] }.map(\.lemma)).sorted()
        progress.seenWords = Set(lemmas.enumerated().filter { $0.offset % 2 == 0 }.map(\.element))
        var kinds: Set<ExerciseKind> = []
        for seed in 1...20 as ClosedRange<UInt64> {
            let ears = LessonPlanner.practice(.listening, chapters: chapters, progress: progress, vocabulary: vocabulary, seed: seed)
            XCTAssertEqual(ears.count, 12)
            XCTAssertTrue(ears.allSatisfy { $0.mode == .listen }, "nothing to read")
            let voice = LessonPlanner.practice(.speaking, chapters: chapters, progress: progress, vocabulary: vocabulary, seed: seed)
            XCTAssertEqual(voice.count, 12)
            XCTAssertTrue(voice.allSatisfy { $0.mode == .speak })
            for item in voice where item.type == .say {
                XCTAssertTrue(vocabulary.lemmas(of: item).allSatisfy(progress.seenWords.contains), "\(item.id): words you haven't met")
            }
            kinds.formUnion((ears + voice).compactMap(\.type))
        }
        XCTAssertEqual(kinds, [.hear, .heard, .listen, .speak, .say])
    }

    func testQuestsAndChest() {
        var progress = CourseProgress()
        progress.dailyGoal = 20
        let quests = progress.quests(now: day1, calendar: calendar)
        XCTAssertEqual(quests.count, 3)
        XCTAssertEqual(quests[0].id, "goal")
        XCTAssertEqual(Set(quests.map(\.id)).count, 3, "three different quests")
        XCTAssertEqual(quests, progress.quests(now: day1.addingTimeInterval(600), calendar: calendar), "stable within a day")
        XCTAssertFalse(progress.canOpenChest(now: day1, calendar: calendar))

        let summary = LessonSummary(chapterID: "ec03", step: 0, xp: 40, introduced: ["ec03.a-u"], bestCombo: 9,
                                    accuracy: 1, isReview: true, spoken: 3)
        progress.finish(summary, now: day1, calendar: calendar)
        progress.finish(summary, now: day1, calendar: calendar)
        progress.finish(summary, now: day1, calendar: calendar)
        progress.finishActivity(.speed, score: 6, xp: 2, now: day1, calendar: calendar)
        XCTAssertTrue(progress.quests(now: day1, calendar: calendar).allSatisfy(\.done))
        let reward = progress.openChest(now: day1, calendar: calendar)
        XCTAssertNotNil(reward)
        XCTAssertEqual(progress.streakFreezes, 1)
        XCTAssertNil(progress.openChest(now: day1, calendar: calendar), "one chest a day")
    }

    func testMistakesComeAndGo() {
        var progress = CourseProgress()
        progress.finish(LessonSummary(missed: ["a", "b"]), now: day1, calendar: calendar)
        XCTAssertEqual(Set(progress.mistakes.keys), ["a", "b"])
        progress.finish(LessonSummary(correct: ["a"]), now: day(1), calendar: calendar)
        XCTAssertEqual(Set(progress.mistakes.keys), ["b"])
    }

    func testOldProgressFilesKeepXPButResetLevels() throws {
        let old = #"{"xp": 300, "streak": 2, "lastPracticeDay": "2026-12-21", "levels": {"ec02": 3}, "memory": {}, "lessonsDone": 4}"#
        let progress = try JSONDecoder().decode(CourseProgress.self, from: Data(old.utf8))
        XCTAssertEqual(progress.xp, 300)
        XCTAssertEqual(progress.streak, 2)
        XCTAssertEqual(progress.levels, [:])
        XCTAssertEqual(progress.dailyGoal, 20)
        XCTAssertEqual(progress.version, 2, "the steps are fitted once the chapters are loaded")
        let again = try JSONDecoder().decode(CourseProgress.self, from: JSONEncoder().encode(progress))
        XCTAssertEqual(again, progress)
    }

    func testOneUnreadableEntryDoesNotTakeTheRestWithIt() throws {
        let json = #"{"version":4,"xp":120,"streak":9,"memory":{"ec01.hooks":{"stability":3,"difficulty":5,"lastReview":0,"due":100,"reps":2,"lapses":0},"ec01.pairs":{"stability":3}}}"#
        let progress = try JSONDecoder().decode(CourseProgress.self, from: Data(json.utf8))
        XCTAssertEqual(progress.xp, 120)
        XCTAssertEqual(progress.streak, 9)
        XCTAssertEqual(Array(progress.memory.keys), ["ec01.hooks"])
    }

    func testFlyingWestKeepsTheStreak() {
        var zagreb = Calendar(identifier: .gregorian), newYork = zagreb
        zagreb.timeZone = TimeZone(identifier: "Europe/Zagreb")!
        newYork.timeZone = TimeZone(identifier: "America/New_York")!
        let night = zagreb.date(from: DateComponents(year: 2026, month: 12, day: 23, hour: 0, minute: 30))!
        var progress = CourseProgress()
        for back in [3, 2, 1, 0] { progress.bookDay(now: zagreb.date(byAdding: .day, value: -back, to: night)!, calendar: zagreb) }
        XCTAssertEqual(progress.streak, 4)
        progress.bookDay(now: night.addingTimeInterval(5400), calendar: newYork)
        XCTAssertEqual(progress.streak, 4)
        progress.bookDay(now: night.addingTimeInterval(86400 * 1.5), calendar: newYork)
        XCTAssertEqual(progress.streak, 5)
    }

    func testFreeWordOrderIsAcceptedUnlessALittleWordMustStaySecond() {
        let free = AnswerChecker.check("Kavu pije Ivan.", accepted: ["Ivan pije kavu."])
        XCTAssertTrue(free.accepted)
        XCTAssertEqual(free.flags, [.wordOrder(expected: "Ivan pije kavu.")])
        XCTAssertTrue(AnswerChecker.check("Sutra idem na kavu.", accepted: ["Idem sutra na kavu."]).accepted)
        XCTAssertFalse(AnswerChecker.check("Pere se Ana.", accepted: ["Ana se pere."]).accepted, "se must stay second")
        XCTAssertFalse(AnswerChecker.check("Kavu idem na.", accepted: ["Idem na kavu."]).accepted, "na stays before its noun")
        XCTAssertFalse(AnswerChecker.check("Ana gleda ne televiziju.", accepted: ["Ana ne gleda televiziju."]).accepted)
        XCTAssertFalse(AnswerChecker.check("Ana radi što?", accepted: ["Što Ana radi?"]).accepted, "question word first")
    }
    // MARK: - Gamification

    func testLevelsAndTitles() {
        XCTAssertEqual(PlayerLevel.of(xp: 0).number, 1)
        XCTAssertEqual(PlayerLevel.of(xp: 39).number, 1)
        XCTAssertEqual(PlayerLevel.of(xp: 40).number, 2)
        XCTAssertEqual(PlayerLevel.of(xp: 120).number, 3)
        XCTAssertEqual(PlayerLevel.of(xp: 400).title, "Putnik")
        let level = PlayerLevel.of(xp: 150)
        XCTAssertEqual(level.progress, 30)
        XCTAssertEqual(level.span, 120)
        XCTAssertEqual(level.toNext, 90)
    }

    func testFinishingTheLastStepStampsTheTown() {
        var progress = CourseProgress()
        progress.finish(LessonSummary(chapterID: "ec03", step: 0, xp: 10, chapterSteps: 2), now: day1, calendar: calendar)
        XCTAssertNil(progress.stamps["ec03"])
        progress.finish(LessonSummary(chapterID: "ec03", step: 1, xp: 10, perfect: true, chapterSteps: 2), now: day1, calendar: calendar)
        XCTAssertNotNil(progress.stamps["ec03"])
        XCTAssertEqual(progress.counter("perfect"), 1)
    }

    func testAchievementsUnlockOnce() {
        var progress = CourseProgress()
        progress.lessonsDone = 10
        let first = progress.claimAchievements()
        XCTAssertTrue(first.contains { $0.achievementID == "lessons" && $0.tier == 1 })
        XCTAssertTrue(progress.claimAchievements().isEmpty, "nothing new the second time")
        let status = progress.achievementStatuses().first { $0.id == "lessons" }
        XCTAssertEqual(status?.tier, 1)
        XCTAssertEqual(status?.goal, 50)
    }

    func testActivitiesCountForTheStreakAndBests() {
        var progress = CourseProgress()
        progress.finishActivity(.speed, score: 14, xp: 7, now: day1, calendar: calendar)
        progress.finishActivity(.speed, score: 9, xp: 4, now: day1, calendar: calendar)
        progress.finishActivity(.sort, score: 18, xp: 9, now: day(1), calendar: calendar)
        XCTAssertEqual(progress.counter("speedBest"), 14)
        XCTAssertEqual(progress.counter("sorted"), 18)
        XCTAssertEqual(progress.streak, 2)
        XCTAssertEqual(progress.xp, 20)
        XCTAssertEqual(progress.today(now: day1, calendar: calendar).games, 2)
    }

    func testFreezesMarkTheDaysTheyCovered() {
        var progress = CourseProgress()
        progress.finish(LessonSummary(xp: 10), now: day1, calendar: calendar)
        progress.streakFreezes = 1
        progress.finish(LessonSummary(xp: 10), now: day(2), calendar: calendar)
        XCTAssertEqual(progress.frozenDays, [CourseProgress.day(day(1), calendar)])
        XCTAssertEqual(progress.bestStreak, 2)
    }

    func testOnlyGamesCountAsGamesAndOnlyScoredLessonsAsScored() {
        var progress = CourseProgress()
        progress.finishActivity(.reading, score: 10, xp: 3, now: day1, calendar: calendar)
        XCTAssertEqual(progress.today(now: day1, calendar: calendar).games, 0, "Cyrillic is no mini-game")
        XCTAssertEqual(progress.streak, 1)
        var chat = LessonSummary(xp: 9)
        chat.written = 3
        progress.finish(chat, now: day1, calendar: calendar)
        XCTAssertEqual(progress.today(now: day1, calendar: calendar).goodLessons, 0, "a chat has no score")
        XCTAssertEqual(progress.counter("written"), 3)
        progress.finish(LessonSummary(xp: 10), now: day1, calendar: calendar)
        XCTAssertEqual(progress.today(now: day1, calendar: calendar).goodLessons, 1)
    }

    func testBadgesOfTheOldMonthlyChallengeStayOnFile() throws {
        var progress = CourseProgress()
        progress.monthlyBadges = ["2026-12"]
        let copy = try JSONDecoder().decode(CourseProgress.self, from: JSONEncoder().encode(progress))
        XCTAssertEqual(copy.monthlyBadges, ["2026-12"])
    }

    func testOlderDayStatsStillDecode() throws {
        let old = #"{"xp": 30, "lessons": 2, "bestCombo": 5, "goodLessons": 1, "reviews": 0, "newPoints": 1, "spoken": 2}"#
        let stats = try JSONDecoder().decode(DayStats.self, from: Data(old.utf8))
        XCTAssertEqual(stats.xp, 30)
        XCTAssertEqual(stats.games, 0)
    }

    func testMarkingChaptersDoneForPlacement() throws {
        let json = #"{"id": "ec01", "number": 1, "title": "One", "unit": 1, "grammarPoints": [{"id": "ec01.a", "title": "A"}], "sentences": [], "exercises": [], "words": [{"form": "kuća", "lemma": "kuća", "en": "house", "g": "f"}]}"#
        let chapter = try JSONDecoder().decode(Chapter.self, from: Data(json.utf8))
        var progress = CourseProgress()
        progress.markDone(before: 2, in: [chapter], now: day1, calendar: calendar)
        XCTAssertTrue(progress.isDone(chapter))
        XCTAssertEqual(progress.introducedPoints, ["ec01.a"])
        XCTAssertEqual(progress.seenWords, ["kuća"])
        XCTAssertNotNil(progress.stamps["ec01"])
    }

    func testJourneyRouteNamesTheFirstAndLastTown() {
        XCTAssertEqual(Journey.route(chapters: [1, 2, 3, 4, 5, 6, 7, 8, 9]), "Ilok → Krapina")
        XCTAssertEqual(Journey.route(chapters: [12, 10, 14]), "Zagreb → Motovun")
        XCTAssertEqual(Journey.route(chapters: [3]), "Vinkovci")
        XCTAssertEqual(Journey.stop(chapter: 99).town, "Stop 99")
        XCTAssertEqual(Set(Journey.stops.map(\.town)).count, Journey.stops.count, "no town twice")
    }

    /// The backup never overwrites a copy with more in it: that takes the number of lessons in a file.
    func testACopyTellsHowMuchItHolds() throws {
        var progress = CourseProgress()
        progress.finishLesson(chapterID: "ec01", step: 0, xp: 10, results: [:], now: Date(timeIntervalSince1970: 1_800_000_000))
        XCTAssertEqual(CourseProgress.lessons(in: try JSONEncoder().encode(progress)), 1)
        XCTAssertNil(CourseProgress.lessons(in: Data("{}".utf8)))
    }
}
