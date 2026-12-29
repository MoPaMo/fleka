import Foundation
import XCTest
@testable import FlekaCore

final class MoreGameTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func learner(at number: Int, steps: Int, in chapters: [Chapter], _ vocabulary: Vocabulary) -> CourseProgress {
        var progress = CourseProgress()
        progress.markDone(before: number, in: chapters, now: now)
        guard let chapter = chapters.first(where: { $0.number == number }) else { return progress }
        for step in 0..<steps {
            let lesson = LessonPlanner.lesson(chapter: chapter, step: step, seed: 7, learner: Learner(progress, now: now),
                                              earlier: chapters.filter { $0.number < number }, vocabulary: vocabulary, speaking: true)
            progress.introducedPoints.formUnion(lesson.flatMap { $0.points ?? [] })
            progress.seenWords.formUnion(lesson.flatMap(vocabulary.lemmas))
        }
        progress.levels[chapter.id] = steps
        return progress
    }

    /// Every chat only uses words the course has by its chapter.
    func testChatsKeepToTheWordsOfTheirChapter() throws {
        let chapters = try ContentTests.loadChapters()
        for chat in TextChat.all {
            let known = chapters.filter { $0.number <= chat.chapter }.flatMap { $0.words ?? [] }
            let vocabulary = Vocabulary(chapters: chapters.filter { $0.number <= chat.chapter })
            XCTAssertEqual(chat.turns.count * 2, MiniGame.chatLength)
            // The mistakes are mistakes on purpose.
            for text in chat.turns.flatMap({ [$0.message, $0.reply] }) {
                let tokens = Normalizer.displayTokens(text)
                let unknown = zip(tokens, vocabulary.lookup(tokens)).filter { $0.1 == nil }.map(\.0)
                XCTAssertEqual(unknown, [], "chapter \(chat.chapter), \(text)")
            }
            XCTAssertFalse(known.isEmpty)
            for turn in chat.turns {
                XCTAssertEqual(Set([turn.reply] + turn.wrong).count, 3, turn.message)
            }
        }
    }

    /// Wherever one of the new games stands by the path, and on every level, there's enough to play it.
    func testEveryNewPathGameCanBePlayed() throws {
        let chapters = try ContentTests.loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        var offered: Set<MiniGame> = []
        for chapter in chapters {
            let count = LessonPlanner.steps(for: chapter).count
            for step in 0..<count {
                guard let cast = Cast.beside(chapter: chapter.number, step: step, of: count) else { continue }
                let game = cast.game(inChapter: chapter.number, listening: true)
                offered.insert(game)
                let progress = learner(at: chapter.number, steps: step, in: chapters, vocabulary)
                let label = "\(chapter.id)-\(step)"
                for seed in UInt64(1)...3 {
                    switch game {
                    case .chat:
                        XCTAssertEqual(LessonPlanner.chatRound(vocabulary: vocabulary, progress: progress, seed: seed).count,
                                       MiniGame.chatLength, label)
                    case .odd:
                        let rounds = LessonPlanner.oddRounds(chapters: chapters, chapter: chapter.id, progress: progress, seed: seed)
                        XCTAssertGreaterThanOrEqual(rounds.count, game.level(3).goal, label)
                        for round in rounds {
                            XCTAssertEqual(Set(round.words.map(\.lemma)).count, 4, label)
                            let kind = round.words[(round.odd + 1) % 4].kind
                            XCTAssertNotEqual(round.words[round.odd].kind, kind, label)
                            XCTAssertEqual(round.words.filter { $0.kind == kind }.count, 3, label)
                        }
                    case .cases:
                        let cards = LessonPlanner.caseCards(chapters: chapters, chapter: chapter.id, progress: progress, seed: seed)
                        XCTAssertGreaterThanOrEqual(cards.count, game.level(3).goal, label)
                        XCTAssertGreaterThanOrEqual(Set(cards.map(\.form)).count, 6, "\(label): \(Set(cards.map(\.form)))")
                    case .table:
                        let tables = LessonPlanner.formTables(chapters: chapters, chapter: chapter.id, progress: progress, seed: seed)
                        XCTAssertGreaterThanOrEqual(tables.count, 3, label)
                        XCTAssertTrue(tables.allSatisfy { $0.rows.count >= 3 }, label)
                    case .lives:
                        let items = LessonPlanner.speedRound(chapters: chapters, chapter: chapter.id, progress: progress,
                                                             vocabulary: vocabulary, seed: seed)
                        XCTAssertGreaterThanOrEqual(items.count, game.level(3).goal, label)
                    case .crossword:
                        for number in 1...3 {
                            let goal = game.level(number).goal
                            let puzzle = try XCTUnwrap(LessonPlanner.crossword(chapters: chapters, chapter: chapter.id, progress: progress,
                                                                               vocabulary: vocabulary, count: goal, seed: seed), label)
                            check(puzzle, words: goal, label: label)
                        }
                    case .spell, .bubbles:
                        let words = LessonPlanner.spellWords(chapters: chapters, chapter: chapter.id, progress: progress, seed: seed)
                        let usable = game == .bubbles ? words.filter { $0.pieces.count > 1 } : words
                        XCTAssertGreaterThanOrEqual(usable.count, MiniGame.fewestWords, label)
                        for word in usable {
                            XCTAssertEqual(word.pieces.joined(), word.answer)
                            XCTAssertEqual(word.grid(seed: seed).count, 9, word.answer)
                            XCTAssertTrue(word.answer.allSatisfy(word.grid(seed: seed).contains), word.answer)
                        }
                    default: break
                    }
                }
            }
        }
        XCTAssertEqual(offered, Set(MiniGame.allCases))
    }

    private func check(_ puzzle: Crossword, words: Int, label: String) {
        XCTAssertEqual(puzzle.entries.count, words, label)
        XCTAssertLessThanOrEqual(puzzle.columns, 9, label)
        XCTAssertLessThanOrEqual(puzzle.rows, 9, label)
        var letters: [Crossword.Cell: Character] = [:]
        for entry in puzzle.entries {
            XCTAssertEqual(entry.cells.count, entry.answer.count, label)
            XCTAssertTrue(entry.clue.contains("____"), label)
            for (cell, letter) in zip(entry.cells, entry.answer) {
                XCTAssertTrue(letters[cell] == nil || letters[cell] == letter, "\(label): \(entry.answer) doesn't cross right")
                letters[cell] = letter
            }
            XCTAssertTrue(puzzle.entries.contains { $0.id != entry.id && !Set($0.cells).isDisjoint(with: entry.cells) },
                          "\(label): \(entry.answer) stands alone")
        }
        // Every run of letters in the grid is one of the words.
        for across in [true, false] {
            for line in 0..<(across ? puzzle.rows : puzzle.columns) {
                var run: [Crossword.Cell] = []
                for place in 0...(across ? puzzle.columns : puzzle.rows) {
                    let cell = Crossword.Cell(row: across ? line : place, column: across ? place : line)
                    if letters[cell] != nil {
                        run.append(cell)
                    } else {
                        if run.count > 1 { XCTAssertTrue(puzzle.entries.contains { $0.cells == run }, "\(label): letters that are no word") }
                        run = []
                    }
                }
            }
        }
    }

    func testWordsBreakIntoPieces() {
        func pieces(_ answer: String) -> [String] { SpellWord(answer: answer, prompt: "", picture: nil).pieces }
        XCTAssertEqual(pieces("spavam"), ["sp", "av", "am"])
        XCTAssertEqual(pieces("pitam"), ["pi", "tam"])
        XCTAssertEqual(pieces("ljubav"), ["lju", "bav"])
        XCTAssertEqual(pieces("konj"), ["ko", "nj"])
    }

    /// Far into the course every case takes part.
    func testAllCasesOnceTaught() throws {
        let chapters = try ContentTests.loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        let early = learner(at: 4, steps: 0, in: chapters, vocabulary)
        XCTAssertEqual(GrammarCase.taught(early), [.nominative, .accusative])
        XCTAssertEqual(Set(LessonPlanner.caseCards(chapters: chapters, progress: early, seed: 1).map(\.answer)), [.nominative, .accusative])
        let late = learner(at: 25, steps: 0, in: chapters, vocabulary)
        XCTAssertEqual(GrammarCase.taught(late), GrammarCase.allCases)
        XCTAssertEqual(Set(LessonPlanner.caseCards(chapters: chapters, progress: late, seed: 1).map(\.answer)), Set(GrammarCase.allCases))
        let coffee = LessonPlanner.formTables(chapters: chapters, progress: late, seed: 1).first { $0.lemma == "kava" }
        XCTAssertEqual(coffee?.rows.map(\.form), ["kava", "kavu", "kave", "kavi"])
    }
}
