import Foundation
import XCTest
@testable import FlekaCore

/// "Explain my mistake": what Gemini gets to see of a question, and how its answer is read.
final class ExplainingTests: XCTestCase {
    private static let chapters = (try? ContentTests.loadChapters()) ?? []

    private func mistake(_ id: String, _ answer: String?, notes: [String] = []) throws -> Mistake? {
        let chapter = try XCTUnwrap(Self.chapters.first { $0.exercises.contains { $0.id == id } })
        let item = try XCTUnwrap(chapter.exercises.first { $0.id == id })
        return Mistake(exercise: item, sentence: chapter.sentence(item.sentence), answer: answer,
                       point: chapter.grammarPoints.first { $0.id == item.points?.first }, notes: notes, chapter: chapter.number)
    }

    func testAnAnswerIsAlwaysAWholeSentence() throws {
        let typed = try XCTUnwrap(mistake("ec13.s54.translate", " Jedem jer gladan sam. "))
        XCTAssertEqual(typed.answer, "Jedem jer gladan sam.")
        XCTAssertEqual(typed.right.first, "Jedem jer sam gladan.")
        XCTAssertNil(typed.shown, "only the English was there")
        let picked = try XCTUnwrap(mistake("ec13.s54.pick", "je"))
        XCTAssertEqual([picked.shown, picked.answer, picked.right.first], ["Jedem jer ___ gladan.", "Jedem jer je gladan.", "Jedem jer sam gladan."])
        let read = try XCTUnwrap(mistake("ec13.s54.meaning", "I'm eating because I'm thirsty. (a man speaking)"))
        XCTAssertEqual(read.shown, "Jedem jer sam gladan.")
        XCTAssertNil(read.english, "that's the answer")
        XCTAssertTrue(read.right[0].contains("hungry"))
    }

    func testEveryKindOfQuestionButPairsPicturesAndSpeaking() throws {
        var kinds: Set<ExerciseKind> = []
        for chapter in Self.chapters {
            for item in chapter.exercises {
                let mistake = Mistake(exercise: item, sentence: chapter.sentence(item.sentence), answer: "x", point: nil, notes: [], chapter: 1)
                if mistake != nil, let type = item.type { kinds.insert(type) }
            }
        }
        XCTAssertTrue(kinds.isSuperset(of: [.translate, .build, .fill, .pickForm, .spot, .listen, .hear, .meaning, .heard, .ask]))
        XCTAssertTrue(kinds.isDisjoint(with: [.speak, .say, .match, .picture]))
    }

    func testGeminiSeesWhatFlekaKnows() throws {
        let rule = try XCTUnwrap(Self.chapters.first { $0.number == 13 }?.grammarPoints.last?.rule)
        let mistake = try XCTUnwrap(mistake("ec13.s54.translate", "Jedem jer gladan sam.", notes: [rule, "**sam** comes right after **jer**."]))
        let text = Explaining.message(mistake)
        XCTAssertTrue(text.contains("Learner's answer: Jedem jer gladan sam.\nRight: Jedem jer sam gladan."))
        XCTAssertTrue(text.contains("Also accepted: Jedem zato što sam gladan.") || text.contains("| Jedem zato što sam gladan."))
        XCTAssertEqual(text.components(separatedBy: rule).count, 2, "the rule once, though Fleka has said it")
        XCTAssertTrue(text.hasSuffix("The app has said: **sam** comes right after **jer**."))
        XCTAssertTrue(Explaining.message(try XCTUnwrap(self.mistake("ec13.s54.translate", nil))).contains("The learner didn't know."))
        XCTAssertTrue(Explaining.instructions(chapter: 13, german: true).contains("German"))
        XCTAssertFalse(Explaining.instructions(chapter: 13, german: false).contains("German"))
    }

    func testAnExplanationIsRead() throws {
        func read(_ json: String) throws -> Explanation? {
            Explaining.result(from: try JSONSerialization.data(withJSONObject: ["candidates": [["content": ["parts": [["text": json]]]]]]))
        }
        XCTAssertEqual(try read(#"{"verdict": "wrong", "why": " **jer** takes the first place. "}"#),
                       Explanation(alsoRight: false, why: "**jer** takes the first place."))
        XCTAssertEqual(try read(#"{"verdict": "also_right", "why": "It says the same."}"#)?.alsoRight, true)
        XCTAssertNil(try read(#"{"verdict": "wrong", "why": ""}"#))
        XCTAssertNil(try read("oops"))
    }
}
