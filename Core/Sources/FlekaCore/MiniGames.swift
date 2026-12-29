import Foundation

/// The mini-games. Each has three levels, and each level you pass is a star.
public enum MiniGame: String, CaseIterable, Sendable {
    /// Words and meanings to match, with new ones coming in as pairs go.
    case pairs
    /// One tap per question, as many as you can in a minute.
    case speed
    /// A few questions that all have to be right before the time is up.
    case sprint
    /// Pairs again, with the Croatian only spoken.
    case ear
    /// Nouns by gender. No clock.
    case sort
    /// Someone messages you, and you pick the reply.
    case chat
    /// A small crossword: the clue is a sentence with the word left out.
    case crossword
    /// Four words, and one of them isn't like the others.
    case odd
    /// Put a word's forms where they belong.
    case table
    /// Quick questions until your third mistake.
    case lives
    /// Which case is this form in?
    case cases
    /// Tap a word together from a grid of letters.
    case spell
    /// Build a word from pieces that float about.
    case bubbles

    public var title: String {
        switch self {
        case .pairs: return "Pairs"
        case .speed: return "Speed round"
        case .sprint: return "Beat the clock"
        case .ear: return "By ear"
        case .sort: return "On, ona, ono"
        case .chat: return "Text back"
        case .crossword: return "Mini crossword"
        case .odd: return "Odd one out"
        case .table: return "Fill the table"
        case .lives: return "Three lives"
        case .cases: return "Case buckets"
        case .spell: return "Spell it"
        case .bubbles: return "Bubbles"
        }
    }

    public func level(_ number: Int) -> GameLevel {
        let index = min(max(number, 1), Self.levels) - 1
        // Games top up the day; lessons stay the main source of XP.
        let milestones = [[1, 3, 5], [2, 5, 8], [3, 6, 10]][index]
        func level(_ goal: [Int], _ seconds: [Int]?) -> GameLevel {
            GameLevel(number: index + 1, goal: goal[index], seconds: seconds?[index], milestones: milestones)
        }
        switch self {
        case .pairs: return level([20, 25, 30], [40, 40, 40])
        case .speed: return level([10, 15, 20], [60, 60, 60])
        case .sprint: return level([8, 10, 12], [75, 100, 120])
        case .ear: return level([10, 14, 18], [30, 35, 40])
        case .sort: return level([12, 14, 15], nil)
        case .chat: return level([4, 5, 6], nil)
        case .crossword: return level([4, 5, 6], [90, 110, 120])
        case .odd: return level([8, 10, 12], [35, 40, 45])
        case .table: return level([12, 18, 24], [40, 50, 60])
        case .lives: return level([10, 20, 30], nil)
        case .cases: return level([10, 14, 18], [30, 35, 40])
        case .spell: return level([6, 8, 10], [45, 55, 60])
        case .bubbles: return level([8, 10, 12], [40, 45, 50])
        }
    }

    public static let levels = 3
    /// Nouns in one round of the sorting game.
    public static let sortLength = 15
    /// The chapter that teaches gender. Before it, there is nothing to sort.
    public static let genderChapter = 10
    /// Replies in one round of "Text back".
    public static let chatLength = 6
    public static let hearts = 3
    /// Fewer words than this and the same pairs keep coming back.
    public static let fewestWords = 8

    /// What it takes to win the star, in one short line.
    public func rule(_ level: GameLevel) -> String {
        let time = "in \(level.seconds ?? 0) seconds"
        switch self {
        case .pairs: return "Match \(level.goal) pairs \(time)"
        case .speed: return "Get \(level.goal) right \(time)"
        case .sprint: return "Get all \(level.goal) right \(time)"
        case .ear: return "Match \(level.goal) words by ear \(time)"
        case .sort: return level.goal == Self.sortLength ? "Sort all \(Self.sortLength) nouns right" : "Sort \(level.goal) of \(Self.sortLength) nouns right"
        case .chat: return level.goal == Self.chatLength ? "Get all \(Self.chatLength) replies right" : "Get \(level.goal) of \(Self.chatLength) replies right"
        case .crossword: return "Solve \(level.goal) words \(time)"
        case .odd: return "Find \(level.goal) odd ones \(time)"
        case .table: return "Place \(level.goal) forms \(time)"
        case .lives: return "Get \(level.goal) right before your third mistake"
        case .cases: return "Sort \(level.goal) forms \(time)"
        case .spell: return "Spell \(level.goal) words \(time)"
        case .bubbles: return "Build \(level.goal) words \(time)"
        }
    }

