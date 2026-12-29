import Foundation
import XCTest
@testable import FlekaCore

final class MiniGameTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    /// Everything before a chapter is done, and `steps` of its own.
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

    // MARK: Levels and stars

    func testXPComesInThirds() {
        let level = MiniGame.pairs.level(3)
        XCTAssertEqual([0, 1, 9, 10, 19, 20, 29, 30].map(level.xp), [0, 1, 1, 3, 3, 6, 6, 10])
        // More than the goal brings no more XP.
        XCTAssertEqual(MiniGame.speed.level(1).xp(for: 40), 5)
        for game in MiniGame.allCases {
            let levels = (1...3).map(game.level)
            XCTAssertEqual(levels.map(\.number), [1, 2, 3])
            XCTAssertEqual(levels.map(\.goal), levels.map(\.goal).sorted(), game.title)
            XCTAssertTrue(levels.allSatisfy { $0.xp(for: $0.goal) <= 10 }, "\(game.title): a game never beats a lesson")
        }
        XCTAssertEqual(MiniGame.sort.level(3).goal, MiniGame.sortLength)
    }

    func testStarsAreKeptPerPlace() {
        var progress = CourseProgress()
        XCTAssertFalse(progress.hasPlayed(.pairs))
        // Not enough for the star, but the round counts.
        XCTAssertFalse(progress.finish(.pairs, level: MiniGame.pairs.level(1), at: "ec10-2", score: 19, now: now))
        XCTAssertEqual(progress.stars("ec10-2"), 0)
        XCTAssertTrue(progress.hasPlayed(.pairs))
        XCTAssertEqual(progress.xp, 3)
        XCTAssertEqual(progress.streak, 1)

        XCTAssertTrue(progress.finish(.pairs, level: MiniGame.pairs.level(1), at: "ec10-2", score: 20, now: now))
        XCTAssertEqual(progress.nextLevel("ec10-2"), 2)
        // The same level again is no second star, and never takes one away.
        XCTAssertFalse(progress.finish(.pairs, level: MiniGame.pairs.level(1), at: "ec10-2", score: 20, now: now))
        XCTAssertTrue(progress.finish(.pairs, level: MiniGame.pairs.level(3), at: "pairs", score: 30, now: now))
        XCTAssertFalse(progress.finish(.pairs, level: MiniGame.pairs.level(2), at: "pairs", score: 25, now: now))
        XCTAssertEqual(progress.stars("pairs"), 3)
        XCTAssertEqual(progress.nextLevel("pairs"), 3)
        XCTAssertEqual(progress.allStars, 4)
        XCTAssertEqual(progress.claimAchievements().map(\.id), ["stars.1"])
    }

    func testStarsSurviveSaving() throws {
        var progress = CourseProgress()
        progress.finish(.ear, level: MiniGame.ear.level(2), at: "ec11-6", score: 14, now: now)
        let saved = try JSONDecoder().decode(CourseProgress.self, from: JSONEncoder().encode(progress))
        XCTAssertEqual(saved.stars("ec11-6"), 2)
    }

    // MARK: Who plays what

    func testEveryCharacterOffersAGameThatFits() throws {
        for chapter in try ContentTests.loadChapters() {
            let count = LessonPlanner.steps(for: chapter).count
            let hosts = (0..<count).compactMap { Cast.beside(chapter: chapter.number, step: $0, of: count) }
            XCTAssertEqual(hosts.count, count > 7 ? 2 : 1, chapter.id)
            let games = hosts.map { $0.game(inChapter: chapter.number, listening: true) }
            if chapter.number >= MiniGame.genderChapter {
                XCTAssertEqual(Set(games).count, games.count, "\(chapter.id): the same game twice")
            } else {
                XCTAssertFalse(games.contains(.sort), "\(chapter.id): gender comes later")
            }
            XCTAssertFalse(hosts.contains { $0.game(inChapter: chapter.number, listening: false) == .ear }, chapter.id)
            if chapter.number == 1 { XCTAssertFalse(games.contains(.sprint), "the alphabet has too little to build") }
        }
        XCTAssertEqual(Set(MiniGame.allCases.map(\.host)).count, MiniGame.allCases.count)
        XCTAssertTrue(MiniGame.allCases.allSatisfy { $0.host.favourite == $0 })
    }

    // MARK: The clock

    func testTheClockWaitsWhileItIsPaused() {
        var clock = Countdown(seconds: 60, from: now)
        XCTAssertEqual(clock.left(at: now.addingTimeInterval(20)), 40)
        clock.pause(at: now.addingTimeInterval(20))
        clock.pause(at: now.addingTimeInterval(25))
        XCTAssertEqual(clock.left(at: now.addingTimeInterval(500)), 40)
        clock.resume(at: now.addingTimeInterval(500))
        clock.resume(at: now.addingTimeInterval(505))
        XCTAssertEqual(clock.left(at: now.addingTimeInterval(510)), 30)
        XCTAssertEqual(clock.left(at: now.addingTimeInterval(999)), 0)
    }

    // MARK: Pairs

    /// Plays a board to the end, always the right pair, and checks it after every deal.
    private func play(_ board: inout PairsBoard, _ label: String) {
        var turns = 0
        while !board.isDone && turns < 100 {
            turns += 1
            let words = board.words.compactMap { $0 }.filter { !$0.isMatched }
            let meanings = board.meanings.compactMap { $0 }.filter { !$0.isMatched }
            XCTAssertEqual(Set(words.map(\.id)), Set(meanings.map(\.id)), "\(label): every word has its meaning on the board")
            for (index, tile) in words.enumerated() {
                for other in words.dropFirst(index + 1) {
                    XCTAssertFalse(tile.word.isClose(to: other.word), "\(label): \(tile.word.name) and \(other.word.name) together")
                }
            }
            guard let left = board.words.firstIndex(where: { $0.map { !$0.isMatched } ?? false }), let tile = board.words[left],
                  let right = board.meanings.firstIndex(where: { $0?.id == tile.id }) else { return XCTFail("\(label): stuck") }
            XCTAssertEqual(board.tapWord(left), .picked)
            XCTAssertEqual(board.tapMeaning(right), .matched(tile.word))
            board.deal()
        }
        XCTAssertEqual(board.matched, board.goal, label)
        XCTAssertTrue(board.words.compactMap { $0 }.allSatisfy(\.isMatched), "\(label): nothing left over")
    }

    func testEveryPathGameHasEnoughToPlay() throws {
        let chapters = try ContentTests.loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        for chapter in chapters {
            let count = LessonPlanner.steps(for: chapter).count
            for step in 0..<count where Cast.beside(chapter: chapter.number, step: step, of: count) != nil {
                let progress = learner(at: chapter.number, steps: step, in: chapters, vocabulary)
                let label = "\(chapter.id)-\(step)"
                let words = LessonPlanner.gameWords(chapters: chapters, chapter: chapter.id, progress: progress, seed: 3)
                XCTAssertGreaterThanOrEqual(words.count, MiniGame.fewestWords, label)
                XCTAssertTrue(words.allSatisfy { progress.seenWords.contains($0.lemma) }, "\(label): a word you haven't met")
                XCTAssertEqual(Set(words.map(\.lemma)).count, words.count, label)
                for number in 1...3 {
                    var pairs = PairsBoard(deck: words, goal: MiniGame.pairs.level(number).goal, seed: UInt64(number))
                    play(&pairs, "\(label), level \(number)")
                    var ear = PairsBoard(deck: words, goal: MiniGame.ear.level(number).goal, rows: 4, seed: UInt64(number))
                    play(&ear, "\(label) by ear, level \(number)")

                    guard chapter.number > 1 else { continue }
                    let level = MiniGame.sprint.level(number)
                    let sprint = LessonPlanner.sprint(level: level, chapters: chapters, chapter: chapter.id, progress: progress,
                                                      vocabulary: vocabulary, seed: UInt64(number), now: now)
                    XCTAssertEqual(sprint.count, level.goal, "\(label), level \(number)")
                    XCTAssertEqual(Set(sprint.map(\.sentence)).count, sprint.count, "\(label): a sentence twice")
                    XCTAssertTrue(sprint.allSatisfy { progress.introducedPoints.isSuperset(of: $0.points ?? []) }, "\(label): a rule from later on")
                    XCTAssertTrue(sprint.flatMap(vocabulary.lemmas).allSatisfy(progress.seenWords.contains), "\(label): a word you haven't met")
                    XCTAssertEqual(sprint.contains { $0.type == .build }, number > 1, label)
                    XCTAssertTrue(sprint.allSatisfy { [.pickForm, .chips, .spot, .pickSentence, .build].contains($0.type) }, label)
                    XCTAssertTrue(sprint.allSatisfy { $0.type != .pickSentence || vocabulary.canPick($0.sentence, known: progress.seenWords) },
                                  "\(label): a wrong sentence with a word you haven't met")
                }
                // The screens of the games know these kinds of question, and no others.
                let known: Set<ExerciseKind> = [.pickForm, .chips, .spot, .pickSentence]
                let speed = LessonPlanner.speedRound(chapters: chapters, chapter: chapter.id, progress: progress, vocabulary: vocabulary, seed: 5)
                // In the alphabet chapter, where nobody by the path offers it, there is enough for the first level.
                XCTAssertGreaterThanOrEqual(speed.count, MiniGame.speed.level(chapter.number == 1 ? 1 : 3).goal, label)
                XCTAssertTrue(speed.allSatisfy { $0.type.map(known.contains) ?? false }, label)
                XCTAssertTrue(speed.allSatisfy { $0.type != .pickSentence || vocabulary.canPick($0.sentence, known: progress.seenWords) },
                              "\(label): a wrong sentence with a word you haven't met")
                XCTAssertTrue(chapter.exercises.contains { $0.id == speed.first?.id }, "\(label): the chapter's own come first")
            }
        }
    }

    func testAMixUpComesBackSoon() throws {
        let chapters = try ContentTests.loadChapters()
        let progress = learner(at: 12, steps: 0, in: chapters, Vocabulary(chapters: []))
        let words = LessonPlanner.gameWords(chapters: chapters, progress: progress, seed: 1)
        var board = PairsBoard(deck: words, goal: 30, seed: 1)
        let tile = try XCTUnwrap(board.words[0])
        let wrong = try XCTUnwrap(board.meanings.firstIndex { $0?.id != tile.id })
        let right = try XCTUnwrap(board.meanings.firstIndex { $0?.id == tile.id })
        XCTAssertEqual(board.tapWord(0), .picked)
        guard case let .missed(word, other) = board.tapMeaning(wrong) else { return XCTFail("a wrong pair counts as one") }
        XCTAssertEqual(word, tile.word)
        XCTAssertEqual(board.missed, [word, other])
        XCTAssertNil(board.pickedWord)
        XCTAssertEqual(board.tapMeaning(right), .picked)
        XCTAssertEqual(board.tapWord(0), .matched(tile.word))
        XCTAssertEqual(board.tapWord(0), .ignored)
        // One gap waits, two are filled.
        board.deal()
        XCTAssertEqual(board.words[0]?.isMatched, true)
        var shown = 0
        while !board.isDone, let left = board.words.firstIndex(where: { $0.map { !$0.isMatched } ?? false }) {
            let id = board.words[left]?.id
            _ = board.tapWord(left)
            if case .matched(tile.word) = board.tapMeaning(try XCTUnwrap(board.meanings.firstIndex { $0?.id == id })) { shown = board.matched }
            board.deal()
            if shown > 0 { break }
        }
        XCTAssertTrue((2...14).contains(shown), "back after \(shown) pairs")
    }

    func testOneBoardNeverHoldsTwoWordsThatMeanTheSame() throws {
        let words = Dictionary(try ContentTests.loadChapters().flatMap { $0.words ?? [] }.map { ($0.lemma, $0) }, uniquingKeysWith: { a, _ in a })
        func close(_ a: String, _ b: String) throws -> Bool { try XCTUnwrap(words[a], a).isClose(to: XCTUnwrap(words[b], b)) }
        XCTAssertTrue(try close("tvoj", "vaš"))
        XCTAssertTrue(try close("grad", "gradski"))
        XCTAssertTrue(try close("hvala", "hvala ti"))
        XCTAssertTrue(try close("more", "morski"))
        XCTAssertFalse(try close("raditi", "posao"))
        XCTAssertFalse(try close("on", "ona"))
    }
}
