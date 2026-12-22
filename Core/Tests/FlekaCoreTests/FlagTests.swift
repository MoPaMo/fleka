import Foundation
import XCTest
@testable import FlekaCore

final class FlagTests: XCTestCase {
    static let chapters = (try? ContentTests.loadChapters()) ?? []

    func flag(_ id: String, _ reason: ItemFlag.Reason, typed: String? = nil) throws -> ItemFlag {
        let chapter = try XCTUnwrap(Self.chapters.first { $0.exercises.contains { $0.id == id } })
        let item = try XCTUnwrap(chapter.exercises.first { $0.id == id })
        return ItemFlag(exercise: item, sentence: chapter.sentence(item.sentence), reason: reason, note: " hm ", typed: typed,
                        date: Date(timeIntervalSince1970: 1_800_000_000), version: "0.1.30")
    }

    func testDoubtfulSentencesLeavePracticeAndRejectedAnswersOnlyTheirItem() throws {
        let chapter = try XCTUnwrap(Self.chapters.first { $0.id == "ec05" })
        let whole = chapter.hiding([try flag("ec05.s22.translate", .croatian)])
        XCTAssertFalse(whole.exercises.contains { $0.sentence == "ec05.s22" })
        XCTAssertNotNil(whole.sentence("ec05.s22"), "teaching cards may still show it")
        let one = chapter.hiding([try flag("ec05.s22.translate", .answer, typed: "Ana gleda magarca.")])
        XCTAssertEqual(one.exercises.count, chapter.exercises.count - 1)
        XCTAssertEqual(chapter.hiding([]), chapter)
    }

    func testFlagsClearOnceTheContentIsFixed() throws {
        XCTAssertFalse(try flag("ec05.s22.translate", .croatian).isFixed(in: Self.chapters))
        XCTAssertFalse(try flag("ec05.s22.translate", .answer, typed: "Ana gleda magarca.").isFixed(in: Self.chapters))
        XCTAssertTrue(try flag("ec07.s26.translate", .answer, typed: "Vraćam se sutra.").isFixed(in: Self.chapters))
        XCTAssertTrue(try flag("ec05.s22.translate", .croatian).isFixed(in: []))
    }

    func testFlaggingDropsTheSavedMistakeAndSurvivesSaving() throws {
        var progress = CourseProgress()
        progress.mistakes = ["ec05.s22.translate": .now, "ec05.s22.pick": .now, "ec05.s2.translate": .now]
        progress.add(flag: try flag("ec05.s22.translate", .croatian))
        XCTAssertEqual(Array(progress.mistakes.keys), ["ec05.s2.translate"])
        let copy = try JSONDecoder().decode(CourseProgress.self, from: JSONEncoder().encode(progress))
        XCTAssertEqual(copy.flags, progress.flags)
        XCTAssertTrue(CourseProgress.report(progress.flags).contains("Ana vidi magarca."))
        progress.removeFlag("ec05.s22.translate")
        XCTAssertTrue(progress.flags.isEmpty)
    }

    func testFlaggingForgetsTheWeakSpotItCaused() throws {
        let analyzer = ErrorAnalyzer(chapters: Self.chapters)
        var progress = CourseProgress()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let items = Self.chapters.first { $0.id == "ec05" }!.exercises.filter {
            $0.type == .translate && analyzer.tested($0).contains("acc-live")
        }
        let wrong = Array(items.prefix(3))
        XCTAssertEqual(Set(wrong.map(\.sentence)).count, 3)
        let attempts = wrong.map { item in
            Attempt(exercise: item, right: false, seconds: 5, hint: false,
                    findings: [Finding(key: "acc-live", cause: .form)])
        }
        progress.bookAttempts(attempts, now: start)
        XCTAssertEqual(progress.weakSpots().count, 1)
        progress.add(flag: try flag(wrong[0].id, .croatian))
        XCTAssertTrue(progress.weakSpots().isEmpty, "two sentences are no pattern")
        XCTAssertEqual(progress.errorLog.count, 2)
    }

    func accepts(_ answer: String, for sentence: String) throws -> Bool {
        let chapter = try XCTUnwrap(Self.chapters.first { $0.sentence(sentence) != nil })
        let item = try XCTUnwrap(chapter.exercises.first { $0.id == sentence + ".translate" })
        return AnswerChecker.check(answer, accepted: item.acceptedAnswers, lexicon: chapter.lexicon).accepted
    }

    func testOtherCorrectAnswersAreAccepted() throws {
        let cases = [("ec10.s7", "Ona je zdrava"), ("ec07.s26", "Vraćam se sutra"), ("ec07.s18", "Moje ime je Goran"),
                     ("ec12.s34", "Hvala lijepa"), ("ec13.s31", "Mi smo umorni"), ("ec09.s37", "Kad Ana odlazi u Split"),
                     ("ec14.s24", "Moje je pivo hladno"), ("ec09.s21", "Brod dolazi u pola četiri"), ("ec08.s30", "Toplo je ovdje"),
                     ("ec12.s36", "Dobrodošli u Hrvatsku"), ("ec05.s25", "Ja ne poznajem Darija"), ("ec04.s6", "Nikada ne pijem kavu")]
        for (sentence, answer) in cases {
            XCTAssertTrue(try accepts(answer, for: sentence), "\(sentence): \(answer)")
        }
        // Still wrong: the little word first, or no agreement.
        for (sentence, answer) in [("ec07.s26", "Se vraćam sutra"), ("ec10.s7", "Ona je zdrav"), ("ec08.s30", "Je toplo ovdje")] {
            XCTAssertFalse(try accepts(answer, for: sentence), "\(sentence): \(answer)")
        }
    }
}
