import Foundation
import XCTest
@testable import FlekaCore

/// "Your turn": what Gemini is asked, and what is made of its answer.
final class GradingTests: XCTestCase {
    private func reply(_ json: String, thought: Bool = false) throws -> Data {
        let parts: [[String: Any]] = (thought ? [["text": "Let me see…", "thought": true]] : []) + [["text": json]]
        return try JSONSerialization.data(withJSONObject: ["candidates": [["content": ["parts": parts]]]])
    }

    func testAnAnswerIsRead() throws {
        let json = """
        {"corrected": "Volim kavu.", "errors": [{"wrong": "kava", "right": "kavu", "category": "case", "explanation": "volim takes A."}],
         "is_correct": false, "reply": {"en": "Me too! What are you drinking?", "hr": "I ja! Što piješ?", "start": "Pijem"}}
        """
        let result = try XCTUnwrap(Grading.result(from: reply(json, thought: true), answer: "Volim kava."))
        XCTAssertFalse(result.isCorrect)
        XCTAssertEqual(result.errors.map(\.right), ["kavu"])
        XCTAssertEqual(result.reply, .init(hr: "I ja! Što piješ?", en: "Me too! What are you drinking?", start: "Pijem"))
    }

    func testATaskOnItsOwnHasNoReply() throws {
        let plain = #"{"is_correct": true, "corrected": "Volim kavu.", "errors": []}"#
        XCTAssertNil(try XCTUnwrap(Grading.result(from: reply(plain), answer: "Volim kavu.")).reply)
        let empty = #"{"is_correct": true, "corrected": "Volim kavu.", "errors": [], "reply": {"hr": " ", "en": ""}}"#
        XCTAssertNil(try XCTUnwrap(Grading.result(from: reply(empty), answer: "Volim kavu.")).reply, "an empty bubble")
        XCTAssertNil(Grading.result(from: Data("oops".utf8), answer: ""))
        XCTAssertNil(Grading.result(from: try reply("not json"), answer: ""))
        XCTAssertFalse(Grading.instructions(chapter: 9, chat: nil, words: ["kava"]).contains("Baka"))
        XCTAssertNil((Grading.schema(nil)["properties"] as? [String: Any])?["reply"])
    }

    func testTheVerdictFitsTheErrors() throws {
        func verdict(_ correct: Bool, _ corrected: String, errors: String = "", answer: String) throws -> GradeResult {
            let json = #"{"is_correct": \#(correct), "corrected": "\#(corrected)", "errors": [\#(errors)]}"#
            return try XCTUnwrap(Grading.result(from: reply(json), answer: answer))
        }
        let fix = #"{"wrong": "kava", "right": "kavu", "category": "case", "explanation": "A."}"#
        XCTAssertTrue(try verdict(false, "Volim kavu.", answer: "volim kavu").isCorrect, "only a full stop")
        XCTAssertFalse(try verdict(false, "Volim kavu.", answer: "volim kava").isCorrect, "changed, if without a word on why")
        XCTAssertFalse(try verdict(true, "Volim kavu.", errors: fix, answer: "volim kava").isCorrect)
        XCTAssertEqual(try verdict(false, "Volim kavu, pijem kavu.", errors: fix + "," + fix, answer: "volim kava, pijem kava").errors.count, 1)
    }

    func testTheChatFitsTheChapter() {
        XCTAssertNil(Chat.after(answer: 1, chapter: 1), "EC 1 is single words")
        XCTAssertEqual((1...Chat.answers(chapter: 3)).map { Chat.after(answer: $0, chapter: 3) }, [.lastWord])
        XCTAssertEqual((1...Chat.answers(chapter: 12)).map { Chat.after(answer: $0, chapter: 12) }, [.question, .question, .lastWord])
    }

    func testGrandmaKnowsWhatYouKnow() throws {
        let vocabulary = Vocabulary(chapters: try ContentTests.loadChapters())
        let words = Grading.words(["kava", "biti", "mi²", "mi", "past³", "Ana"], vocabulary: vocabulary)
        XCTAssertEqual(words, ["biti", "kava", "mi"], "no names, no marks, each once")
        let early = Grading.instructions(chapter: 12, chat: .question, words: words)
        XCTAssertTrue(early.contains("Words the learner knows: biti, kava, mi."))
        XCTAssertTrue(early.contains("present tense only"))
        XCTAssertTrue(early.contains("start = "))
        let late = Grading.instructions(chapter: 24, chat: .lastWord, words: [])
        XCTAssertTrue(late.contains("present or past tense"))
        XCTAssertTrue(late.contains("don't ask anything"))
        XCTAssertFalse(late.contains("start = "))
    }

    func testTheChatSoFarGoesAlong() throws {
        let body = Grading.body(answer: "Da, volim.", task: "Answer Grandma's last question.", chapter: 8, chat: .question,
                                earlier: [.init(you: "Pijem kavu.", grandma: "Voliš li kavu?")], words: ["kava"])
        let data = try JSONSerialization.data(withJSONObject: body, options: .sortedKeys)
        let text = try XCTUnwrap(String(data: data, encoding: .utf8))
        XCTAssertTrue(text.contains(#"Learner: Pijem kavu.\nBaka Mara: Voliš li kavu?\nLearner's answer: Da, volim."#))
        XCTAssertTrue(text.contains("thinkingLevel"))
        // The keys come in alphabetical order: the correction is written before Grandma's reply.
        let reply = try XCTUnwrap(text.range(of: #""reply":{"properties""#)), corrected = try XCTUnwrap(text.range(of: #""corrected":{"#))
        XCTAssertLessThan(corrected.lowerBound, reply.lowerBound)
    }
}
