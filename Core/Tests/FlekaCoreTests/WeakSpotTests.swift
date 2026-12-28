import Foundation
import XCTest
@testable import FlekaCore

final class WeakSpotTests: XCTestCase {
    static let chapters = (try? ContentTests.loadChapters()) ?? []
    static let analyzer = ErrorAnalyzer(chapters: chapters)
    static let allPoints = Set(chapters.flatMap { $0.grammarPoints.map(\.id) })

    var analyzer: ErrorAnalyzer { Self.analyzer }
    let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()
    func day(_ n: Int) -> Date { Date(timeIntervalSince1970: 1_800_000_000 + 86_400 * Double(n)) }

    func typed(_ hr: String, points: [String], kind: ExerciseKind = .translate, id: String = "x") -> Exercise {
        Exercise(id: id, kind: kind.rawValue, points: points, sentence: id, answers: [hr])
    }

    func find(_ answer: String, for hr: String, points: [String], known: Set<String>? = nil) -> [Finding] {
        let exercise = typed(hr, points: points)
        let result = AnswerChecker.check(answer, accepted: [hr], lexicon: analyzer.lexicon)
        XCTAssertFalse(result.accepted, answer)
        return analyzer.findings(for: exercise, typed: answer, result: result, known: known ?? Self.allPoints)
    }

    // MARK: - Causes

    func testNamesTheCause() {
        XCTAssertEqual(find("Ivan pije kava.", for: "Ivan pije kavu.", points: ["ec03.a-u"]).map(\.key), ["acc-fem"])
        XCTAssertEqual(find("Ivan pije kava.", for: "Ivan pije kavu.", points: ["ec03.a-u"]).first?.confusedWith, "nom")
        XCTAssertEqual(find("Riba je velik.", for: "Riba je velika.", points: ["ec10.fem"]).map(\.key), ["agree-fem"])
        XCTAssertEqual(find("Brijem.", for: "Brijem se.", points: ["ec07.se-self"]).map(\.key), ["se"])
        XCTAssertEqual(find("Ana pere se.", for: "Ana se pere.", points: ["ec07.second"]).map(\.key), ["order"])
        XCTAssertEqual(find("Idem na Zagreb.", for: "Idem u Zagreb.", points: ["ec06.u-dest"]).map(\.key), ["prep"])
        XCTAssertEqual(find("Je hladno.", for: "Nije hladno.", points: ["ec08.nije"]).map(\.key), ["neg"])
        XCTAssertEqual(find("Ivan pije vodu.", for: "Ivan pije kavu.", points: ["ec03.a-u"]).map(\.key), ["word:kava"])
        // A form that doesn't exist is still the right word.
        XCTAssertEqual(find("Riba je gladana.", for: "Riba je gladna.", points: ["ec11.fleeting"]).map(\.key), ["agree-fem"])
    }

    func testNamesTheCauseForLongPronounsAndWith() {
        XCTAssertEqual(find("Kolač je za ju.", for: "Kolač je za nju.", points: ["ec34.za-mene"]).map(\.key), ["pron-long"])
        XCTAssertEqual(find("Večeras smo kod nju.", for: "Večeras smo kod nje.", points: ["ec34.za-mene"]).map(\.key), ["pron-long"])
        XCTAssertEqual(find("Putujemo vlak.", for: "Putujemo vlakom.", points: ["ec35.by"]).map(\.key), ["with"])
        XCTAssertEqual(find("Idemo s vas.", for: "Idemo s vama.", points: ["ec35.with-me"]).map(\.key), ["with"])
        XCTAssertEqual(find("Goran pleše s mojim sestrom.", for: "Goran pleše s mojom sestrom.", points: ["ec35.adj-i"]).map(\.key), ["with"])
        // The same ending says where in EC 17, and the little s means from in EC 21.
        XCTAssertEqual(find("Radim u novi hotelu.", for: "Radim u novom hotelu.", points: ["ec17.om"]).map(\.key), ["adj-dl"])
        XCTAssertEqual(find("Vraćam se iz mora.", for: "Vraćam se s mora.", points: ["ec21.s"]).map(\.key), ["from"])
        XCTAssertEqual(find("Živim bratom.", for: "Živim s bratom.", points: ["ec35.with"]).map(\.key), ["with"])
    }

