import Foundation

public extension Exercise {
    /// 1 = recognise, 2 = produce with help (hear, listen, translate), 3 = speak.
    /// Stages 2 and 3 only use sentences whose words you already know.
    var stage: Int {
        switch type {
        case .meaning?, .pickForm?, .chips?, .build?, .match?, .spot?: return 1
        case .speak?: return 3
        default: return 2
        }
    }

    /// Difficulty bucket, used to order a lesson from understanding to speaking:
    /// 0 understand, 1 recognise the form, 2 assemble, 3 write, 4 speak.
    var bucket: Int {
        switch type {
        case .meaning?: return 0
        case .pickForm?, .chips?, .match?, .spot?: return 1
        case .build?, .hear?: return 2
        case .speak?: return 4
        default: return 3
        }
    }
}

/// Every word form in the course with its meaning, and the words each sentence uses.
public struct Vocabulary: Sendable {
    private var entries: [String: Word] = [:]
    private var sentenceWords: [String: [Word]] = [:]

    public init(chapters: [Chapter]) {
        for chapter in chapters {
            for word in chapter.words ?? [] where entries[word.form] == nil {
                entries[word.form] = word
            }
        }
        for chapter in chapters {
            for sentence in chapter.sentences {
                sentenceWords[sentence.id] = words(in: sentence.hr)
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

    public func words(of exercise: Exercise) -> [Word] {
        exercise.sentence.flatMap { sentenceWords[$0] } ?? []
    }

    public func lemmas(of exercise: Exercise) -> [String] { words(of: exercise).map(\.lemma) }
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
        case let .practice(round): return round == 1 ? "Practice: mix it up" : "Practice: write and speak"
        }
    }
}

public enum LessonPlanner {
    public static let learnLength = 9
    public static let practiceLength = 12
    public static let reviewLength = 12
    public static let practiceRounds = 2

    /// Share of each bucket (understand, recognise, assemble, write, speak).
    static let learnMix = [0.25, 0.25, 0.25, 0.25, 0.0]
    static let practiceMix = [[0.15, 0.2, 0.3, 0.3, 0.05], [0.05, 0.1, 0.2, 0.45, 0.2]]
    static let reviewMix = [0.1, 0.2, 0.3, 0.35, 0.05]

    /// One learn step per grammar point, then two practice rounds.
    public static func steps(for chapter: Chapter) -> [Step] {
        chapter.grammarPoints.map(Step.learn) + (1...practiceRounds).map(Step.practice)
    }

    /// A lesson for one step of a chapter, ordered from understanding to producing.
    /// Writing, listening and speaking only use sentences whose words are known
    /// or met earlier in the same lesson. Learn steps end with a word-matching round.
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
            let warmup = picker.pick(from: old.shuffled(using: &generator), shares: [0, 0.5, 0.5, 0, 0],
                                     length: old.isEmpty ? 0 : 2)
            let main = picker.pick(from: fresh.shuffled(using: &generator), shares: learnMix,
                                   length: learnLength - warmup.count)
            var lesson = warmup + main
            if let match = matchRound(for: main, vocabulary: vocabulary, seed: seed, id: "\(point.id).match") {
                lesson.append(match)
            }
            return lesson
        case let .practice(round):
            var picker = Picker(known: known, vocabulary: vocabulary)
            let mix = practiceMix[min(round, practiceMix.count) - 1]
            return picker.pick(from: playable.shuffled(using: &generator), shares: mix, length: practiceLength,
                               cover: chapter.grammarPoints.map(\.id))
        }
    }

    /// "Match the pairs": up to five words from these exercises with their meanings (names left out).
    static func matchRound(for exercises: [Exercise], vocabulary: Vocabulary, seed: UInt64, id: String) -> Exercise? {
        var words: [Word] = []
        var lemmas: Set<String> = []
        var meanings: Set<String> = []
        for exercise in exercises {
            for word in vocabulary.words(of: exercise) where word.en != "a name" {
                if lemmas.contains(word.lemma) || meanings.contains(word.en) { continue }
                if Normalizer.folded(word.lemma) == Normalizer.folded(word.en) { continue }
                lemmas.insert(word.lemma)
                meanings.insert(word.en)
                words.append(word)
            }
        }
        guard words.count >= 4 else { return nil }
        var generator = SeededGenerator(seed: seed &+ 17)
        let chosen = words.shuffled(using: &generator).prefix(5)
        return Exercise(id: id, kind: ExerciseKind.match.rawValue, pairs: chosen.map { [$0.lemma, $0.en] })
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
        return picker.pick(from: pool, shares: reviewMix, length: reviewLength, cover: due)
    }

    /// Your recent mistakes, newest first, as one practice session.
    public static func mistakes(chapters: [Chapter], mistakes: [String: Date], seed: UInt64,
                                length: Int = reviewLength) -> [Exercise] {
        var byID: [String: Exercise] = [:]
        for exercise in chapters.flatMap(\.exercises) where exercise.type != nil { byID[exercise.id] = exercise }
        let recent = mistakes.sorted { $0.value > $1.value }.compactMap { byID[$0.key] }.prefix(length)
        var generator = SeededGenerator(seed: seed)
        return recent.shuffled(using: &generator).sorted { $0.bucket < $1.bucket }
    }
}

