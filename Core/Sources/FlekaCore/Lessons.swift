import Foundation

public extension Exercise {
    /// 1 = recognise (pick, chips, build), 2 = produce with help (listen, translate), 3 = speak.
    var stage: Int {
        switch type {
        case .pickForm?, .chips?, .build?: return 1
        case .speak?: return 3
        default: return 2
        }
    }
}

/// Every word form in the course with its meaning, and the words each sentence uses.
public struct Vocabulary: Sendable {
    private var entries: [String: Word] = [:]
    private var sentenceLemmas: [String: [String]] = [:]

    public init(chapters: [Chapter]) {
        for chapter in chapters {
            for word in chapter.words ?? [] where entries[word.form] == nil {
                entries[word.form] = word
            }
        }
        for chapter in chapters {
            for sentence in chapter.sentences {
                sentenceLemmas[sentence.id] = lemmas(in: sentence.hr)
            }
        }
    }

    public func entry(_ token: String) -> Word? { entries[token.lowercased()] }

    /// The sentence's words in order, each lemma once, with their meanings (unknown words left out).
    public func words(in text: String) -> [Word] {
        var seen: Set<String> = []
        var out: [Word] = []
        for token in Normalizer.displayTokens(text) {
            if let word = entry(token), seen.insert(word.lemma).inserted {
                out.append(word)
            }
        }
        return out
    }

    public func lemmas(in text: String) -> [String] { words(in: text).map(\.lemma) }

    public func lemmas(of exercise: Exercise) -> [String] {
        exercise.sentence.flatMap { sentenceLemmas[$0] } ?? []
    }
}

/// A seeded generator, so a lesson can be rebuilt exactly in tests.
public struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    public init(seed: UInt64) { state = seed &+ 0x9E37_79B9_7F4A_7C15 }

    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

/// One node of a chapter's path: learn one grammar point, or practise the whole chapter.
public enum Step: Equatable, Sendable {
    case learn(GrammarPoint)
    case practice(Int)

    public var title: String {
        switch self {
        case let .learn(point): return point.title
        case let .practice(round): return round == 1 ? "Practice: mixed" : "Practice: write and speak"
        }
    }
}

public enum LessonPlanner {
    public static let learnLength = 8
    public static let practiceLength = 10
    public static let reviewLength = 12
    public static let practiceRounds = 2

    /// One learn step per grammar point, then two practice rounds.
    public static func steps(for chapter: Chapter) -> [Step] {
        chapter.grammarPoints.map(Step.learn) + (1...practiceRounds).map(Step.practice)
    }

    /// A lesson for one step of a chapter. Writing, dictation and speaking only use sentences
    /// whose words are known, or were met earlier in the same lesson.
    public static func lesson(chapter: Chapter, step: Int, seed: UInt64, known: Set<String>,
                              vocabulary: Vocabulary, speaking: Bool = true) -> [Exercise] {
        let all = steps(for: chapter)
        let index = min(max(step, 0), all.count - 1)
        var generator = SeededGenerator(seed: seed)
        let playable = chapter.exercises.filter { $0.type != nil && (speaking || $0.stage < 3) }
        switch all[index] {
        case let .learn(point):
            let earlier = Set(chapter.grammarPoints.prefix(index).map(\.id))
            let allowedPoints = earlier.union([point.id])
            // No speaking while a point is new: it comes in the practice rounds.
            let quiet = playable.filter { $0.stage < 3 }
            let fresh = quiet.filter { ($0.points ?? []).contains(point.id) && Set($0.points ?? []).isSubset(of: allowedPoints) }
            let old = quiet.filter { !($0.points ?? []).isEmpty && Set($0.points ?? []).isSubset(of: earlier) }
            var picker = Picker(known: known, vocabulary: vocabulary)
            let warmup = picker.pick(from: old.shuffled(using: &generator), shares: [0.5, 0.5, 0], length: old.isEmpty ? 0 : 2)
            let main = picker.pick(from: fresh.shuffled(using: &generator), shares: [0.6, 0.4, 0],
                                   length: learnLength - warmup.count)
            return warmup + main
        case let .practice(round):
            var picker = Picker(known: known, vocabulary: vocabulary)
            let shares = round == 1 ? [0.3, 0.6, 0.1] : [0.1, 0.6, 0.3]
            return picker.pick(from: playable.shuffled(using: &generator), shares: shares, length: practiceLength,
                               cover: chapter.grammarPoints.map(\.id))
        }
    }