    func testAMadeUpFormCountsAgainstTheRuleThatWarnsOfIt() {
        let gladana = find("Ana je gladana.", for: "Ana je gladna.", points: ["ec11.fleeting"])
        XCTAssertEqual(gladana.map(\.key), ["agree-fem"])
        XCTAssertEqual(gladana.map(\.cause), [.form])
        // The same as when you tap it.
        let tapped = Self.chapters.flatMap(\.exercises).first { $0.type == .pickForm && $0.answer == "gladna" && $0.options?.contains("gladana") == true }
        XCTAssertEqual(tapped.map { analyzer.findings(for: $0, typed: "gladana", result: nil, known: Self.allPoints).map(\.key) }, ["agree-fem"])
        // A spelling mistake in another lesson goes to the spelling rule, not to this one.
        let mljeko = find("Trebam mljeko.", for: "Trebam mlijeko.", points: ["ec05.no-change"])
        XCTAssertEqual(mljeko.first?.key?.hasPrefix("point:ec01."), true)
        let early = find("Ana je gladana.", for: "Ana je gladna.", points: ["ec10.fem"], known: ["ec10.fem"])
        XCTAssertEqual(early.map(\.key), ["point:ec10.fem"])
    }

    func testUntaughtRulesFallBackToThePoint() {
        let found = find("Riba je velik.", for: "Riba je velika.", points: ["ec08.je"], known: ["ec08.je"])
        XCTAssertEqual(found.map(\.key), ["point:ec08.je"])
    }

    func testFarOffAnswersHaveNoCause() {
        let found = find("Ne znam ništa danas", for: "Ivan pije kavu.", points: ["ec03.a-u"])
        XCTAssertEqual(found.map(\.cause), [.unclear])
        XCTAssertEqual(found.map(\.key), ["point:ec03.a-u"])
    }

    func testEveryWrongOptionAndShownMistakeHasAKey() {
        for exercise in Self.chapters.flatMap(\.exercises) {
            switch exercise.type {
            case .pickForm?, .chips?:
                for option in exercise.options ?? [] where option != exercise.answer {
                    let found = analyzer.findings(for: exercise, typed: option, result: nil, known: Self.allPoints)
                    XCTAssertEqual(found.compactMap(\.key).count, 1, exercise.id)
                }
            case .spot?:
                XCTAssertNotNil(analyzer.spotPair(exercise), exercise.id)
            default: break
            }
        }
    }

    // MARK: - Fair blame

    func testOlderRulesAndSlipsDoNotLowerThisPoint() {
        let kava = typed("Riba je velika.", points: ["ec10.fem"], id: "a")
        let wrongCase = Attempt(exercise: kava, right: false, findings: [Finding(key: "acc-fem", cause: .form)])
        XCTAssertEqual(Blame.results([wrongCase]), [:])
        XCTAssertEqual(Blame.movedResults([wrongCase])["acc-fem"], PointResult(correct: 0, total: 1))
        let slip = Attempt(exercise: kava, right: false, findings: [Finding(key: nil, cause: .spelling)])
        XCTAssertEqual(Blame.results([slip]), [:])
        let word = Attempt(exercise: kava, right: false, findings: [Finding(key: "word:riba", cause: .word)])
        XCTAssertEqual(Blame.results([word]), [:])
        let own = Attempt(exercise: kava, right: false, findings: [Finding(key: "agree-fem", cause: .form)])
        XCTAssertEqual(Blame.results([own])["ec10.fem"], PointResult(correct: 0, total: 1))
    }

    func testOnlyTheCauseIsBlamedWhenAnExerciseHasTwoPoints() {
        let exercise = typed("Danas se brijem.", points: ["ec07.second", "ec07.shift"])
        let attempt = Attempt(exercise: exercise, right: false, findings: [Finding(key: "order", cause: .order)])
        XCTAssertEqual(Set(Blame.results([attempt]).keys), ["ec07.second"])
    }

