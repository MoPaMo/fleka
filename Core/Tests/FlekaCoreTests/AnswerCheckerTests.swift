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

    func testAWrongEndingIsNoTypo() {
        let lexicon = FormLexicon([
            "plakati": [["plakati", "inf"], ["plačem", "pres-1"], ["plače", "pres-3"]],
            "vraćati": [["vraćati", "inf"], ["vraćam", "pres-1"], ["vraća", "pres-3"]],
            "gladan": [["gladan", "masc"], ["gladna", "fem"], ["gladni", "masc before a noun, or plural (men or mixed)"]],
            "sastanak": [["sastanak", "N/A sg"], ["sastanku", "DL sg"], ["sastanka", "G sg"]],
            "kuhinja": [["kuhinja", "N sg"], ["kuhinju", "A sg"], ["kuhinji", "DL sg"]],
            "mlijeko": [["mlijeko", "N/A sg"], ["mlijeku", "DL sg"], ["mlijeka", "G sg"]],
        ])
        for (typed, right) in [("plaču", "plače"), ("vraćim", "vraćam"), ("gladana", "gladna"), ("sastanaku", "sastanku"), ("kuhinjo", "kuhinju")] {
            let r = AnswerChecker.check("Ivan \(typed)", accepted: ["Ivan \(right)."], lexicon: lexicon)
            XCTAssertFalse(r.accepted, typed)
            XCTAssertEqual(r.edits.map(\.isEnding), [true], typed)
            XCTAssertEqual(r.remarks, ["Right word, wrong form: **\(right)**, not **\(typed)**."])
        }
        // A slip in the part that never changes says nothing about the form.
        for (typed, right) in [("kuhnju", "kuhinju"), ("mljeku", "mlijeku"), ("sasatnku", "sastanku"), ("vračaam", "vraćam"), ("glladna", "gladna")] {
            let r = AnswerChecker.check("Ivan \(typed)", accepted: ["Ivan \(right)."], lexicon: lexicon)
            XCTAssertEqual(r.accepted, AnswerChecker.levenshtein(Array(Normalizer.folded(typed)), Array(Normalizer.folded(right))) == 1, typed)
        }
    }

    func testLongerAdjectiveFormsAreRight() {
        let lexicon = FormLexicon([
            "crn": [["crn", "masc"], ["crnog", "A, male person or animal, or G"], ["crnom", "masc or neut DL"]],
            "moj": [["moj", "masc"], ["mojeg", "A, male person or animal"], ["mojem", "masc or neut DL"]],
            "grad": [["grad", "N/A sg"], ["gradom", "with, by"]],
        ])
        for (typed, right) in [("crnoga", "crnog"), ("crnome", "crnom"), ("crnomu", "crnom"), ("mojega", "mojeg"), ("mojemu", "mojem")] {
            let r = AnswerChecker.check("Vidim \(typed)", accepted: ["Vidim \(right)."], lexicon: lexicon)
            XCTAssertTrue(r.accepted, typed)
            XCTAssertTrue(r.flags.isEmpty, "\(typed) is no typo")
        }
        for (typed, right) in [("mojeme", "mojem"), ("crnogu", "crnog"), ("gradome", "gradom")] {
            XCTAssertFalse(AnswerChecker.check("Vidim \(typed)", accepted: ["Vidim \(right)."], lexicon: lexicon).accepted, typed)
        }
    }

    func testLocationInsteadOfDestinationIsDiagnosed() {
        let r = AnswerChecker.check("Idem u Zagrebu", accepted: ["Idem u Zagreb."], lexicon: lexicon)
        XCTAssertFalse(r.accepted)
        XCTAssertEqual(r.diagnoses.first?.message, "**Zagrebu** is the form for *where* and *to whom*. You need the dictionary form: **Zagreb**.")
    }

    func testClausesComparisonsAndNumbersKeepTheirOrder() {
        let lexicon = FormLexicon(["čitati": [["čitam", "pres-1"]], "spavati": [["spava", "pres-3"]], "pjevati": [["pjeva", "pres-3"]]])
        func accepts(_ typed: String, _ answer: String) -> Bool { AnswerChecker.check(typed, accepted: [answer], lexicon: lexicon).accepted }
        XCTAssertFalse(accepts("Ja spava, Ana čitam.", "Ja čitam, Ana spava."))
        XCTAssertTrue(accepts("Ana spava, ja čitam.", "Ja čitam, Ana spava."), "whole clauses may change places")
        XCTAssertFalse(accepts("Vlak pjeva kao pas.", "Pas pjeva kao vlak."))
        XCTAssertFalse(accepts("pet i trideset", "trideset i pet"), "fünfunddreißig")
        XCTAssertTrue(accepts("Ivan i Ana pjevaju", "Ana i Ivan pjevaju"))
    }

    func testOnlyAndTooStayWithTheirWord() {
        func accepts(_ typed: String, _ answer: String) -> Bool { AnswerChecker.check(typed, accepted: [answer]).accepted }
        XCTAssertFalse(accepts("Samo Goran voli nju", "Goran voli samo nju."), "only Goran loves her")
        XCTAssertTrue(accepts("Samo nju Goran voli", "Goran voli samo nju."))
        XCTAssertFalse(accepts("Ja volim i kavu", "I ja volim kavu."), "I like coffee, among other things")
        XCTAssertTrue(accepts("Kavu volim i ja", "I ja volim kavu."))
    }

    func testSaCountsAsSButNotTheOtherWayRound() {
        XCTAssertTrue(AnswerChecker.check("Vraćam se sa plaže.", accepted: ["Vraćam se s plaže."]).accepted)
        XCTAssertFalse(AnswerChecker.check("Dolazim s sastanka.", accepted: ["Dolazim sa sastanka."]).accepted)
    }

    func testOrderHintFitsWhatWasTyped() {
        func hint(_ typed: String, _ answer: String) -> String? { AnswerChecker.check(typed, accepted: [answer]).orderHint }
        XCTAssertEqual(hint("Ne te vidim.", "Ne vidim te."), "Right words, wrong order. **ne** and its verb count as one word, so **te** comes after both.")
        XCTAssertEqual(hint("Ana čeka me.", "Ana me čeka."), "Right words, wrong order. **me** goes second.")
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

    func testDigitsCountAsTheirWords() {
        XCTAssertEqual(SpeechMatcher.best(transcript: "dolazim u 5", answers: ["Dolazim u pet."]).verdict, .pass)
        XCTAssertEqual(SpeechMatcher.spelled("Imam 2 sestre", like: ["Imam dvije sestre."]), "Imam dvije sestre")
        XCTAssertEqual(SpeechMatcher.spelled("Imam 2 sestre", like: ["Imam sestre."]), "Imam 2 sestre")
        XCTAssertEqual(SpeechMatcher.spelled("35.", like: ["trideset i pet"]), "trideset i pet")
        XCTAssertEqual(SpeechMatcher.spelled("Dolazimo 5. 8.", like: ["Dolazimo petog osmog."]), "Dolazimo petog osmog")
        XCTAssertEqual(SpeechMatcher.spelled("Vraćam se 25.", like: ["Vraćam se dvadeset i petog."]), "Vraćam se dvadeset i petog")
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
