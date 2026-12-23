import XCTest
@testable import FlekaCore

final class NormalizerTests: XCTestCase {
    func testBasicKeepsDiacritics() {
        XCTAssertEqual(Normalizer.basic("  Volim KAVU!  "), "volim kavu")
        XCTAssertEqual(Normalizer.basic("Pijem čaj, a ti?"), "pijem čaj a ti")
    }

    func testFoldedRemovesCroatianDiacritics() {
        XCTAssertEqual(Normalizer.folded("Čaj, šuma, žaba, đak, ćevapi"), "caj suma zaba dak cevapi")
        XCTAssertEqual(Normalizer.folded("djak"), "dak")
    }

    func testDisplayTokensKeepCase() {
        XCTAssertEqual(Normalizer.displayTokens("Idem u Zagreb."), ["Idem", "u", "Zagreb"])
    }
}

final class AnswerCheckerTests: XCTestCase {
    let lexicon = FormLexicon([
        "kava": [["kava", "N sg"], ["kavu", "A sg"], ["kave", "G sg"]],
        "Zagreb": [["Zagreb", "N/A sg"], ["Zagrebu", "DL sg"]],
    ])

    func testExactMatchIgnoresCaseAndPunctuation() {
        let r = AnswerChecker.check("volim kavu", accepted: ["Volim kavu."])
        XCTAssertTrue(r.accepted)
        XCTAssertTrue(r.flags.isEmpty)
    }

    func testAnyAcceptedVariantCounts() {
        let r = AnswerChecker.check("Ja pijem čaj", accepted: ["Pijem čaj.", "Ja pijem čaj."])
        XCTAssertTrue(r.accepted)
        XCTAssertEqual(r.closestAnswer, "Ja pijem čaj.")
    }

    func testMissingDiacriticsAreAcceptedWithFlag() {
        let r = AnswerChecker.check("Pijem caj", accepted: ["Pijem čaj."])
        XCTAssertTrue(r.accepted)
        XCTAssertEqual(r.flags, [.missingDiacritics(typed: "caj", expected: "čaj")])
    }

    func testCSwapIsFlaggedSeparately() {
        let r = AnswerChecker.check("Idem kuči", accepted: ["Idem kući."])
        XCTAssertTrue(r.accepted)
        XCTAssertEqual(r.flags, [.cSwap(typed: "kuči", expected: "kući")])
    }

    func testWrongCaseIsDiagnosed() {
        let r = AnswerChecker.check("Volim kava", accepted: ["Volim kavu."], lexicon: lexicon)
        XCTAssertFalse(r.accepted)
        XCTAssertEqual(r.wrongWordIndices, [1])
        XCTAssertEqual(r.diagnoses.first?.typedTags, "N sg")
        XCTAssertEqual(r.diagnoses.first?.expectedTags, "A sg")
        XCTAssertEqual(r.diagnoses.first?.message, "**kava** is the dictionary form. You need the object form: **kavu**.")
    }

    func testOneLetterOffFromAnotherFormIsNotATypo() {
        let r = AnswerChecker.check("Volim kave", accepted: ["Volim kavu."], lexicon: lexicon)
        XCTAssertFalse(r.accepted)
        XCTAssertEqual(r.diagnoses.first?.typedTags, "G sg")
    }

    func testRealTypoInLongWordIsAccepted() {
        let r = AnswerChecker.check("Idem u Zagrb", accepted: ["Idem u Zagreb."], lexicon: lexicon)
        XCTAssertTrue(r.accepted)
        XCTAssertEqual(r.flags, [.typo(typed: "Zagrb", expected: "Zagreb")])
    }