    func testReadingAloudIsNoGrammarEvidence() {
        let exercise = typed("Ivan pije kavu.", points: ["ec03.a-u"], kind: .speak)
        XCTAssertEqual(Blame.results([Attempt(exercise: exercise, right: true)]), [:])
        XCTAssertTrue(analyzer.tested(exercise).isEmpty)
    }

    func testSayingItIsNoGrammarEvidenceEither() {
        let exercise = typed("Ivan pije kavu.", points: ["ec03.a-u"], kind: .say)
        XCTAssertTrue(analyzer.tested(exercise).isEmpty, "the recognizer may smooth over an ending")
        let found = analyzer.findings(for: exercise, typed: "Ivan pije kava", result: nil, known: Self.allPoints)
        XCTAssertEqual(found.map(\.cause), [.speech])
        XCTAssertNil(found.first?.key)
        XCTAssertEqual(Blame.results([Attempt(exercise: exercise, right: false, findings: found)]), [:])
    }

    private func item(_ id: String) throws -> Exercise {
        try XCTUnwrap(Self.chapters.flatMap(\.exercises).first { $0.id == id }, id)
    }

    func testATypedGapIsAboutTheMissingForm() throws {
        let gap = try item("ec16.s4.fill")  // Šaljem ___ poruku. Goran → Goranu
        XCTAssertEqual(gap.hint, "Goran")
        XCTAssertEqual(gap.mode, .type)
        XCTAssertEqual(analyzer.tested(gap), ["point:ec16.whom", "dl"], "not the words around it")
        for (answer, cause) in [("Šaljem Gorana poruku.", Finding.Cause.form), ("Šaljem Gorano poruku.", .form), ("Šaljem Ivanu poruku.", .word)] {
            let result = AnswerChecker.check(answer, accepted: gap.acceptedAnswers, lexicon: analyzer.lexicon)
            XCTAssertFalse(result.accepted, answer)
            let found = analyzer.findings(for: gap, typed: answer, result: result, known: Self.allPoints)
            XCTAssertEqual(found.map(\.cause), [cause], answer)
            if cause == .form { XCTAssertEqual(found.map(\.key), ["dl"], answer) }
        }
        XCTAssertEqual(analyzer.findings(for: gap, typed: nil, result: nil, gaveUp: true, known: Self.allPoints).map(\.key), ["dl"])
    }

    func testCorrectingAMistake() throws {
        let spot = try item("ec16.s4.spot")  // Šaljem Gorana poruku.
        let wrong = "Šaljem Goran poruku"
        let result = AnswerChecker.check(wrong, accepted: spot.acceptedAnswers, lexicon: analyzer.lexicon)
        let found = analyzer.findings(for: spot, typed: wrong, result: result, known: Self.allPoints)
        XCTAssertEqual(found.map(\.cause), [.form], "found, but corrected to another wrong form")
        XCTAssertEqual(found.map(\.key), ["dl"])
        XCTAssertEqual(analyzer.findings(for: spot, typed: nil, result: nil, known: Self.allPoints).map(\.cause), [.overlooked])
        XCTAssertTrue(AnswerChecker.check("Šaljem Goranu poruku", accepted: spot.acceptedAnswers, lexicon: analyzer.lexicon).accepted)

        let fine = spot.withoutMistake
        XCTAssertEqual(fine.tiles ?? [], ["Šaljem", "Goranu", "poruku"])
        XCTAssertEqual(analyzer.tested(fine), ["point:ec16.whom"])
        let seen = analyzer.findings(for: fine, typed: "Šaljem Goranu poruka", result: nil, known: Self.allPoints)
        XCTAssertEqual(seen.map(\.cause), [.unclear], "you saw a mistake that isn't there")
        XCTAssertEqual(seen.map(\.key), ["point:ec16.whom"])
    }

    func testMovedBlameReachesTheOlderPoint() {
        var progress = CourseProgress()
        progress.memory["ec03.a-u"] = FSRS().first(.good, now: day(0))
        let before = progress.memory["ec03.a-u"]!.stability
        let exercise = typed("Imam veliku knjigu.", points: ["ec10.before"], id: "a")
        var summary = LessonSummary()
        summary.attempts = [Attempt(exercise: exercise, right: false, findings: [Finding(key: "acc-fem", cause: .form)])]
        summary.results = Blame.results(summary.attempts)
        progress.finish(summary, now: day(5), calendar: calendar)
        XCTAssertLessThan(progress.memory["ec03.a-u"]!.stability, before)
        XCTAssertNil(progress.memory["ec10.before"])
    }