    var activity: Activity {
        switch self {
        case .pairs: return .pairs
        case .speed: return .speed
        case .sprint: return .sprint
        case .ear: return .ear
        case .sort: return .sort
        case .chat: return .chat
        case .crossword: return .crossword
        case .odd: return .odd
        case .table: return .table
        case .lives: return .lives
        case .cases: return .cases
        case .spell: return .spell
        case .bubbles: return .bubbles
        }
    }
}

public struct GameLevel: Equatable, Sendable {
    /// 1, 2 or 3.
    public let number: Int
    /// Pairs, right answers or nouns the star takes.
    public let goal: Int
    /// nil: no clock.
    public let seconds: Int?
    /// The XP for a third, for two thirds and for all of it.
    public let milestones: [Int]

    /// XP you keep, also when the time runs out before the star.
    public func xp(for score: Int) -> Int {
        guard score > 0 else { return 0 }
        let reached = milestones.indices.filter { score * milestones.count >= goal * ($0 + 1) }
        return max(1, reached.last.map { milestones[$0] } ?? 0)
    }
}

// MARK: - Who plays what

extension Cast {
    /// Two of the cast stand by a chapter's path, the second one only if it's long; everyone has had a turn before anyone comes back.
    public static func beside(chapter number: Int, step: Int, of count: Int) -> Cast? {
        guard step == 2 || (step == 6 && count > 7) else { return nil }
        return allCases[(2 * number + step / 4) % allCases.count]
    }

    /// Everyone has a favourite game, and neighbours on the path never have the same one.
    public var favourite: MiniGame {
        switch self {
        case .ana: return .pairs
        case .ivan: return .speed
        case .baka, .josip: return .sprint
        case .fleka, .nika: return .ear
        case .goran: return .sort
        case .ivana: return .chat
        case .luka: return .crossword
        case .marko: return .odd
        case .petra: return .table
        case .djed: return .lives
        case .maja: return .cases
        case .mama: return .spell
        case .tata: return .bubbles
        }
    }

    /// The game they offer in a chapter: their favourite, unless it's too early for it or you can't listen now.
    public func game(inChapter number: Int, listening: Bool) -> MiniGame {
        switch favourite {
        case .ear where !listening: return .pairs
        default: return number < favourite.firstChapter ? .pairs : favourite
        }
    }
}

extension MiniGame {
    /// The first chapter with enough to play it. Before that, whoever likes it offers Pairs.
    public var firstChapter: Int {
        switch self {
        case .pairs, .speed, .ear: return 1
        // The alphabet has next to no sentences to put together.
        case .sprint, .lives, .spell, .bubbles: return 2
        case .chat, .crossword, .odd, .table, .cases: return 3
        case .sort: return Self.genderChapter
        }
    }

    /// Where the stars won by the path are kept. The newer games took over places that had another one, and start from nothing.
    public func spot(chapter id: String, step: Int) -> String {
        switch self {
        case .pairs, .speed, .sprint, .ear, .sort: return "\(id)-\(step)"
        default: return "\(id)-\(step).\(rawValue)"
        }
    }
}

extension MiniGame {
    /// Who plays it with you in Practice: the first of the cast who likes it.
    public var host: Cast { Cast.allCases.first { $0.favourite == self } ?? .fleka }
}

// MARK: - Stars

extension CourseProgress {
    private static let starKey = "stars:"

    /// Stars won at one place: by a character on the path ("ec10-2"), or with a game in Practice ("pairs").
    public func stars(_ spot: String) -> Int { counter(Self.starKey + spot) }

    public var allStars: Int { counters.reduce(0) { $0 + ($1.key.hasPrefix(Self.starKey) ? $1.value : 0) } }

    /// The level that's next there. After three stars, the last one again.
    public func nextLevel(_ spot: String) -> Int { min(stars(spot) + 1, MiniGame.levels) }

    /// Whether you've ever finished a round of it.
    public func hasPlayed(_ game: MiniGame) -> Bool {
        switch game {
        case .speed: return counter("speedRounds") > 0
        case .sort: return counter("sorted") > 0
        default: return counter("\(game.rawValue)Rounds") > 0
        }
    }

    /// Books a round: streak, daily goal and XP as for every activity, and the star if you made it. True if the star is new.
    @discardableResult
    public mutating func finish(_ game: MiniGame, level: GameLevel, at spot: String, score: Int, now: Date,
                                calendar: Calendar = .current) -> Bool {
        finishActivity(game.activity, score: score, xp: level.xp(for: score), now: now, calendar: calendar)
        guard score >= level.goal, level.number > stars(spot) else { return false }
        counters[Self.starKey + spot] = level.number
        return true
    }
}

// MARK: - The clock

