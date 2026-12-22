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
        XCTAssertTrue(learner.isUnlocked(chapters[1], in: chapters))
        XCTAssertFalse(learner.isDone(chapters[0]), "practice rounds still open")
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

    func testMonthlyChallengeAndBadge() {
        var progress = CourseProgress()
        progress.dailyGoal = 10
        for n in 0..<10 { progress.finish(LessonSummary(xp: 20), now: day(n), calendar: calendar) }
        let challenge = progress.monthlyChallenge(now: day(9), calendar: calendar)
        XCTAssertEqual(challenge.target, 150)
        XCTAssertGreaterThan(challenge.progress, 0)
        progress.days = [:]
        for n in 0..<8 { progress.finish(LessonSummary(xp: 20), now: day1.addingTimeInterval(3600 * Double(n)), calendar: calendar) }
        XCTAssertNotNil(progress.claimMonthlyBadge(now: day1, calendar: calendar))
        XCTAssertNil(progress.claimMonthlyBadge(now: day1, calendar: calendar), "one badge a month")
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
        XCTAssertEqual(Journey.route(chapters: [1, 2, 3, 4, 5, 6, 7, 8, 9]), "Zagreb → Rijeka")
        XCTAssertEqual(Journey.route(chapters: [12, 10, 14]), "Opatija → Motovun")
        XCTAssertEqual(Journey.route(chapters: [3]), "Varaždin")
        XCTAssertEqual(Journey.stop(chapter: 99).town, "Stop 99")
    }
}