    /// Grammar points whose review is due, most overdue first.
    public static func duePoints(chapters: [Chapter], memory: [String: MemoryState], now: Date) -> [String] {
        let known = Set(chapters.flatMap { $0.grammarPoints.map(\.id) })
        return memory
            .filter { known.contains($0.key) && $0.value.due <= now }
            .sorted { $0.value.due < $1.value.due }
            .map(\.key)
    }

    /// A review across chapters, drawn from the due grammar points (at most four per session).
    public static func review(chapters: [Chapter], memory: [String: MemoryState], now: Date, seed: UInt64,
                              known: Set<String>, vocabulary: Vocabulary, speaking: Bool = true) -> [Exercise] {
        let due = Array(duePoints(chapters: chapters, memory: memory, now: now).prefix(4))
        guard !due.isEmpty else { return [] }
        var generator = SeededGenerator(seed: seed)
        let pool = chapters.flatMap(\.exercises)
            .filter { $0.type != nil && (speaking || $0.stage < 3) && !Set($0.points ?? []).isDisjoint(with: due) }
            .shuffled(using: &generator)
        var picker = Picker(known: known, vocabulary: vocabulary)
        return picker.pick(from: pool, shares: [0.2, 0.7, 0.1], length: reviewLength, cover: due)
    }
}

/// Fills a lesson stage by stage, each sentence at most once, easier stages first.
struct Picker {
    var known: Set<String>
    let vocabulary: Vocabulary
    private var sentences: Set<String> = []

    init(known: Set<String>, vocabulary: Vocabulary) {
        self.known = known
        self.vocabulary = vocabulary
    }

    /// Recognition is always allowed; production needs every word known.
    func allowed(_ exercise: Exercise) -> Bool {
        exercise.stage == 1 || vocabulary.lemmas(of: exercise).allSatisfy(known.contains)
    }

    func fresh(_ exercise: Exercise) -> Bool {
        exercise.sentence.map { !sentences.contains($0) } ?? true
    }

    mutating func take(_ exercise: Exercise, into picked: inout [Exercise]) {
        picked.append(exercise)
        if let sentence = exercise.sentence { sentences.insert(sentence) }
        known.formUnion(vocabulary.lemmas(of: exercise))
    }

    mutating func pick(from pool: [Exercise], shares: [Double], length: Int, cover: [String] = []) -> [Exercise] {
        guard length > 0 else { return [] }
        var picked: [Exercise] = []
        let targets = shares.map { Int(($0 * Double(length)).rounded()) }
        // Cover each listed grammar point once, at the easiest stage, so later items can build on it.
        for point in cover where picked.count < length {
            let match = pool.first { ($0.points ?? []).contains(point) && $0.stage == 1 && fresh($0) && !picked.contains($0) }
            if let match { take(match, into: &picked) }
        }
        for stage in 1...3 {
            for exercise in pool where picked.count < length && exercise.stage == stage {
                if picked.filter({ $0.stage == stage }).count >= targets[stage - 1] { break }
                if fresh(exercise) && allowed(exercise) && !picked.contains(exercise) {
                    take(exercise, into: &picked)
                }
            }
        }
        // Not enough? Top up with anything allowed, then allow a sentence twice.
        for exercise in pool where picked.count < length && fresh(exercise) && allowed(exercise) && !picked.contains(exercise) {
            take(exercise, into: &picked)
        }
        for exercise in pool where picked.count < length && allowed(exercise) && !picked.contains(exercise) {
            take(exercise, into: &picked)
        }
        return picked.sorted { $0.stage < $1.stage }
    }
}