    func testAWrongFormWithoutHooksIsNotATypo() {
        let lexicon = FormLexicon(["šalica": [["šalica", "N sg"], ["šalicu", "A sg"]]])
        let r = AnswerChecker.check("Trazim salica", accepted: ["Tražim šalicu."], lexicon: lexicon)
        XCTAssertFalse(r.accepted)
        XCTAssertEqual(r.diagnoses.first?.message, "**salica** is the dictionary form. You need the object form: **šalicu**.")
        XCTAssertTrue(AnswerChecker.check("Trazim salicu", accepted: ["Tražim šalicu."], lexicon: lexicon).accepted)
    }

    func testOrderIsComparedWithEveryAcceptedAnswer() {
        // The closest answer needs another word; one further off has the same words.
        let marko = AnswerChecker.check("Marko čeka sestru", accepted: ["Sestru čeka Marko.", "Marko čeka moju sestru."])
        XCTAssertTrue(marko.accepted)
        XCTAssertTrue(AnswerChecker.check("Ja idem na sastanak sutra", accepted: ["Sutra idem na sastanak.", "Ja sutra idem na sastanak."]).accepted)
        let se = AnswerChecker.check("Ja ne brijem se", accepted: ["Ne brijem se.", "Ja se ne brijem."])
        XCTAssertFalse(se.accepted)
        XCTAssertTrue(se.wordOrderOnly)
        XCTAssertEqual(se.closestAnswer, "Ja se ne brijem.")
    }

    func testLocationInsteadOfDestinationIsDiagnosed() {
        let r = AnswerChecker.check("Idem u Zagrebu", accepted: ["Idem u Zagreb."], lexicon: lexicon)
        XCTAssertFalse(r.accepted)
        XCTAssertEqual(r.diagnoses.first?.message, "**Zagrebu** is the form for *where* and *to whom*. You need the dictionary form: **Zagreb**.")
    }

    func testWordOrderOnly() {
        let r = AnswerChecker.check("Ja vidio sam Anu", accepted: ["Ja sam vidio Anu."])
        XCTAssertFalse(r.accepted)
        XCTAssertTrue(r.wordOrderOnly)
        XCTAssertEqual(r.wrongWordIndices, [1, 2])
    }

    func testMissingWordIsWrong() {
        let r = AnswerChecker.check("Idem kavu", accepted: ["Idem na kavu."])
        XCTAssertFalse(r.accepted)
    }

    func testExtraWordIsMarked() {
        let r = AnswerChecker.check("Idem na na kavu", accepted: ["Idem na kavu."])
        XCTAssertFalse(r.accepted)
        XCTAssertEqual(r.wrongWordIndices.count, 1)
    }
}

final class SpeechMatcherTests: XCTestCase {
    func testFullMatch() {
        let s = SpeechMatcher.best(transcript: "dobar dan", answers: ["Dobar dan!"])
        XCTAssertEqual(s.value, 1, accuracy: 0.001)
        XCTAssertEqual(s.verdict, .pass)
    }

    func testPartialMatchListsMissingWords() {
        let s = SpeechMatcher.best(transcript: "volim", answers: ["Volim kavu."])
        XCTAssertEqual(s.value, 0.5, accuracy: 0.001)
        XCTAssertEqual(s.missing, ["kavu"])
        XCTAssertEqual(s.verdict, .retry)
    }

    func testRecognizerWithoutDiacriticsStillPasses() {
        let s = SpeechMatcher.best(transcript: "Pijem caj", answers: ["Pijem čaj."])
        XCTAssertEqual(s.verdict, .pass)
    }
}

final class BlankTests: XCTestCase {
    func testFillsStemAndReturnsWholeWord() {
        let r = Blank.fill("Ana čita knjig___.", with: "u")
        XCTAssertEqual(r.sentence, "Ana čita knjigu.")
        XCTAssertEqual(r.word, "knjigu")
    }

    func testFillsWholeWordGap() {
        let r = Blank.fill("Volim ___.", with: "kavu")
        XCTAssertEqual(r.sentence, "Volim kavu.")
        XCTAssertEqual(r.word, "kavu")
    }
}