    // MARK: - Finding and fixing weak spots

    func lesson(_ sentences: [String], right: Bool, kind: ExerciseKind = .translate, on n: Int, cause: Finding.Cause = .form,
                into progress: inout CourseProgress) {
        var summary = LessonSummary()
        summary.attempts = sentences.map { id in
            let exercise = typed("Imam brata.", points: ["ec05.add-a"], kind: kind, id: id)
            return Attempt(exercise: exercise, right: right,
                           findings: right ? [] : [Finding(key: "acc-live", cause: cause, confusedWith: "nom")],
                           tested: ["acc-live", "word:brat"])
        }
        progress.finish(summary, now: day(n), calendar: calendar)
    }

    func testARuleMissedInTwoSentencesMakesAPattern() {
        var progress = CourseProgress()
        lesson(["a", "a"], right: false, on: 0, into: &progress)
        XCTAssertTrue(progress.weakSpots(calendar: calendar).isEmpty, "one sentence isn't a pattern")
        lesson(["b", "c"], right: false, on: 1, into: &progress)
        let spot = progress.weakSpots(calendar: calendar).first
        XCTAssertEqual(spot?.key, "acc-live")
        XCTAssertEqual(spot?.wrong, 4)
        XCTAssertEqual(spot?.confusedWith, "nom")
        XCTAssertEqual(progress.errors(for: "acc-live").map(\.sentence), ["c", "b", "a"])
        XCTAssertNil(progress.spots["word:brat"], "words are only followed after an error")
    }

    func testPatternsOnFileAreFlagged() {
        var progress = CourseProgress()
        lesson(["a", "b"], right: false, on: 0, into: &progress)
        progress.spots["acc-live"]?.weakSince = nil
        progress.flagPatterns(now: day(1), calendar: calendar)
        XCTAssertEqual(progress.weakSpots(calendar: calendar).map(\.key), ["acc-live"])
    }

    func testGivingUpAloneIsNoPattern() {
        var progress = CourseProgress()
        lesson(["a", "b", "c", "d"], right: false, on: 0, cause: .gaveUp, into: &progress)
        XCTAssertTrue(progress.weakSpots(calendar: calendar).isEmpty)
        lesson(["e"], right: false, on: 0, into: &progress)
        XCTAssertEqual(progress.weakSpots(calendar: calendar).first?.gaveUp, 4)
    }

    func testFixingTakesThreeSentencesTwoDaysAndTyping() {
        var progress = CourseProgress()
        lesson(["a", "b", "c"], right: false, on: 0, into: &progress)
        lesson(["d", "e", "f"], right: true, on: 0, into: &progress)
        XCTAssertEqual(progress.weakSpots(calendar: calendar).first?.fix, FixProgress(right: 3, days: 1, needsTyping: false))
        lesson(["d"], right: true, on: 1, into: &progress)
        XCTAssertTrue(progress.weakSpots(calendar: calendar).isEmpty)
        XCTAssertEqual(progress.counter("spotsFixed"), 1)
        lesson(["a"], right: false, on: 2, into: &progress)
        XCTAssertTrue(progress.weakSpots(calendar: calendar).isEmpty, "old errors don't count again")

        var picker = CourseProgress()
        lesson(["a", "b", "c"], right: false, on: 0, into: &picker)
        lesson(["d", "e", "f"], right: true, kind: .pickForm, on: 1, into: &picker)
        lesson(["g"], right: true, kind: .listen, on: 2, into: &picker)
        lesson(["h"], right: true, kind: .pickForm, on: 3, into: &picker)
        XCTAssertEqual(picker.weakSpots(calendar: calendar).first?.fix, FixProgress(right: 3, days: 2, needsTyping: true))
        lesson(["i"], right: false, on: 4, into: &picker)
        XCTAssertEqual(picker.weakSpots(calendar: calendar).first?.fix.right, 0, "a new error starts the count again")
    }

