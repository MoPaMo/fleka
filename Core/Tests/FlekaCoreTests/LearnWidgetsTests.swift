import Foundation
import XCTest
@testable import FlekaCore

final class LearnWidgetsTests: XCTestCase {
    private let day1 = Date(timeIntervalSince1970: 1_798_000_000)
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Zagreb")!
        return calendar
    }

    private func makeChapter() throws -> Chapter {
        let json = #"""
        {"id": "ec01", "number": 1, "title": "One", "unit": 1,
         "grammarPoints": [{"id": "ec01.a", "title": "A"}, {"id": "ec01.b", "title": "B"}],
         "sentences": [{"id": "ec01.s1", "hr": "Pas je velik.", "en": "The dog is big."},
                       {"id": "ec01.s2", "hr": "Ana vidi psa.", "en": "Ana sees the dog."}],
         "exercises": [
           {"id": "ec01.s1.pick", "kind": "pickForm", "points": ["ec01.a"], "sentence": "ec01.s1", "prompt": "Pas je ___.",
            "en": "The dog is big.", "options": ["velik", "velika"], "answer": "velik"},
           {"id": "ec01.s2.chip", "kind": "chips", "points": ["ec01.b"], "sentence": "ec01.s2", "prompt": "Ana vidi ps___.",
            "en": "Ana sees the dog.", "options": ["a", "u"], "answer": "a"}],
         "words": [{"form": "pas", "lemma": "pas", "en": "dog", "g": "m"}, {"form": "psa", "lemma": "pas", "en": "dog", "g": "m"},
                   {"form": "velik", "lemma": "velik", "en": "big"}, {"form": "ana", "lemma": "Ana", "en": "a name"},
                   {"form": "vidi", "lemma": "vidjeti", "en": "to see", "show": "vidjeti (vidi)"}]}
        """#
        return try JSONDecoder().decode(Chapter.self, from: Data(json.utf8))
    }

    private func build(_ progress: CourseProgress) throws -> WidgetDeck {
        let chapter = try makeChapter()
        return WidgetDeck(progress, chapters: [chapter], vocabulary: Vocabulary(chapters: [chapter]), now: day1, calendar: calendar)
    }

    func testDeckHoldsOnlyWhatYouHaveCovered() throws {
        var progress = CourseProgress()
        progress.introducedPoints = ["ec01.a"]
        progress.seenSentences = ["ec01.s1"]
        progress.seenWords = ["pas", "velik", "Ana"]
        let deck = try build(progress)
        XCTAssertEqual(deck.quizzes.map(\.id), ["ec01.s1.pick"])
        XCTAssertEqual(deck.words.map(\.word), ["pas", "velik"], "no names, nothing unmet")
        XCTAssertEqual(deck.words.first?.gender, "masculine")
        XCTAssertEqual(deck.words.first?.example, "Pas je velik.")
    }

    func testFinishedChaptersCountInFull() throws {
        var progress = CourseProgress()
        progress.markDone(before: 2, in: [try makeChapter()], now: day1, calendar: calendar)
        let deck = try build(progress)
        XCTAssertEqual(deck.quizzes.count, 2)
        let ending = deck.quizzes.first { $0.id == "ec01.s2.chip" }
        XCTAssertEqual(ending?.label("u"), "-u")
        XCTAssertEqual(ending?.solved, "Ana vidi psa.")
        XCTAssertTrue(deck.words.contains { $0.word == "vidjeti (vidi)" })
    }

    func testMissedQuestionsComeFirst() throws {
        var progress = CourseProgress()
        progress.markDone(before: 2, in: [try makeChapter()], now: day1, calendar: calendar)
        progress.mistakes = ["ec01.s2.chip": day1]
        XCTAssertEqual(try build(progress).quizzes.first?.id, "ec01.s2.chip")
    }

    func testWordOfTheDayStaysPut() {
        let deck = WidgetDeck(words: ["pas", "sok", "noć", "krv"].map { WidgetDeck.Vocab(word: $0, meaning: $0) })
        let today = deck.word(on: "2026-12-23")
        XCTAssertEqual(today, deck.word(on: "2026-12-23"))
        var more = deck
        more.words.append(WidgetDeck.Vocab(word: "more", meaning: "sea"))
        // A new word either takes today's place or leaves it be.
        XCTAssertTrue([today?.word, "more"].contains(more.word(on: "2026-12-23")?.word))
        XCTAssertGreaterThan(Set((10...29).compactMap { deck.word(on: "2027-01-\($0)")?.word }).count, 1)
        XCTAssertNil(WidgetDeck().word(on: "2026-12-23"))
    }

    func testQuizGoesRoundOneTapAtATime() {
        let quizzes = ["q1", "q2"].map {
            WidgetDeck.Quiz(id: $0, prompt: "___", meaning: "", options: ["a", "b"], answer: "a")
        }
        let deck = WidgetDeck(quizzes: quizzes)
        var state = QuizState()
        XCTAssertEqual(state.show(deck, day: "2026-12-23")?.id, "q1")
        state.answer("b", to: "q1", in: deck)
        state.answer("a", to: "q1", in: deck)
        XCTAssertEqual(state.picked, "b", "only the first tap counts")
        XCTAssertEqual(state.right, 0)
        XCTAssertEqual(state.show(deck, day: "2026-12-23")?.id, "q1", "it stays until you move on")
        state.next()
        XCTAssertEqual(state.show(deck, day: "2026-12-23")?.id, "q2")
        state.answer("a", to: "q2", in: deck)
        XCTAssertEqual(state.right, 1)
        state.next()
        XCTAssertEqual(state.show(deck, day: "2026-12-23")?.id, "q1", "all done, so round again")
        XCTAssertNil(state.picked)
        _ = state.show(deck, day: "2026-12-24")
        XCTAssertEqual(state.right, 0)
    }
}