public enum PracticeKind: String, Sendable, CaseIterable {
    case listening, speaking
}

extension LessonPlanner {
    /// Chapters you have started, or the first one if you haven't started any.
    static func started(_ chapters: [Chapter], _ progress: CourseProgress) -> [Chapter] {
        let started = chapters.filter { progress.level($0.id) > 0 }
        return started.isEmpty ? Array(chapters.prefix(1)) : started
    }

    /// Items whose grammar points you have been taught (all items if you have been taught none).
    static func taught(_ exercises: [Exercise], _ progress: CourseProgress) -> [Exercise] {
        guard !progress.introducedPoints.isEmpty else { return exercises }
        let taught = exercises.filter { Set($0.points ?? []).isSubset(of: progress.introducedPoints) }
        return taught.isEmpty ? exercises : taught
    }

    /// The 60-second speed round: quick recognition items from chapters you have started.
    public static func speedRound(chapters: [Chapter], progress: CourseProgress, seed: UInt64) -> [Exercise] {
        let quick: Set<ExerciseKind> = [.pickForm, .meaning, .chips, .spot]
        let pool = started(chapters, progress).flatMap(\.exercises).filter { $0.type.map(quick.contains) ?? false }
        var generator = SeededGenerator(seed: seed)
        return Array(taught(pool, progress).shuffled(using: &generator).prefix(150))
    }

    /// Nouns for the gender game, one per dictionary form, from chapters you have started.
    public static func sortingWords(chapters: [Chapter], progress: CourseProgress, seed: UInt64) -> [Word] {
        var seen: Set<String> = []
        var words: [Word] = []
        let source = chapters.filter { progress.level($0.id) > 0 || $0.number <= 3 }
        for word in source.flatMap({ $0.words ?? [] }) where word.g != nil && word.en != "a name" {
            if seen.insert(word.lemma).inserted { words.append(word) }
        }
        var generator = SeededGenerator(seed: seed)
        return words.shuffled(using: &generator)
    }

    /// A listening or speaking workout from chapters you have started.
    public static func practice(_ kind: PracticeKind, chapters: [Chapter], progress: CourseProgress,
                                seed: UInt64, length: Int = 12) -> [Exercise] {
        let kinds: Set<ExerciseKind> = kind == .listening ? [.hear, .listen, .meaning] : [.speak]
        let pool = started(chapters, progress).flatMap(\.exercises).filter { $0.type.map(kinds.contains) ?? false }
        var generator = SeededGenerator(seed: seed)
        return Array(taught(pool, progress).shuffled(using: &generator).prefix(length)).sorted { $0.bucket < $1.bucket }
    }

    /// Practice for one grammar point, easiest items first.
    public static func point(_ pointID: String, chapters: [Chapter], seed: UInt64, known: Set<String>,
                             vocabulary: Vocabulary, speaking: Bool = true) -> [Exercise] {
        let pool = chapters.flatMap(\.exercises)
            .filter { $0.type != nil && (speaking || $0.stage < 3) && ($0.points ?? []).contains(pointID) }
        var generator = SeededGenerator(seed: seed)
        var picker = Picker(known: known, vocabulary: vocabulary)
        return picker.pick(from: pool.shuffled(using: &generator), shares: reviewMix, length: reviewLength, cover: [pointID])
    }
}

/// Fills a lesson bucket by bucket, each sentence at most once, easier buckets first.
struct Picker {
    var known: Set<String>
    let vocabulary: Vocabulary
    private var sentences: Set<String> = []

    init(known: Set<String>, vocabulary: Vocabulary) {
        self.known = known
        self.vocabulary = vocabulary
    }

    /// Recognition is always allowed; producing needs every word known.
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
        // Cover each listed grammar point once, in an easy bucket, so later items build on it.
        for point in cover where picked.count < length {
            let match = pool.first { ($0.points ?? []).contains(point) && $0.bucket <= 1 && fresh($0) && !picked.contains($0) }
            if let match { take(match, into: &picked) }
        }
        for bucket in 0..<targets.count {
            for exercise in pool where picked.count < length && exercise.bucket == bucket {
                if picked.filter({ $0.bucket == bucket }).count >= targets[bucket] { break }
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
        return picked.sorted { $0.bucket < $1.bucket }
    }
}
