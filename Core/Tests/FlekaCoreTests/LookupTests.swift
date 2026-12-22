import Foundation
import XCTest
@testable import FlekaCore

/// Tapping words: what a tap shows on either side, and what becomes of the words you looked up.
final class LookupTests: XCTestCase {
    private static let chapters = (try? ContentTests.loadChapters()) ?? []
    private static let vocabulary = Vocabulary(chapters: chapters)
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func day(_ n: Int) -> Date { start.addingTimeInterval(Double(n) * 86_400) }

    /// A lesson in which these words were tapped, and this exercise answered right.
    private func summary(tapped: [String] = [], right exercise: Exercise? = nil) -> LessonSummary {
        var summary = LessonSummary(xp: 10)
        for lemma in tapped { summary.lookups[lemma] = "ec03.s2" }
        if let exercise {
            let analyzer = ErrorAnalyzer(chapters: Self.chapters)
            summary.attempts = [Attempt(exercise: exercise, right: true, tested: analyzer.tested(exercise))]
        }
        return summary
    }

    func testEveryCroatianWordStandsBehindAnEnglishOne() {
        var missing: [String] = []
        for sentence in Self.chapters.flatMap(\.sentences) {
            let behind = Self.vocabulary.lookup(english: sentence)
            XCTAssertEqual(behind.count, sentence.en.split(separator: " ").count, sentence.id)
            XCTAssertEqual(sentence.taps?.split(separator: "|", omittingEmptySubsequences: false).count, behind.count, sentence.id)
            let reached = Set(behind.flatMap { $0 }.map(\.lemma))
            missing += Self.vocabulary.lemmas(in: sentence.hr, senses: sentence.senses)
                .filter { !reached.contains($0) && !Self.silent.contains($0) }.map { "\(sentence.id) \($0)" }
        }
        // trideset i pet = thirty-five: no English word for the i.
        XCTAssertLessThan(missing.count, Self.chapters.flatMap(\.sentences).count / 100, "\(missing)")
    }

    /// Words English often does without: the helper of the past (Ana worked), od in apple juice.
    private static let silent: Set<String> = ["past³", "notpast³", "od", "biti", "se", "li"]

    func testAWordCanHaveASecondMeaning() throws {
        func meanings(_ hr: String) throws -> [String] {
            let sentence = try XCTUnwrap(Self.chapters.flatMap(\.sentences).first { $0.hr == hr }, hr)
            let tokens = Normalizer.displayTokens(hr)
            return Self.vocabulary.lookup(tokens, senses: sentence.senses).map { $0?.en ?? "" }
        }
        XCTAssertEqual(try meanings("Ana mi piše.")[1], "to me")
        XCTAssertEqual(try meanings("Ana je spavala.")[1], "part of the past")
        XCTAssertTrue(try meanings("Ana je bila u Splitu.")[2].hasPrefix("was"))
        XCTAssertEqual(try meanings("Ana i Ivan se vole.")[3], "each other")
        XCTAssertNotEqual(try meanings("Hladno je.")[1], "part of the past")
        let mine = try XCTUnwrap(Self.vocabulary.entry("mi²"))
        XCTAssertEqual(mine.name, "mi")
        XCTAssertEqual(mine.entry, "mi")
    }

    func testAnEnglishWordShowsTheDictionaryForm() throws {
        func behind(_ en: String) throws -> [[String]] {
            let sentence = try XCTUnwrap(Self.chapters.flatMap(\.sentences).first { $0.en == en }, en)
            return Self.vocabulary.lookup(english: sentence).map { $0.map(\.lemma) }
        }
        XCTAssertEqual(try behind("I'm cooking soup."), [[], ["kuhati"], ["juha"]])
        XCTAssertEqual(try behind("I'm shaving."), [[], ["brijati", "se"]])
        XCTAssertEqual(try behind("Ana is washing herself."), [[], [], ["prati"], ["se"]])
    }

    func testAWordIsWeakOnceYouNeedItOnASecondDay() throws {
        var progress = CourseProgress()
        progress.finish(summary(tapped: ["juha", "biti"]), now: day(0))
        progress.finish(summary(tapped: ["juha"]), now: day(0).addingTimeInterval(600))
        XCTAssertEqual(progress.lookups["juha"]?.days.count, 1, "the same day counts once")
        XCTAssertNil(progress.lookups["biti"], "little words aren't vocabulary")
        XCTAssertEqual(progress.lookups["juha"]?.isWeak, false)

        progress.finish(summary(tapped: ["juha", "kava"]), now: day(3))
        let list = progress.lookedUpWords(chapters: Self.chapters)
        XCTAssertEqual(list.map(\.id), ["juha", "kava"], "the ones you need most come first")
        XCTAssertEqual(list.map(\.lookup.isWeak), [true, false])
        XCTAssertEqual(CourseProgress.ankiText(Array(list.prefix(1))), "juha\tsoup\tKuham juhu.\tI'm cooking soup.")

        let saved = try JSONDecoder().decode(CourseProgress.self, from: JSONEncoder().encode(progress))
        XCTAssertEqual(saved.lookups, progress.lookups)
    }

    func testKnowingAWordOnTwoDaysClearsIt() throws {
        let soup = try XCTUnwrap(Self.chapters.flatMap(\.exercises).first { $0.sentence == "ec03.s2" && $0.type == .translate })
        var progress = CourseProgress()
        progress.finish(summary(tapped: ["juha"]), now: day(0))
        progress.finish(summary(right: soup), now: day(0).addingTimeInterval(600))
        XCTAssertEqual(progress.lookups["juha"]?.knownDays.count, 0, "right after looking doesn't count")
        progress.finish(summary(right: soup), now: day(1))
        XCTAssertEqual(progress.lookups["juha"]?.knownDays.count, 1)
        progress.finish(summary(tapped: ["juha"], right: soup), now: day(2))
        XCTAssertEqual(progress.lookups["juha"]?.knownDays.count, 0, "looking again starts over")
        progress.finish(summary(right: soup), now: day(3))
        progress.finish(summary(right: soup), now: day(4))
        XCTAssertNil(progress.lookups["juha"])
    }

    func testPractisingWordsUsesEachOfThem() {
        var progress = CourseProgress()
        progress.markDone(before: 12, in: Self.chapters, now: start)
        let words = ["juha", "sastanak", "jezero"]
        for seed in 1...5 as ClosedRange<UInt64> {
            let lesson = LessonPlanner.words(words, chapters: Self.chapters, progress: progress, vocabulary: Self.vocabulary, seed: seed)
            XCTAssertGreaterThanOrEqual(lesson.count, 6)
            XCTAssertLessThanOrEqual(lesson.count, LessonPlanner.practiceLength)
            for word in words {
                XCTAssertGreaterThanOrEqual(lesson.filter { Self.vocabulary.lemmas(of: $0).contains(word) }.count, 2, word)
            }
            XCTAssertTrue(lesson.contains { $0.stage >= 2 }, "something to write")
        }
    }
}
