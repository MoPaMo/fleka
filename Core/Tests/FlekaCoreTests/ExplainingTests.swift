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

    /// Gemini's reply as the service sends it.
    private func answer(_ json: String) throws -> Data {
        try JSONSerialization.data(withJSONObject: ["candidates": [["content": ["parts": [["text": json]]]]]])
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
        for point in Self.chapters.flatMap(\.grammarPoints) {
            let item = try XCTUnwrap(Self.chapters.flatMap(\.exercises).first { $0.type == .translate })
            let rule = Mistake(exercise: item, sentence: nil, answer: "x", point: point, notes: [], chapter: 1)?.rule ?? ""
            XCTAssertNil(rule.range(of: #"[?!]\."#, options: .regularExpression), rule)
        }
        XCTAssertTrue(Explaining.message(try XCTUnwrap(self.mistake("ec13.s54.translate", nil))).contains("The learner didn't know."))
    }

    /// Whether an answer is right after all is asked apart, and Gemini doesn't hear that Fleka said no.
    func testGeminiJudgesWithoutKnowingWhatFlekaSaid() throws {
        let mistake = try XCTUnwrap(mistake("ec13.s54.translate", "Jedem jer gladan sam."))
        XCTAssertTrue(mistake.couldBeRight)
        XCTAssertFalse(try XCTUnwrap(self.mistake("ec13.s54.translate", nil)).couldBeRight, "you said you didn't know")
        XCTAssertFalse(try XCTUnwrap(self.mistake("ec13.s54.pick", "je")).couldBeRight, "only one of the options fits")
        let question = String(data: try JSONSerialization.data(withJSONObject: Explaining.judgeBody(mistake)), encoding: .utf8) ?? ""
        XCTAssertTrue(question.contains("Jedem jer gladan sam."))
        XCTAssertFalse(question.contains("Jedem jer sam gladan."))
        XCTAssertTrue(Explaining.instructions(mistake).contains("chapters 1 to 13"))
    }

    func testGeminiIsToldTheOneWordThatDiffers() throws {
        let picked = try XCTUnwrap(mistake("ec14.s12.pick", "smeđog"))
        XCTAssertTrue(Explaining.message(picked).contains("Only one word differs: theirs is smeđog, Right has smeđeg."))
        let typed = try XCTUnwrap(mistake("ec13.s54.translate", "Jedem jer gladan sam."))
        XCTAssertFalse(Explaining.message(typed).contains("Only one word differs"), "two words changed places")
    }

    func testAPickedFormIsNeverCalledRight() throws {
        let picked = try XCTUnwrap(mistake("ec14.s12.pick", "smeđog"))
        let wrong = try answer(#"{"why": "Your answer **smeđeg konja** is actually correct. The app likely marked it wrong due to a technical error."}"#)
        XCTAssertNil(Explaining.why(from: wrong, for: picked))
        let fine = try answer(#"{"why": "After **đ** the ending is **-eg**, so **smeđeg** is right here and **smeđog** isn't."}"#)
        XCTAssertNotNil(Explaining.why(from: fine, for: picked))
    }

    func testGeminisAnswersAreRead() throws {
        let mistake = try XCTUnwrap(mistake("ec13.s54.translate", "Gladan sam pa jedem"))
        XCTAssertEqual(Explaining.why(from: try answer(#"{"why": " **jer** takes the first place. "}"#), for: mistake), "**jer** takes the first place.")
        XCTAssertNil(Explaining.why(from: try answer(#"{"why": ""}"#), for: mistake))
        XCTAssertNil(Explaining.why(from: try answer("oops"), for: mistake))
        XCTAssertTrue(Explaining.isRight(mistake, from: try answer(#"{"corrected": "Gladan sam, pa jedem.", "right": true}"#)))
        XCTAssertFalse(Explaining.isRight(mistake, from: try answer(#"{"corrected": "Jedem jer sam gladan.", "right": true}"#)), "it changed something")
        XCTAssertFalse(Explaining.isRight(mistake, from: try answer(#"{"corrected": "Gladan sam pa jedem", "right": false}"#)))
        XCTAssertFalse(Explaining.isRight(mistake, from: try answer("oops")))
    }
}