/// Counts down, and can be stopped while you read something.
public struct Countdown: Hashable, Sendable {
    public let seconds: TimeInterval
    private var end: Date
    /// What was left when it stopped.
    private var rest: TimeInterval?

    public init(seconds: TimeInterval, from now: Date) {
        self.seconds = seconds
        end = now.addingTimeInterval(seconds)
    }

    public var isPaused: Bool { rest != nil }
    public func left(at now: Date) -> TimeInterval { max(0, rest ?? end.timeIntervalSince(now)) }

    public mutating func pause(at now: Date) {
        if rest == nil { rest = left(at: now) }
    }

    /// Takes seconds away, as the price of a mistake.
    public mutating func spend(_ seconds: TimeInterval) {
        if let rest { self.rest = max(0, rest - seconds) } else { end = end.addingTimeInterval(-seconds) }
    }

    public mutating func resume(at now: Date) {
        guard let rest else { return }
        end = now.addingTimeInterval(rest)
        self.rest = nil
    }
}

// MARK: - Pairs

extension Word {
    /// "city, town" is two meanings.
    private var meanings: Set<String> {
        Set(brief.lowercased().split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) })
    }

    /// Too close to stand on one board: your and your, grad (city, town) and gradski (city), hvala and hvala ti, or two pictures
    /// that look the same. You couldn't tell which is meant.
    func isClose(to other: Word) -> Bool {
        !meanings.isDisjoint(with: other.meanings) || name.lowercased().prefix(4) == other.name.lowercased().prefix(4)
            || (clearPicture != nil && clearPicture == other.clearPicture) || looksLike(other)
    }
}

/// The board of the pairs game: words on the left, meanings on the right. Two pairs gone, two new ones come in.
public struct PairsBoard: Sendable {
    public struct Tile: Identifiable, Equatable, Sendable {
        public let id: Int
        public let word: Word
        public fileprivate(set) var isMatched = false
    }

    public enum Outcome: Equatable, Sendable {
        /// A row that is empty or already matched.
        case ignored
        case picked
        case matched(Word)
        case missed(Word, Word)
    }

    public let rows: Int
    /// Pairs to match in all. No more than that are dealt, so the board is empty at the end.
    public let goal: Int
    /// nil is an empty row.
    public private(set) var words: [Tile?]
    public private(set) var meanings: [Tile?]
    public private(set) var pickedWord: Int?
    public private(set) var pickedMeaning: Int?
    public private(set) var matched = 0
    /// Words you mixed up, each once.
    public private(set) var missed: [Word] = []

    private var deck: [Word]
    /// Mixed up and not matched since. They come back soon after.
    private var shaky: Set<String> = []
    private var dealt = 0
    private var generator: SeededGenerator

    public var isDone: Bool { matched >= goal }

    /// `deck` is used from the front, and again from the front when it's through.
    public init(deck: [Word], goal: Int, rows: Int = 5, seed: UInt64) {
        self.deck = deck
        self.goal = goal
        self.rows = rows
        words = Array(repeating: nil, count: rows)
        meanings = words
        generator = SeededGenerator(seed: seed)
        deal()
    }

    /// Clears what's matched and fills the empty rows. A single new pair would give itself away, so one gap waits for a second.
    public mutating func deal() {
        let wordRows = words.indices.filter { words[$0]?.isMatched ?? true }
        let meaningRows = meanings.indices.filter { meanings[$0]?.isMatched ?? true }
        guard wordRows.count >= 2 else { return }
        for row in wordRows { words[row] = nil }
        for row in meaningRows { meanings[row] = nil }
        var board = words.compactMap { $0?.word }
        var new: [Tile] = []
        while new.count < wordRows.count, dealt < goal,
              let index = deck.firstIndex(where: { word in !board.contains { $0.isClose(to: word) } }) {
            let word = deck.remove(at: index)
            deck.append(word)
            board.append(word)
            new.append(Tile(id: dealt, word: word))
            dealt += 1
        }
        for (row, tile) in zip(wordRows, new) { words[row] = tile }
        for (row, tile) in zip(meaningRows.shuffled(using: &generator), new) { meanings[row] = tile }
    }

    public mutating func tapWord(_ row: Int) -> Outcome {
        guard let tile = words[row], !tile.isMatched else { return .ignored }
        pickedWord = row
        return compare()
    }

    public mutating func tapMeaning(_ row: Int) -> Outcome {
        guard let tile = meanings[row], !tile.isMatched else { return .ignored }
        pickedMeaning = row
        return compare()
    }

