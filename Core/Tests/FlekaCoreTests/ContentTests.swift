import Foundation
import XCTest
@testable import FlekaCore

/// Checks every shipped chapter file, and the lesson planner built on them.
final class ContentTests: XCTestCase {
    static let chaptersURL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().appendingPathComponent("content/chapters")

    static func loadChapters() throws -> [Chapter] {
        let files = try FileManager.default.contentsOfDirectory(at: chaptersURL, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
        XCTAssertFalse(files.isEmpty, "no chapter files at \(chaptersURL.path)")
        return try files.map { try JSONDecoder().decode(Chapter.self, from: Data(contentsOf: $0)).withSpokenItems() }
            .sorted { $0.number < $1.number }
    }

    func loadChapters() throws -> [Chapter] { try Self.loadChapters() }

    func testEveryExerciseIsConsistent() throws {
        for chapter in try loadChapters() {
            let pointIDs = Set(chapter.grammarPoints.map(\.id))
            let lexicon = chapter.lexicon
            XCTAssertEqual(Set(chapter.exercises.map(\.id)).count, chapter.exercises.count, "\(chapter.id): duplicate ids")
            for exercise in chapter.exercises {
                let label = "\(exercise.id)"
                XCTAssertNotNil(exercise.type, "\(label): unknown kind")
                let sentence = try XCTUnwrap(chapter.sentence(exercise.sentence), "\(label): missing sentence")
                let points = exercise.points ?? []
                XCTAssertFalse(points.isEmpty, "\(label): no grammar point")
                XCTAssertTrue(points.allSatisfy(pointIDs.contains), "\(label): unknown grammar point")
                switch exercise.type {
                case .pickForm?, .chips?:
                    let answer = try XCTUnwrap(exercise.answer, label)
                    let options = exercise.options ?? []
                    XCTAssertTrue(options.contains(answer), "\(label): answer not among options")
                    XCTAssertEqual(Set(options).count, options.count, "\(label): duplicate options")
                    XCTAssertEqual(Blank.fill(exercise.prompt ?? "", with: answer).sentence, sentence.hr, label)
                case .fill?:
                    let answer = try XCTUnwrap(exercise.answer, label)
                    let prompt = try XCTUnwrap(exercise.prompt, label)
                    XCTAssertEqual(Blank.fill(prompt, with: answer).sentence, sentence.hr, label)
                    XCTAssertEqual(exercise.acceptedAnswers.first, sentence.hr, "\(label): the sentence itself comes first")
                    XCTAssertFalse((exercise.en ?? "").isEmpty, "\(label): without the English, more than one word fits")
                    XCTAssertNotEqual(exercise.hint, "", label)
                case .pickSentence?:
                    let options = exercise.options ?? []
                    XCTAssertEqual(exercise.answer, sentence.hr, label)
                    XCTAssertEqual(exercise.en, sentence.en, label)
                    XCTAssertTrue(options.contains(sentence.hr), label)
                    XCTAssertGreaterThanOrEqual(options.count, 3, label)
                    XCTAssertEqual(Set(options).count, options.count, "\(label): duplicate options")
                    let typed = try XCTUnwrap(chapter.exercises.first { $0.id == "\(sentence.id).translate" }, label)
                    for wrong in options where wrong != sentence.hr {
                        XCTAssertFalse(AnswerChecker.check(wrong, accepted: typed.acceptedAnswers, lexicon: lexicon).accepted, "\(label): \(wrong) would count if you typed it")
                    }
                case .meaning?, .heard?:
                    if exercise.type == .heard {
                        XCTAssertTrue((2...7).contains(Normalizer.tokens(sentence.hr).count), "\(label): too short or too long to catch")
                    }
                    let options = exercise.options ?? []
                    XCTAssertEqual(exercise.answer, sentence.en, "\(label): the answer is the sentence's meaning")
                    XCTAssertTrue(options.contains(sentence.en), label)
                    XCTAssertGreaterThanOrEqual(options.count, 2, label)
                    XCTAssertEqual(Set(options).count, options.count, "\(label): duplicate options")
                case .picture?:
                    let options = exercise.options ?? []
                    XCTAssertTrue(options.contains(try XCTUnwrap(exercise.answer, label)), "\(label): answer not among the pictures")
                    XCTAssertEqual(Set(options).count, 4, "\(label): four different pictures")
                case .ask?:
                    let options = exercise.options ?? []
                    XCTAssertTrue(options.contains(try XCTUnwrap(exercise.answer, label)), "\(label): answer not among options")
                    XCTAssertGreaterThanOrEqual(options.count, 2, label)
                    XCTAssertFalse((exercise.en ?? "").isEmpty, "\(label): no question")
                case .spot?:
                    let wrong = try XCTUnwrap(exercise.answer, label)
                    let shown = Normalizer.displayTokens(exercise.prompt ?? "")
                    let right = Normalizer.displayTokens(sentence.hr)
                    XCTAssertEqual(shown.count, right.count, "\(label): one word is swapped")
                    let differing = zip(shown, right).filter { $0.0 != $0.1 }
                    XCTAssertEqual(differing.count, 1, "\(label): exactly one wrong word")
                    XCTAssertEqual(differing.first?.0, wrong, "\(label): the wrong word is the answer")
                    XCTAssertEqual(shown.filter { $0 == wrong }.count, 1, "\(label): the wrong word appears once")
                    XCTAssertEqual(exercise.tiles ?? [], shown, label)
                    XCTAssertEqual(exercise.acceptedAnswers.first, sentence.hr, label)
                    let fine = exercise.withoutMistake
                    XCTAssertEqual(fine.type, .spot)
                    XCTAssertEqual(fine.id, exercise.id)
                    XCTAssertNil(fine.answer, "\(label): there's nothing to find")
                    XCTAssertEqual(fine.tiles ?? [], right, label)
                case .build?, .hear?:
                    var tiles = exercise.tiles ?? []
                    for word in Normalizer.displayTokens(sentence.hr) {
                        let index = try XCTUnwrap(tiles.firstIndex(of: word), "\(label): no tile for \(word)")
                        tiles.remove(at: index)
                    }
                    fallthrough
                default:
                    let result = AnswerChecker.check(sentence.hr, accepted: exercise.acceptedAnswers, lexicon: lexicon)
                    XCTAssertTrue(result.accepted, "\(label): the sentence itself is not accepted")
                }
            }
        }
    }

    /// What you type is mostly an ending, so a wrong one must never pass as a typo: not the mistake an item shows, not the form it
    /// starts from, and not another vowel at the end.
    func testWrongEndingsNeverPassAsTypos() throws {
        let chapters = try loadChapters()
        for (number, chapter) in chapters.enumerated() {
            let lexicon = FormLexicon(chapters: Array(chapters[...number]))  // what a lesson of this chapter knows
            var accepted: [String: [String]] = [:]
            for exercise in chapter.exercises where exercise.type == .translate { accepted[exercise.sentence ?? ""] = exercise.acceptedAnswers }
            for exercise in chapter.exercises {
                guard let answers = accepted[exercise.sentence ?? ""], let sentence = answers.first else { continue }
                func passes(_ typed: String) -> Bool {
                    // Missing hooks are forgiven.
                    if answers.contains(where: { Normalizer.folded($0) == Normalizer.folded(typed) }) { return false }
                    return AnswerChecker.check(typed, accepted: answers, lexicon: lexicon).accepted
                }
                switch exercise.type {
                case .spot?:
                    XCTAssertFalse(passes(exercise.prompt ?? ""), "\(exercise.id): the mistake passes")
                case .fill?:
                    if let hint = exercise.hint {
                        let typed = Blank.fill(exercise.prompt ?? "", with: hint).sentence
                        XCTAssertFalse(passes(typed), "\(exercise.id): the hint passes")
                    }
                case .translate?:
                    let words = Normalizer.displayTokens(sentence)
                    for (index, word) in words.enumerated() {
                        guard let last = word.last, "aeiou".contains(last) else { continue }
                        for vowel in "aeiou" where vowel != last {
                            var typed = words
                            typed[index] = String(word.dropLast()) + String(vowel)
                            XCTAssertFalse(passes(typed.joined(separator: " ")), "\(exercise.id): \(typed[index]) passes for \(word)")
                        }
                    }
                default: break
                }
            }
        }
    }

    func testNounsHaveAGenderAndChaptersHaveWritingTasks() throws {
        for chapter in try loadChapters() {
            for word in chapter.words ?? [] {
                if let g = word.g { XCTAssertTrue(["f", "m", "n"].contains(g), "\(chapter.id) \(word.form): gender \(g)") }
            }
            let tasks = chapter.writing ?? []
            XCTAssertFalse(tasks.isEmpty, "\(chapter.id): no writing task")
            for task in tasks {
                XCTAssertFalse(task.example.isEmpty, "\(task.id): no example answer")
                XCTAssertTrue((task.points ?? []).allSatisfy(Set(chapter.grammarPoints.map(\.id)).contains), "\(task.id): unknown point")
            }
        }
        let chapters = try loadChapters()
        var progress = CourseProgress()
        progress.levels["ec10"] = 1
        XCTAssertGreaterThan(LessonPlanner.sortingWords(chapters: chapters, progress: progress, seed: 1).count, 20)
        XCTAssertGreaterThan(LessonPlanner.speedRound(chapters: chapters, progress: progress, seed: 1).count, 20)
        XCTAssertFalse(LessonPlanner.practice(.listening, chapters: chapters, progress: progress, seed: 1).isEmpty)
    }

    func testEveryWordHasAMeaningAndEveryPointIsTaught() throws {
        let chapters = try loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        for chapter in chapters {
            let texts = chapter.sentences.map { ($0.id, $0.hr, $0.senses) } + (chapter.story?.lines ?? []).map { ($0.id, $0.hr, $0.senses) }
            for (id, text, senses) in texts {
                let tokens = Normalizer.displayTokens(text)
                for (token, word) in zip(tokens, vocabulary.lookup(tokens, senses: senses)) {
                    XCTAssertNotNil(word, "\(id): no meaning for \(token)")
                    if let sense = senses?[token.lowercased()] { XCTAssertEqual(word?.form, sense, "\(id): no entry for \(sense)") }
                }
            }
            for point in chapter.grammarPoints {
                let cards = try XCTUnwrap(point.teach, "\(point.id): no teaching cards")
                XCTAssertTrue((1...4).contains(cards.count), "\(point.id): 1 to 4 teaching cards")
                XCTAssertFalse((point.goal ?? "").isEmpty, "\(point.id): no goal")
                XCTAssertNotNil(point.rule, "\(point.id): no one-line rule")
                XCTAssertTrue(cards.contains { $0.question != nil }, "\(point.id): no check question")
                for card in cards {
                    XCTAssertFalse(card.text.isEmpty, "\(point.id): empty card")
                    for id in card.examples ?? [] {
                        XCTAssertNotNil(chapter.sentence(id), "\(point.id): example \(id) missing")
                    }
                    // Every card goes into detail: Easy Croatian explains more than the rule, and so should Fleka.
                    XCTAssertFalse((card.more ?? []).isEmpty, "\(point.id): a card without details")
                    for part in card.more ?? [] {
                        XCTAssertFalse(part.title.isEmpty, "\(point.id): a detail without a heading")
                        XCTAssertTrue(part.text != nil || part.table != nil, "\(point.id): nothing under '\(part.title)'")
                    }
                    if let question = card.question {
                        XCTAssertTrue(question.options.contains(question.answer), "\(point.id): answer not among options")
                        XCTAssertEqual(Set(question.options).count, question.options.count, "\(point.id): duplicate options")
                    }
                }
            }
        }
    }

    /// Nobody should learn that it's always the first one.
    func testQuickChecksDoNotGiveTheAnswerAway() throws {
        for chapter in try loadChapters() {
            let questions = chapter.grammarPoints.flatMap { $0.teach ?? [] }.compactMap(\.question)
            let first = questions.filter { $0.options.first == $0.answer }.count
            XCTAssertLessThanOrEqual(abs(2 * first - questions.count), 3, "\(chapter.id): first in \(first) of \(questions.count)")
        }
    }

    /// What a tap exercise offers as wrong stays wrong when you type it, with or without hooks, and when it's a tile.
    func testMistakesTheLessonsWarnOfAreNeverTypos() throws {
        let chapters = try loadChapters()
        let lexicon = FormLexicon(chapters: chapters)
        func check(_ text: String, _ item: Exercise) {
            let result = AnswerChecker.check(text, accepted: item.acceptedAnswers, lexicon: lexicon)
            let isTypo = result.flags.contains { if case .typo = $0 { return true } else { return false } }
            XCTAssertFalse(isTypo, "\(item.id): '\(text)' passes as a typo")
        }
        for chapter in chapters {
            var written: [String: Exercise] = [:]
            for item in chapter.exercises where item.type == .translate { written[item.sentence ?? ""] = item }
            for exercise in chapter.exercises {
                guard let id = exercise.sentence, let item = written[id] else { continue }
                switch exercise.type {
                case .pickForm?, .chips?:
                    for option in exercise.options ?? [] where option != exercise.answer {
                        let wrong = Blank.fill(exercise.prompt ?? "", with: option).sentence
                        check(wrong, item)
                        check(Normalizer.folded(wrong), item)
                    }
                case .build?:
                    let words = Normalizer.displayTokens(chapter.sentence(id)?.hr ?? "")
                    for tile in exercise.tiles ?? [] where !words.contains(tile) {
                        for (index, word) in words.enumerated() where word.count >= AnswerChecker.minTypoLength && abs(word.count - tile.count) < 2 {
                            var built = words
                            built[index] = tile
                            check(built.joined(separator: " "), exercise)
                        }
                    }
                default: continue
                }
            }
        }
    }

    func testStoryTasksCanBeSolved() throws {
        for chapter in try loadChapters() {
            guard let story = chapter.story else { continue }  // the first chapter has none
            let gaps = try XCTUnwrap(story.gaps, chapter.id)
            let order = try XCTUnwrap(story.order, chapter.id)
            for sentence in gaps.sentences { XCTAssertTrue(gaps.bank.contains(sentence.answer), chapter.id) }
            XCTAssertGreaterThan(gaps.bank.count, gaps.sentences.count)
            XCTAssertEqual(order.shown.sorted(), order.events.sorted(), chapter.id)
            XCTAssertNotEqual(order.shown, order.events, chapter.id)
            for line in story.lines {
                XCTAssertLessThanOrEqual([line.ask != nil, line.tap != nil, line.build != nil, line.ending != nil].filter { $0 }.count, 1, line.id)
                if line.listen == true { XCTAssertNotNil(line.ask, line.id) }
                if let tap = line.tap {
                    XCTAssertTrue(line.hr.split { !$0.isLetter }.map(String.init).contains(tap.answer), line.id)
                }
                if let build = line.build {
                    for answer in build.accept {
                        let words = answer.split(separator: " ").map(String.init)
                        XCTAssertTrue(words.allSatisfy(build.tiles.contains), line.id)
                        XCTAssertTrue(build.accepts(words), line.id)
                    }
                }
                if let ending = line.ending {
                    XCTAssertTrue(line.hr.hasSuffix(ending.answer), line.id)
                    XCTAssertTrue(ending.options.contains(ending.answer), line.id)
                }
            }
            XCTAssertEqual(story.steps, story.lines.count + 2)
        }
    }

    func testLessonsTeachOnePointAtATimeAndOnlyKnownWordsForWriting() throws {
        let chapters = try loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        for chapter in chapters {
            let steps = LessonPlanner.steps(for: chapter)
            for (index, step) in steps.enumerated() {
                // Reviews draw on earlier chapters: see CurriculumTests.
                if case .review = step { continue }
                // Set phrases are learned whole: see ProgressTests.
                if case .phrases = step { continue }
                let lesson = LessonPlanner.lesson(chapter: chapter, step: index, seed: 42, vocabulary: vocabulary)
                if step.isOptional {
                    XCTAssertTrue(lesson.isEmpty)
                    continue
                }
                XCTAssertGreaterThanOrEqual(lesson.count, 6, "\(chapter.id) step \(index) is too short")
                XCTAssertEqual(lesson, LessonPlanner.lesson(chapter: chapter, step: index, seed: 42, vocabulary: vocabulary))
                if case let .learn(point) = step {
                    let taught = try XCTUnwrap(chapter.grammarPoints.firstIndex(of: point))
                    let allowed = Set(chapter.grammarPoints.prefix(taught + 1).map(\.id))
                    XCTAssertTrue(lesson.allSatisfy { Set($0.points ?? []).isSubset(of: allowed) }, "\(point.id): a later point leaked in")
                    XCTAssertTrue(lesson.contains { ($0.points ?? []).contains(point.id) })
                    XCTAssertLessThanOrEqual(lesson.filter { $0.stage == 3 }.count, 1, "one sentence said aloud, once you know it")
                    XCTAssertTrue(lesson.contains { $0.bucket == 0 }, "\(point.id): no comprehension item")
                }
                // Starting from zero words, every writing item uses only words met earlier in the lesson.
                var met: Set<String> = []
                for exercise in lesson {
                    if exercise.stage > 1 {
                        let missing = Set(vocabulary.lemmas(of: exercise)).subtracting(met)
                        XCTAssertTrue(missing.isEmpty, "\(exercise.id) asks for unseen words \(missing)")
                    }
                    met.formUnion(vocabulary.lemmas(of: exercise))
                }
            }
        }
    }

    func testWordsAreMatchedBeforeYouWriteThem() throws {
        let chapters = try loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        let chapter = try XCTUnwrap(chapters.first { $0.number == 3 })
        let lesson = LessonPlanner.lesson(chapter: chapter, step: 0, seed: 3, vocabulary: vocabulary)
        let match = try XCTUnwrap(lesson.first { $0.type == .match })
        let written = try XCTUnwrap(lesson.firstIndex { $0.phase > 0 })
        XCTAssertLessThan(try XCTUnwrap(lesson.firstIndex(of: match)), written)
        let pairs = try XCTUnwrap(match.pairs)
        XCTAssertTrue((4...5).contains(pairs.count))
        XCTAssertEqual(Set(pairs.map { $0[1] }).count, pairs.count, "meanings are unique")
        XCTAssertFalse(pairs.contains { $0[1] == "a name" })
    }

    func testPairsAreShortAndClear() throws {
        let chapters = try loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        for chapter in chapters {
            for index in LessonPlanner.steps(for: chapter).indices {
                for seed in 1...4 as ClosedRange<UInt64> {
                    let lesson = LessonPlanner.lesson(chapter: chapter, step: index, seed: seed, earlier: chapters.filter { $0.number < chapter.number },
                                                      vocabulary: vocabulary)
                    for pair in lesson.compactMap(\.pairs).flatMap({ $0 }) {
                        XCTAssertLessThanOrEqual(pair[1].count, 24, "\(chapter.id): \(pair)")
                        XCTAssertFalse(pair[1].contains("(") || pair[1].contains(";"), "\(chapter.id): \(pair)")
                        XCTAssertFalse(LessonPlanner.unpaired.contains(pair[0]), "\(chapter.id): \(pair)")
                    }
                }
            }
        }
        // Word hints have to fit on the screen too.
        for word in chapters.flatMap({ $0.words ?? [] }) {
            XCTAssertLessThanOrEqual(word.en.count, 30, "\(word.form): \(word.en)")
            XCTAssertFalse(word.brief.isEmpty)
        }
    }

    func testReviewDrawsOnlyDuePoints() throws {
        let chapters = try loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        let everything = Learner(words: Set(chapters.flatMap { $0.words ?? [] }.map(\.lemma)),
                                 points: Set(chapters.flatMap(\.grammarPoints).map(\.id)))
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let past = now.addingTimeInterval(-86_400), future = now.addingTimeInterval(86_400 * 5)
        let due = chapters[2].grammarPoints[0].id, later = chapters[2].grammarPoints[1].id
        let memory = [
            due: MemoryState(stability: 1, difficulty: 5, lastReview: past, due: past, reps: 1, lapses: 0),
            later: MemoryState(stability: 5, difficulty: 5, lastReview: past, due: future, reps: 1, lapses: 0),
        ]
        XCTAssertEqual(LessonPlanner.duePoints(chapters: chapters, memory: memory, now: now), [due])
        let review = LessonPlanner.review(chapters: chapters, memory: memory, now: now, seed: 1, learner: everything, vocabulary: vocabulary)
        XCTAssertFalse(review.isEmpty)
        XCTAssertTrue(review.allSatisfy { ($0.points ?? []).contains(due) })
        XCTAssertTrue(LessonPlanner.review(chapters: chapters, memory: [:], now: now, seed: 1, learner: everything, vocabulary: vocabulary).isEmpty)
    }

    func testEarlierMistakesComeBackInTheReview() throws {
        let chapters = Array(try loadChapters().prefix(12))
        let vocabulary = Vocabulary(chapters: chapters)
        let points = chapters.flatMap(\.grammarPoints).map(\.id)
        let everything = Learner(words: Set(chapters.flatMap { $0.words ?? [] }.map(\.lemma)), points: Set(points))
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let past = now.addingTimeInterval(-86_400 * 3)
        let exercises = chapters[1].exercises
        // Of every kind, a wrong meaning and a sentence said aloud among them.
        let missed = try [ExerciseKind.meaning, .pickForm, .translate, .say].map { kind in
            try XCTUnwrap(chapters[1].withSpokenItems().exercises.first { $0.type == kind })
        }
        for count in [1, 2, 4, 8, 11] {
            let due = points.suffix(count)
            let memory = Dictionary(uniqueKeysWithValues: due.map {
                ($0, MemoryState(stability: 1, difficulty: 5, lastReview: past, due: past, reps: 1, lapses: 0))
            })
            for seed in UInt64(1)...5 {
                func review(_ mistakes: [Exercise]) -> [Exercise] {
                    LessonPlanner.review(chapters: chapters, memory: memory, mistakes: mistakes, now: now, seed: seed, learner: everything,
                                         vocabulary: vocabulary)
                }
                let plain = review([]), mixed = review(missed)
                XCTAssertEqual(mixed.count, plain.count, "a review stays as long as it was")
                XCTAssertTrue(Set(mixed.map(\.id)).isSuperset(of: missed.map(\.id)), "all four come back with \(count) due")
                let asked = Set(mixed.filter { exercise in !missed.contains { $0.id == exercise.id } }.compactMap { $0.points?.first })
                XCTAssertGreaterThanOrEqual(asked.intersection(due).count, min(count, LessonPlanner.reviewRules), "every due rule keeps its item")
                XCTAssertGreaterThanOrEqual(mixed.filter { $0.bucket >= 3 }.count, plain.filter { $0.bucket >= 3 }.count - 1, "as much to write and say")
            }
        }
        XCTAssertTrue(LessonPlanner.review(chapters: chapters, memory: [:], mistakes: missed, now: now, seed: 1, learner: everything,
                                           vocabulary: vocabulary).isEmpty, "no review without a due rule")

        // Only from earlier days: the two latest and the two that have waited longest.
        var progress = CourseProgress()
        progress.introducedPoints = Set(points)
        let ids = exercises.filter { $0.type != nil && $0.stage < 3 && $0.mode != .listen }.prefix(8).map(\.id)
        for (index, id) in ids.enumerated() { progress.mistakes[id] = now.addingTimeInterval(-86_400 * Double(index)) }
        let back = LessonPlanner.earlierMistakes(chapters: chapters, progress: progress, now: now)
        XCTAssertEqual(back.map(\.id), [ids[1], ids[2], ids[6], ids[7]])
        progress.introducedPoints = []
        XCTAssertTrue(LessonPlanner.earlierMistakes(chapters: chapters, progress: progress, now: now).isEmpty, "nothing you haven't been taught")
    }
}