    func testProgressSurvivesSavingAndOldFilesLoad() throws {
        var progress = CourseProgress()
        lesson(["a", "b", "c"], right: false, on: 0, into: &progress)
        let copy = try JSONDecoder().decode(CourseProgress.self, from: JSONEncoder().encode(progress))
        XCTAssertEqual(copy, progress)
        let old = try JSONDecoder().decode(CourseProgress.self, from: Data(#"{"version":2,"xp":5}"#.utf8))
        XCTAssertTrue(old.errorLog.isEmpty && old.spots.isEmpty)
    }

    func testWritingErrorsAreFiled() {
        let known = Self.allPoints
        XCTAssertEqual(analyzer.writingFinding(wrong: "Pijem kava", right: "Pijem kavu", category: "case", known: known).key, "acc-fem")
        XCTAssertEqual(analyzer.writingFinding(wrong: "cekam", right: "čekam", category: "spelling", known: known).key, nil)
        var progress = CourseProgress()
        let found = ["kavu", "vodu", "juhu"].map { Finding(key: "acc-fem", cause: .form, expected: "Pijem \($0)") }
        progress.bookWriting(found, prompt: "w1", now: day(0))
        XCTAssertEqual(progress.weakSpots(calendar: calendar).map(\.key), ["acc-fem"])
    }

    // MARK: - Practice

    /// Someone who has finished every chapter.
    func finished() -> CourseProgress {
        var progress = CourseProgress()
        for chapter in Self.chapters {
            progress.levels[chapter.id] = LessonPlanner.steps(for: chapter).count
            progress.introducedPoints.formUnion(chapter.grammarPoints.map(\.id))
            progress.seenWords.formUnion((chapter.words ?? []).map(\.lemma))
        }
        return progress
    }

    func testEverySkillHasPractice() throws {
        let progress = finished()
        for skill in Skill.all {
            XCTAssertTrue(skill.points.allSatisfy(Self.allPoints.contains), "\(skill.id): unknown point")
            if let contrast = skill.contrast { XCTAssertNotNil(Skill.with(id: contrast), skill.id) }
            for mode in [PracticeMode.type, .choose] {
                let spot = WeakSpot(key: skill.id, wrong: 3, gaveUp: 0, total: 5, errorModes: [mode], confusedWith: nil,
                                    since: day(0), fix: FixProgress(right: 0, days: 0, needsTyping: false))
                let lesson = LessonPlanner.weakSpot(spot, chapters: Self.chapters, progress: progress, analyzer: analyzer, seed: 3)
                let hits = lesson.filter { analyzer.tested($0).contains(skill.id) }
                XCTAssertGreaterThanOrEqual(Set(hits.compactMap(\.sentence)).count, 5, "\(skill.id): too few sentences")
                XCTAssertTrue(hits.contains { $0.mode == .type }, "\(skill.id): nothing to type")
                XCTAssertFalse(lesson.contains { $0.mode == .listen }, skill.id)
                XCTAssertEqual(lesson.map(\.bucket), lesson.map(\.bucket).sorted(), skill.id)
                XCTAssertEqual(Set(lesson.map(\.id)).count, lesson.count, "\(skill.id): repeats an item")
            }
        }
    }

    func testPracticePrefersNewSentences() throws {
        var progress = finished()
        let known = Self.chapters.flatMap(\.exercises).filter { $0.type == .translate && analyzer.tested($0).contains("acc-fem") }.prefix(4)
        var summary = LessonSummary()
        summary.attempts = known.map { Attempt(exercise: $0, right: false, findings: [Finding(key: "acc-fem", cause: .form)]) }
        progress.finish(summary, now: day(0), calendar: calendar)
        let spot = try XCTUnwrap(progress.weakSpots(calendar: calendar).first)
        let lesson = LessonPlanner.weakSpot(spot, chapters: Self.chapters, progress: progress, analyzer: analyzer, seed: 5)
        XCTAssertTrue(Set(lesson.compactMap(\.sentence)).isDisjoint(with: known.compactMap(\.sentence)))
        XCTAssertTrue(lesson.contains { analyzer.tested($0).contains("nom") && !analyzer.tested($0).contains("acc-fem") }, "contrast items")
    }

    /// Flags these skills by getting two sentences wrong on each.
    func weak(_ keys: [String], on n: Int, in progress: inout CourseProgress) {
        var summary = LessonSummary()
        summary.attempts = keys.flatMap { key in
            ["a", "b"].map { id in
                Attempt(exercise: typed("Imam brata.", points: ["ec05.add-a"], id: "\(key)-\(id)"), right: false,
                        findings: [Finding(key: key, cause: .form)])
            }
        }
        progress.finish(summary, now: day(n), calendar: calendar)
    }

    func mixed(_ progress: CourseProgress, on n: Int, seed: UInt64 = 3) -> [Exercise] {
        LessonPlanner.weakSpots(chapters: Self.chapters, progress: progress, analyzer: analyzer, now: day(n), seed: seed,
                                speaking: false, calendar: calendar)
    }

    func testOneSessionCoversAllWeakSpots() {
        var progress = finished()
        let keys = Array(Skill.all.map(\.id).prefix(9))
        weak(keys, on: 0, in: &progress)
        XCTAssertEqual(Set(progress.openSpots(now: day(1), calendar: calendar).map(\.key)), Set(keys))
        for seed in 1...5 as ClosedRange<UInt64> {
            let lesson = mixed(progress, on: 1, seed: seed)
            XCTAssertEqual(lesson.count, LessonPlanner.weakSpotLength)
            for key in keys { XCTAssertTrue(lesson.contains { analyzer.tested($0).contains(key) }, "\(key) is left out") }
            XCTAssertEqual(Set(lesson.compactMap(\.sentence)).count, lesson.count, "repeats a sentence")
            XCTAssertEqual(lesson.map(\.bucket), lesson.map(\.bucket).sorted())
            XCTAssertFalse(lesson.contains { $0.mode == .listen || $0.mode == .speak })
        }
    }

    func testASpotThatOnlyNeedsAnotherDayWaits() {
        var progress = CourseProgress()
        lesson(["a", "b"], right: false, on: 0, into: &progress)
        XCTAssertEqual(progress.neededToday(for: "acc-live", now: day(0), calendar: calendar), 3)
        lesson(["d", "e"], right: true, on: 0, into: &progress)
        XCTAssertEqual(progress.neededToday(for: "acc-live", now: day(0), calendar: calendar), 1)
        lesson(["f"], right: true, on: 0, into: &progress)
        XCTAssertEqual(progress.weakSpots(calendar: calendar).count, 1)
        XCTAssertTrue(progress.openSpots(now: day(0), calendar: calendar).isEmpty, "more on the same day changes nothing")
        XCTAssertEqual(progress.neededToday(for: "acc-live", now: day(1), calendar: calendar), 1, "the next day, one is enough")

        var picker = CourseProgress()
        lesson(["a", "b"], right: false, on: 0, into: &picker)
        lesson(["d", "e", "f"], right: true, kind: .pickForm, on: 0, into: &picker)
        XCTAssertEqual(picker.neededToday(for: "acc-live", now: day(0), calendar: calendar), 1, "it still has to be typed")
    }

    func testMixedPracticeLeavesOutWhatIsDoneForToday() {
        var progress = finished()
        weak(["acc-fem", "acc-live"], on: 0, in: &progress)
        lesson(["d", "e", "f"], right: true, on: 1, into: &progress)
        XCTAssertEqual(progress.openSpots(now: day(1), calendar: calendar).map(\.key), ["acc-fem"])
        let session = mixed(progress, on: 1)
        XCTAssertFalse(session.isEmpty)
        XCTAssertTrue(session.allSatisfy { analyzer.tested($0).contains("acc-fem") })
        XCTAssertTrue(mixed(CourseProgress(), on: 1).isEmpty, "no weak spots, no session")
    }

    func testEveryFormTagBelongsToASkill() {
        for chapter in Self.chapters {
            for (lemma, forms) in chapter.forms ?? [:] where lemma != "biti" {
                for form in forms where !Skill.uncoveredTags.contains(form[1]) {
                    XCTAssertNotNil(Skill.id(tags: form[1], lemma: lemma), "\(chapter.id) \(lemma): \(form[1])")
                }
            }
        }
    }
}
