import XCTest
@testable import FlekaCore

final class FSRSTests: XCTestCase {
    let fsrs = FSRS()
    let day: TimeInterval = 86_400
    let start = Date(timeIntervalSince1970: 1_800_000_000)

    func testFirstReviewUsesInitialStability() {
        let s = fsrs.first(.good, now: start)
        XCTAssertEqual(s.stability, FSRS.defaultWeights[2], accuracy: 1e-9)
        XCTAssertEqual(s.reps, 1)
        XCTAssertGreaterThan(s.due, start)
    }

    func testRecallAtStabilityIsAboutNinetyPercent() {
        XCTAssertEqual(fsrs.retrievability(elapsedDays: 10, stability: 10), 0.9, accuracy: 1e-6)
    }

    func testIntervalEqualsStabilityAtNinetyPercentRetention() {
        XCTAssertEqual(fsrs.interval(stability: 12), 12, accuracy: 0.5)
    }

    func testGoodReviewOnTimeGrowsStability() {
        let s1 = fsrs.first(.good, now: start)
        let s2 = fsrs.next(s1, .good, now: s1.due)
        XCTAssertGreaterThan(s2.stability, s1.stability)
        XCTAssertGreaterThan(s2.due, s1.due)
    }

    func testAgainShrinksStabilityAndCountsLapse() {
        let s1 = fsrs.first(.easy, now: start)
        let s2 = fsrs.next(s1, .good, now: s1.due)
        let s3 = fsrs.next(s2, .again, now: s2.due)
        XCTAssertLessThan(s3.stability, s2.stability)
        XCTAssertEqual(s3.lapses, 1)
    }

    func testEasyBeatsGoodBeatsHard() {
        let s1 = fsrs.first(.good, now: start)
        let later = s1.due.addingTimeInterval(2 * day)
        let hard = fsrs.next(s1, .hard, now: later).stability
        let good = fsrs.next(s1, .good, now: later).stability
        let easy = fsrs.next(s1, .easy, now: later).stability
        XCTAssertLessThan(hard, good)
        XCTAssertLessThan(good, easy)
    }

    func testDifficultyStaysInRange() {
        var s = fsrs.first(.again, now: start)
        for _ in 0..<20 { s = fsrs.next(s, .again, now: s.due) }
        XCTAssertLessThanOrEqual(s.difficulty, 10)
        XCTAssertGreaterThanOrEqual(s.difficulty, 1)
    }

    func testAccuracyToRating() {
        XCTAssertEqual(Rating(accuracy: 0.5), .again)
        XCTAssertEqual(Rating(accuracy: 0.7), .hard)
        XCTAssertEqual(Rating(accuracy: 0.9), .good)
        XCTAssertEqual(Rating(accuracy: 1.0), .easy)
    }
}

final class CourseDecodingTests: XCTestCase {
    func testDecodesChapterAndToleratesUnknownKinds() throws {
        let json = """
        {"id":"ec00","number":0,"title":"Sample","unit":0,"ecUrl":null,
         "grammarPoints":[{"id":"a-fem","title":"A of -a nouns","terms":["A"]}],
         "tip":null,
         "sentences":[{"id":"s1","hr":"Volim kavu.","en":"I love coffee.","audio":{"priority":1,"voice":"A"}}],
         "exercises":[{"id":"x1","kind":"pickForm","sentence":"s1","prompt":"Volim ___.","options":["kava","kavu"],"answer":"kavu"},
                      {"id":"x2","kind":"hologram"}],
         "forms":{"kava":[["kava","N sg"],["kavu","A sg"]]}}
        """
        let chapter = try JSONDecoder().decode(Chapter.self, from: Data(json.utf8))
        XCTAssertEqual(chapter.exercises.count, 2)
        XCTAssertEqual(chapter.exercises[0].type, .pickForm)
        XCTAssertNil(chapter.exercises[1].type)
        XCTAssertEqual(chapter.exercises[0].acceptedAnswers, ["kavu"])
        XCTAssertEqual(chapter.sentence("s1")?.hr, "Volim kavu.")
        XCTAssertEqual(chapter.lexicon.analyses(of: "kavu").first?.tags, "A sg")
    }
}