    private mutating func compare() -> Outcome {
        guard let left = pickedWord, let right = pickedMeaning, let word = words[left]?.word, let meaning = meanings[right]?.word
        else { return .picked }
        pickedWord = nil
        pickedMeaning = nil
        guard word.lemma == meaning.lemma else {
            for one in [word, meaning] where shaky.insert(one.lemma).inserted && !missed.contains(where: { $0.lemma == one.lemma }) {
                missed.append(one)
            }
            return .missed(word, meaning)
        }
        words[left]?.isMatched = true
        meanings[right]?.isMatched = true
        matched += 1
        if shaky.remove(word.lemma) != nil {
            deck.removeAll { $0.lemma == word.lemma }
            deck.insert(word, at: min(4, deck.count))
        }
        return .matched(word)
    }
}

// MARK: - What the games ask

extension LessonPlanner {
    /// Words for the pairs games: only ones you've met, each once. A chapter's own come first, and so do the ones you keep looking up.
    public static func gameWords(chapters: [Chapter], chapter id: String? = nil, progress: CourseProgress, seed: UInt64) -> [Word] {
        let own = Set(chapters.first { $0.id == id }?.words?.map(\.lemma) ?? [])
        var seen: Set<String> = []
        var first: [Word] = [], rest: [Word] = []
        for word in chapters.flatMap({ $0.words ?? [] }) {
            guard progress.seenWords.contains(word.lemma), !word.isName, !unpaired.contains(word.lemma),
                  Normalizer.folded(word.name) != Normalizer.folded(word.brief), seen.insert(word.lemma).inserted else { continue }
            if own.contains(word.lemma) || progress.lookups[word.lemma]?.isWeak == true { first.append(word) } else { rest.append(word) }
        }
        var generator = SeededGenerator(seed: seed)
        return first.shuffled(using: &generator) + rest.shuffled(using: &generator)
    }

    /// Questions for "Beat the clock": one on each rule in turn, the shakiest first, a chapter's own before all others, and only
    /// with words you've met. The first level only taps, the others have you put sentences together, too.
    public static func sprint(level: GameLevel, chapters: [Chapter], chapter id: String? = nil, progress: CourseProgress,
                              vocabulary: Vocabulary, seed: UInt64, now: Date = Date()) -> [Exercise] {
        let taps: Set<ExerciseKind> = [.pickForm, .chips, .spot, .pickSentence]
        var generator = SeededGenerator(seed: seed)
        func isReady(_ exercise: Exercise) -> Bool {
            guard let type = exercise.type, type == .build || taps.contains(type) else { return false }
            // A long sentence takes longer to put together than the clock allows for.
            if type == .build, (exercise.sentence.map { vocabulary.tokens(of: $0).count } ?? 0) > 6 { return false }
            if type == .pickSentence, !vocabulary.canPick(exercise.sentence, known: progress.seenWords) { return false }
            return progress.introducedPoints.isSuperset(of: exercise.points ?? [])
                && vocabulary.lemmas(of: exercise).allSatisfy(progress.seenWords.contains)
        }
        let begun = started(chapters, progress)
        var pools: [(exercises: [Exercise], points: [String])] = []
        for part in [begun.filter { $0.id == id }, begun.filter { $0.id != id }] {
            // Shaky rules first, but not in the same order every time.
            var ranks: [(id: String, rank: Double)] = []
            for point in part.flatMap(\.grammarPoints) where progress.introducedPoints.contains(point.id) {
                let strength = progress.strength(of: point.id, now: now) ?? 1
                ranks.append((point.id, strength + Double.random(in: 0...0.3, using: &generator)))
            }
            let exercises = part.flatMap(\.exercises).filter(isReady).shuffled(using: &generator)
            pools.append((exercises, ranks.sorted { $0.rank < $1.rank }.map(\.id)))
        }
        var picked: [Exercise] = []
        var sentences: Set<String> = []
        func take(_ kinds: Set<ExerciseKind>, until count: Int) {
            for pool in pools {
                let fitting = pool.exercises.filter { $0.type.map(kinds.contains) ?? false }
                var found = true
                while found {
                    found = false
                    for point in pool.points where picked.count < count {
                        guard let next = fitting.first(where: { ($0.points ?? []).contains(point) && !sentences.contains($0.sentence ?? $0.id) })
                        else { continue }
                        sentences.insert(next.sentence ?? next.id)
                        picked.append(next)
                        found = true
                    }
                }
            }
        }
        take(taps, until: [level.goal, level.goal / 2, level.goal / 3][level.number - 1])
        if level.number > 1 { take([.build], until: level.goal) }
        // Where one kind runs out, the other fills up.
        take(taps.union(level.number > 1 ? [.build] : []), until: level.goal)
        return picked
    }
}
