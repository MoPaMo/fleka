import Foundation
import XCTest
@testable import FlekaCore

final class FlagTests: XCTestCase {
    static let chapters = (try? ContentTests.loadChapters()) ?? []
    static let lexicon = FormLexicon(chapters: chapters)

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
        XCTAssertFalse(try flag("ec05.s22.translate", .croatian).isFixed(in: Self.chapters, lexicon: Self.lexicon))
        XCTAssertFalse(try flag("ec05.s22.translate", .answer, typed: "Ana gleda magarca.").isFixed(in: Self.chapters, lexicon: Self.lexicon))
        XCTAssertTrue(try flag("ec07.s26.translate", .answer, typed: "Vraćam se sutra.").isFixed(in: Self.chapters, lexicon: Self.lexicon))
        XCTAssertTrue(try flag("ec05.s22.translate", .croatian).isFixed(in: [], lexicon: Self.lexicon))
    }

    func testOldFlagsStayWhatTheyWere() throws {
        // Seven lines, as saved by earlier versions; only typed gaps bring their hint along.
        XCTAssertEqual(try flag("ec05.s22.translate", .croatian).content.components(separatedBy: "\n").count, 7)
        XCTAssertTrue(try flag("ec16.s4.fill", .english).content.hasSuffix("\nGoran"))
        XCTAssertFalse(try flag("ec05.s22.heard", .english).isFixed(in: Self.chapters, lexicon: Self.lexicon), "items made in the app can be flagged too")
        XCTAssertFalse(try flag("ec05.s22.say", .answer, typed: "Ana gleda magarca").isFixed(in: Self.chapters, lexicon: Self.lexicon))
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

    func testAWrongExplanationLeavesTheItemAlone() throws {
        let chapter = try XCTUnwrap(Self.chapters.first { $0.id == "ec05" })
        let item = try XCTUnwrap(chapter.exercises.first { $0.id == "ec05.s22.translate" })
        func why(_ author: ItemFlag.Author, _ text: String) -> ItemFlag {
            ItemFlag(exercise: item, sentence: chapter.sentence(item.sentence), reason: .explanation, note: "", typed: "Ana vidi magarac.",
                     date: Date(timeIntervalSince1970: 1_800_000_000), version: "0.1.80", explanation: text, author: author)
        }
        var progress = CourseProgress()
        progress.mistakes = [item.id: .now]
        progress.add(flag: why(.fleka, "Fleka's reason"))
        progress.add(flag: why(.gemini, "Gemini's reason"))
        XCTAssertEqual(progress.mistakes.count, 1, "the mistake still counts")
        XCTAssertEqual(chapter.hiding(progress.flags), chapter, "and the item still comes up")
        XCTAssertEqual(progress.flags.count, 2, "each explanation has a flag of its own")
        let report = CourseProgress.report(progress.flags)
        XCTAssertTrue(report.contains("Fleka said: Fleka's reason") && report.contains("Gemini said: Gemini's reason"))
        XCTAssertFalse(progress.flags[1].isFixed(in: [], lexicon: Self.lexicon), "Gemini's go when you say so")
        // A doubtful sentence can be flagged as well, and each flag goes by itself.
        progress.add(flag: try flag(item.id, .croatian))
        XCTAssertTrue(progress.mistakes.isEmpty)
        progress.removeFlag(progress.flags[0].id)
        XCTAssertEqual(progress.flags.map(\.reason), [.explanation, .croatian])
        XCTAssertEqual(try JSONDecoder().decode(CourseProgress.self, from: JSONEncoder().encode(progress)).flags, progress.flags)
    }

    func testAWrongCardIsFixedOnceItChanges() throws {
        let chapter = try XCTUnwrap(Self.chapters.first { $0.id == "ec13" })
        let point = try XCTUnwrap(chapter.grammarPoints.last), card = try XCTUnwrap(point.teach?.last)
        let flag = ItemFlag(card: card, number: 4, of: point, note: "jer?", date: .now, version: "0.1.80")
        XCTAssertFalse(flag.isFixed(in: Self.chapters, lexicon: Self.lexicon))
        XCTAssertTrue(flag.isFixed(in: Self.chapters.filter { $0.id != "ec13" }, lexicon: Self.lexicon))
        XCTAssertEqual(chapter.hiding([flag]), chapter)
        XCTAssertTrue(CourseProgress.report([flag]).contains("Fleka said: **jer** means *because*."))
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
        progress.add(flag: try flag(wrong[1].id, .croatian))
        XCTAssertTrue(progress.weakSpots().isEmpty, "one sentence is no pattern")
        XCTAssertEqual(progress.errorLog.count, 1)
    }

    func accepts(_ answer: String, for sentence: String) throws -> Bool {
        let chapter = try XCTUnwrap(Self.chapters.first { $0.sentence(sentence) != nil })
        let item = try XCTUnwrap(chapter.exercises.first { $0.id == sentence + ".translate" })
        return AnswerChecker.check(answer, accepted: item.acceptedAnswers, lexicon: Self.lexicon).accepted
    }

    func testOtherCorrectAnswersAreAccepted() throws {
        let cases = [("ec10.s7", "Ona je zdrava"), ("ec07.s26", "Vraćam se sutra"), ("ec07.s18", "Moje ime je Goran"),
                     ("ec12.s34", "Hvala lijepa"), ("ec13.s31", "Mi smo umorni"), ("ec09.s37", "Kad Ana odlazi u Split"),
                     ("ec14.s24", "Moje je pivo hladno"), ("ec09.s21", "Brod dolazi u pola četiri"), ("ec08.s30", "Toplo je ovdje"),
                     ("ec12.s36", "Dobrodošli u Hrvatsku"), ("ec05.s25", "Ja ne poznajem Darija"), ("ec04.s6", "Nikada ne pijem kavu"),
                     ("ec03.s49", "Marko čeka sestru"), ("ec07.s44", "Ne brijem se danas"), ("ec07.s44", "Ja se ne brijem danas"),
                     ("ec24.s11", "Ja sam radio jučer"), ("ec25.s3", "Oni nas čekaju"), ("ec16.s2", "Baka daje Ivanu tortu"),
                     ("ec11.s18", "Kolač je sladak"), ("ec29.s32", "Ove torte su dobre"),
                     ("ec11.s40", "Nebo je sivo danas"), ("ec02.s37", "Čitam, ana spava"), ("ec02.s38", "Kuham, a Marko uči"),
                     ("ec02.s39", "Pjevam, on spava"), ("ec21.s58", "Iz Berlina sam, a mama je iz Zagreba"), ("ec14.s16", "Vozim crn auto")]
        for (sentence, answer) in cases {
            XCTAssertTrue(try accepts(answer, for: sentence), "\(sentence): \(answer)")
        }
        // Still wrong: the little word first, or no agreement.
        for (sentence, answer) in [("ec07.s26", "Se vraćam sutra"), ("ec10.s7", "Ona je zdrav"), ("ec08.s30", "Je toplo ovdje"),
                                   ("ec07.s44", "Danas ne brijem se"), ("ec24.s11", "Ja jučer sam radio"), ("ec16.s2", "Baka daje Ivanu torta"),
                                   ("ec07.s12", "Ne se brijem")] {
            XCTAssertFalse(try accepts(answer, for: sentence), "\(sentence): \(answer)")
        }
    }

    func check(_ typed: String, _ id: String) throws -> CheckResult {
        let item = try XCTUnwrap(Self.chapters.flatMap(\.exercises).first { $0.id == id })
        return AnswerChecker.check(typed, accepted: item.acceptedAnswers, lexicon: Self.lexicon)
    }

    /// Vozim crn auto is right, but where the -i is the exercise, the word you start from isn't an answer.
    func testTheShortFormDoesNotPassWhereTheLongOneIsPractised() throws {
        for id in ["ec14.s16.fill", "ec14.s16.spot"] {
            let result = try check("Vozim crn auto", id)
            XCTAssertFalse(result.accepted, id)
            XCTAssertEqual(result.remarks, ["**crn** is masculine. You need the form with -i: **crni**."])
        }
        XCTAssertFalse(try check("Vozim nov auto", "ec10.s39.fill").accepted)
        XCTAssertTrue(try check("Luka ima veliki nos", "ec27.s44.fill").accepted, "the longer form is no shortcut")
        XCTAssertTrue(try check("Ana vozi mojeg brata na posao", "ec14.s26.fill").accepted)
    }

    func testAWrongFormIsExplainedByItsOwnRule() throws {
        XCTAssertEqual(try check("Moj pas je malog, ali puno jede", "ec14.s46.fill").remarks,
                       ["**malog** is for a man or an animal as the object. Here it's **mali**."])
        let items = Self.chapters.flatMap(\.exercises)
        // The joining word is only explained where it's the one to pick.
        let joining = Set(items.filter { $0.type == .pickForm && ["ali", "a", "jer", "ili"].contains($0.answer) }.compactMap(\.sentence))
        for item in items where [.pickForm, .fill, .spot, .pickSentence].contains(item.type) && !joining.contains(item.sentence ?? "") {
            let why = item.explain ?? ""
            XCTAssertFalse(["**ali** is", "**a** compares", "**jer** is", "**ili** is"].contains(where: why.hasPrefix), item.id)
        }
        XCTAssertTrue(try XCTUnwrap(items.first { $0.id == "ec11.s9.fill" }?.explain).contains("the neuter ending is **-e**"))
    }

    func testWhatYouSaidIsComparedWordByWord() throws {
        XCTAssertEqual(try check("Gu više nije u poslu", "ec15.s51.say").spokenRemarks, ["That's **Gu** instead of **Goran**, **u** instead of **na**."])
        XCTAssertEqual(try check("Goran nije na poslu", "ec15.s51.say").spokenRemarks, ["Missing: **više**."])
        XCTAssertEqual(try check("Goran više nije na posao", "ec15.s51.say").spokenRemarks.count, 1, "the form, and nothing twice")
    }

    func testANoteAddedLaterClearsTheFlag() throws {
        let item = try XCTUnwrap(Self.chapters.flatMap(\.exercises).first { $0.id == "ec12.s18.translate" })
        let before = Exercise(id: item.id, kind: item.kind, points: item.points, sentence: item.sentence, en: item.en, explain: item.explain)
        let chapter = try XCTUnwrap(Self.chapters.first { $0.id == "ec12" })
        let flag = ItemFlag(exercise: before, sentence: chapter.sentence(item.sentence), reason: .other, note: "", typed: "Izgladiš umoran",
                            date: .now, version: "0.1.64")
        XCTAssertNotNil(item.note)
        XCTAssertTrue(flag.isFixed(in: Self.chapters, lexicon: Self.lexicon))
    }

    func testTheEverydayOrderIsTheAnswerShown() throws {
        let chapter = try XCTUnwrap(Self.chapters.first { $0.id == "ec03" })
        for kind in ["build", "translate"] {
            let item = try XCTUnwrap(chapter.exercises.first { $0.id == "ec03.s28.\(kind)" })
            XCTAssertEqual(item.acceptedAnswers, ["Ivan čeka Anu.", "Anu čeka Ivan."])
        }
    }
}
