import Foundation

public extension Exercise {
    /// 1 = recognise, 2 = produce with help or go by ear (fill, hear, listen, translate), 3 = speak.
    /// Stages 2 and 3 only use sentences whose words you already know.
    var stage: Int {
        switch type {
        case .meaning?, .pickSentence?, .ask?, .picture?, .pickForm?, .chips?, .build?, .match?, .spot?: return 1
        case .speak?, .say?: return 3
        default: return 2
        }
    }

    /// Difficulty bucket, used to order a lesson from understanding to speaking:
    /// 0 understand, 1 recognise the form, 2 assemble (type one word, build, catch by ear), 3 write, 4 speak.
    var bucket: Int {
        switch type {
        case .meaning?, .pickSentence?, .ask?, .picture?: return 0
        case .pickForm?, .chips?, .match?, .spot?: return 1
        case .fill?, .build?, .hear?, .heard?: return 2
        case .speak?, .say?: return 4
        default: return 3
        }
    }

    /// Only for sentences whose words you know: you produce it, or tell it from one that's a letter or a word off.
    var needsEveryWord: Bool { stage > 1 || type == .spot || type == .pickSentence }

    /// The order within a lesson, by how little help you get: understand or pick a sentence, pick a form, find a mistake, put
    /// tiles together, type one word, write down a sentence you hear, translate one, read one aloud, say one unaided.
    internal var rank: Int {
        switch type {
        case .meaning?, .pickSentence?, .ask?, .picture?: return 0
        case .pickForm?, .chips?, .match?: return 1
        case .spot?: return 2
        case .build?, .hear?, .heard?: return 3
        case .fill?: return 4
        case .listen?: return 5
        case .speak?: return 7
        case .say?: return 8
        default: return 6
        }
    }

    /// The part of a lesson it belongs to: 0 with help on screen, 1 writing whole sentences, 2 speaking.
    var phase: Int { max(0, bucket - 2) }
}

/// Every word form in the course with its meaning, and the words each sentence uses.
/// Fixed phrases (laku noć) count as one word, wherever they stand.
public struct Vocabulary: Sendable {
    private var entries: [String: Word] = [:]
    private var longest = 1
    private var sentenceWords: [String: [Word]] = [:]
    private var sentenceTokens: [String: [String]] = [:]
    /// The words that only the wrong sentences of a "Which one says it?" have, by sentence.
    private var decoys: [String: Set<String>] = [:]
    private var byLemma: [String: Word] = [:]
    /// The words a picture can stand for, in the order you meet them.
    private(set) var pictures: [Word] = []

    public init(chapters: [Chapter]) {
        for chapter in chapters {
            for word in chapter.words ?? [] where entries[word.form] == nil {
                entries[word.form] = word
                if byLemma[word.lemma] == nil {
                    byLemma[word.lemma] = word
                    if word.clearPicture != nil { pictures.append(word) }
                }
                longest = max(longest, word.form.split(separator: " ").count)
            }
        }
        for chapter in chapters {
            for sentence in chapter.sentences {
                sentenceTokens[sentence.id] = Normalizer.displayTokens(sentence.hr)
                sentenceWords[sentence.id] = words(in: sentence.hr, senses: sentence.senses)
            }
            for exercise in chapter.exercises where exercise.type == .pickSentence {
                guard let id = exercise.sentence else { continue }
                let own = Set(tokens(of: id).map { $0.lowercased() })
                let others = Set((exercise.options ?? []).flatMap(Normalizer.displayTokens).map { $0.lowercased() }).subtracting(own)
                decoys[id] = Set(others.compactMap { entries[$0] }.filter { !$0.isName }.map(\.lemma)).subtracting(lemmas(of: exercise))
            }
        }
    }

    public func entry(_ token: String) -> Word? { entries[token.lowercased()] }
    func word(lemma: String) -> Word? { byLemma[lemma] }

    /// The word or fixed phrase each token belongs to; nil for unknown ones. `senses` are the ones that mean something else here.
    public func lookup(_ tokens: [String], senses: [String: String]? = nil) -> [Word?] {
        let low = tokens.map { senses?[$0.lowercased()] ?? $0.lowercased() }
        var out = [Word?](repeating: nil, count: tokens.count)
        var start = 0
        while start < low.count {
            var step = 1
            for length in stride(from: min(longest, low.count - start), through: 1, by: -1) {
                if let word = entries[low[start..<(start + length)].joined(separator: " ")] {
                    for index in start..<(start + length) { out[index] = word }
                    step = length
                    break
                }
            }
            start += step
        }
        return out
    }

    /// The Croatian words behind each word of a sentence's English: shaving = brijati + se. Empty for the and a.
    public func lookup(english sentence: Sentence) -> [[Word]] {
        let count = sentence.en.split(separator: " ").count
        let behind = (sentence.taps ?? "").split(separator: "|", omittingEmptySubsequences: false)
        guard behind.count == count else { return Array(repeating: [], count: count) }
        return behind.map { forms in forms.split(separator: "+").compactMap { entries[String($0)] } }
    }

    /// The words of a text in order, each once, with their meanings (unknown words left out).
    public func words(in text: String, senses: [String: String]? = nil) -> [Word] {
        var seen: Set<String> = []
        return lookup(Normalizer.displayTokens(text), senses: senses).compactMap { $0 }.filter { seen.insert($0.lemma).inserted }
    }

    /// The dictionary forms in a text, names left out: those need no learning.
    public func lemmas(in text: String, senses: [String: String]? = nil) -> [String] {
        words(in: text, senses: senses).filter { !$0.isName }.map(\.lemma)
    }

    public func words(of exercise: Exercise) -> [Word] {
        exercise.sentence.flatMap { sentenceWords[$0] } ?? []
    }

    public func lemmas(of exercise: Exercise) -> [String] { words(of: exercise).filter { !$0.isName }.map(\.lemma) }

    /// Whether you know the words of the wrong sentences, too: one you've never met would stand out. False if there are none.
    public func canPick(_ sentence: String?, known: Set<String>) -> Bool {
        sentence.flatMap { decoys[$0] }?.isSubset(of: known) ?? false
    }

    /// The word a picture question is about.
    public func pictured(in exercise: Exercise) -> Word? { exercise.word.flatMap { byLemma[$0] } }

    /// The words of a sentence as they are written there.
    func tokens(of sentence: String) -> [String] { sentenceTokens[sentence] ?? [] }
}

/// A seeded generator, so a lesson can be rebuilt exactly in tests.
public struct SeededGenerator: RandomNumberGenerator, Sendable {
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

/// One node of a chapter's path: learn one grammar point, repeat earlier chapters, practise this one, learn some set phrases,
/// read its story, or say something of your own.
public enum Step: Equatable, Sendable {
    case learn(GrammarPoint)
    /// Repeats the rules of these chapters, such as EC 7 to 10 in EC 11.
    case review(ClosedRange<Int>)
    case practice(Int)
    case phrases(PhraseSet)
    case story(Story)
    /// The chapter's writing tasks, to say or to write.
    case yourTurn([WritingPrompt])

    public var title: String {
        switch self {
        case let .learn(point): return point.title
        case let .review(range): return "Review: EC \(range.lowerBound)–\(range.upperBound)"
        case let .practice(round): return round == 1 ? "Practice: mix it up" : "Practice: write and speak"
        case let .phrases(set): return "Phrases: \(set.point.title)"
        case let .story(story): return "Story: \(story.title)"
        case .yourTurn: return "Your turn"
        }
    }

    public var isStory: Bool {
        if case .story = self { return true }
        return false
    }

    /// The next chapter opens without the phrases, the story and your turn.
    public var isOptional: Bool {
        switch self {
        case .phrases, .story, .yourTurn: return true
        default: return false
        }
    }
}

/// What you bring to a lesson, so it can build on it.
public struct Learner: Sendable, Equatable {
    /// Dictionary forms you have met.
    public var words: Set<String>
    /// Grammar points you have been taught.
    public var points: Set<String>
    /// Sentences you have already practised.
    public var sentences: Set<String>
    /// How well each grammar point you've practised still sits, from 0 to 1.
    public var strength: [String: Double]

    public init(words: Set<String> = [], points: Set<String> = [], sentences: Set<String> = [], strength: [String: Double] = [:]) {
        self.words = words
        self.points = points
        self.sentences = sentences
        self.strength = strength
    }

    public init(_ progress: CourseProgress, now: Date = Date()) {
        var strength: [String: Double] = [:]
        for id in progress.memory.keys { strength[id] = progress.strength(of: id, now: now) }
        self.init(words: progress.seenWords, points: progress.introducedPoints, sentences: progress.seenSentences, strength: strength)
    }
}

/// Builds lessons, which get harder as they go. A learn step goes: two items from before, then bite by bite a card or two and
/// practice on just that with help on screen (understand, pick, put together or type one word), then a word match, then whole
/// sentences to write from all the bites, two of them ones you haven't seen (on this rule and on an older one), then one to
/// say aloud. It brings at most six new words, and anything you have to produce uses only words you've met. `Comeback` says what a mistake adds.
public enum LessonPlanner {
    public static let maxNewWords = 6
    public static let practiceLength = 12
    /// Practice for one rule, or on your mistakes.
    public static let reviewLength = 12
    public static let lookBackLength = 14
    public static let practiceRounds = 2

    /// A longer sentence: two in one, joined by ali, ili or jer, or six words or more.
    static func isLong(_ exercise: Exercise, _ vocabulary: Vocabulary) -> Bool {
        guard let tokens = exercise.sentence.map(vocabulary.tokens(of:)) else { return false }
        return tokens.count >= 6 || tokens.dropFirst().contains { AnswerChecker.firstWords.contains($0.lowercased()) }
    }

    static let reviewMix = [0.1, 0.2, 0.3, 0.35, 0.05]
    /// Items that make you recall, for warming up and for mixing in older rules.
    static let recall: Set<ExerciseKind> = [.pickForm, .chips, .fill, .build, .hear, .heard, .translate]
    /// A lesson doesn't open with a whole sentence to write.
    static let warmUp: Set<ExerciseKind> = recall.subtracting([.translate])

    /// One learn step per grammar point, with a review of earlier chapters among them in every other chapter, then two
    /// practice rounds, the phrases, the story, and your turn. Progress is saved as a number of steps: a new step goes at the end,
    /// or `CourseProgress.upgrade` moves whoever is past it, as for the reviews and the phrases.
    public static func steps(for chapter: Chapter) -> [Step] {
        var steps = chapter.grammarPoints.map(Step.learn)
        if let range = reviewRange(in: chapter) { steps.insert(.review(range), at: reviewPosition(in: chapter)) }
        steps += (1...practiceRounds).map(Step.practice)
        if let set = chapter.phrases { steps.append(.phrases(set)) }
        if let story = chapter.story { steps.append(.story(story)) }
        if let tasks = chapter.writing, !tasks.isEmpty { steps.append(.yourTurn(tasks)) }
        return steps
    }

    /// The four chapters before this one, from EC 5 on in every other chapter: each chapter is repeated twice,
    /// once soon after it and once a while later.
    public static func reviewRange(in chapter: Chapter) -> ClosedRange<Int>? {
        chapter.number >= 5 && chapter.number % 2 == 1 ? (chapter.number - 4)...(chapter.number - 1) : nil
    }

    /// Halfway through the new grammar: a few lessons after the last chapter, and a break from new things.
    static func reviewPosition(in chapter: Chapter) -> Int { (chapter.grammarPoints.count + 1) / 2 }

    /// A lesson for one step of a chapter. `earlier` are the chapters before it, for older rules to mix in.
    /// A story and your turn have no exercises.
    public static func lesson(chapter: Chapter, step: Int, seed: UInt64, learner: Learner = Learner(), earlier: [Chapter] = [],
                              vocabulary: Vocabulary, speaking: Bool = true) -> [Exercise] {
        let all = steps(for: chapter)
        let index = min(max(step, 0), all.count - 1)
        var generator = SeededGenerator(seed: seed)
        // Pictures are about words, so they never take the place of an item on the rule: one comes on top.
        let playable = chapter.exercises.filter { $0.type != nil && $0.type != .picture && (speaking || $0.stage < 3) }
        let older = earlier.flatMap(\.exercises).filter {
            $0.type != nil && $0.type != .picture && !($0.points ?? []).isEmpty && learner.points.isSuperset(of: $0.points ?? [])
        }
        var picker = Picker(learner: learner, vocabulary: vocabulary)
        var lesson: [Exercise]
        switch all[index] {
        case let .phrases(set):
            // Written in order, card by card: nothing to pick or shuffle.
            return set.exercises.filter { $0.type != nil && (speaking || $0.stage < 3) }
        case let .review(range):
            return lookBack(at: earlier.filter { range.contains($0.number) }, seed: seed, learner: learner,
                            vocabulary: vocabulary, speaking: speaking)
        case let .learn(point):
            let before = Set(chapter.grammarPoints.prefix { $0.id != point.id }.map(\.id))
            // No speaking while a point is new, but for one sentence at the very end.
            let quiet = playable.filter { $0.stage < 3 }
            let own = quiet.filter { !($0.points ?? []).isEmpty && before.isSuperset(of: $0.points ?? []) }
            // Nor by ear alone: a new rule wants to be seen first. The warm-up may ask that way.
            let pool = quiet.filter {
                $0.extra != true && $0.type != .heard && ($0.points ?? []).contains(point.id) && before.union([point.id]).isSuperset(of: $0.points ?? [])
            }.shuffled(using: &generator)

            var warmup: [Exercise] = []
            for source in own.isEmpty ? [older, older] : [own, older.isEmpty ? own : older] {
                let shuffled = source.shuffled(using: &generator)
                if let exercise = picker.best(shuffled, budget: 0, kinds: warmUp, avoiding: warmup.map(\.kind)) {
                    picker.take(exercise, into: &warmup)
                }
            }
            // First with help on screen, so that a wrong idea shows while the card is fresh.
            let bites = point.bites
            var main: [Exercise] = []
            for bite in 1...bites {
                let budget = Int((Double(maxNewWords * bite) / Double(bites)).rounded())
                main += picker.bite(from: pool.filter { $0.part == bite }, slots: slots(bites: bites), budget: budget, earlier: main)
            }
            // Then the test: whole sentences from all the bites, the short ones first.
            let spoken = playable.filter { $0.stage == 3 && $0.extra != true && ($0.points ?? []).contains(point.id) }
            var closing = picker.closing(from: pool, length: (bites > 2 ? 2 : 4) + (spoken.isEmpty ? 1 : 0))
            // The lesson ends on two sentences you haven't had, one on this rule and one on an older one, so that it ends
            // in using the rule, not in remembering. They take the place of closing sentences, repeated ones first.
            let asked = Set((warmup + main).compactMap(\.sentence))
            let unused = playable.filter {
                $0.stage < 3 && ($0.points ?? []).contains(point.id) && before.union([point.id]).isSuperset(of: $0.points ?? [])
            }.shuffled(using: &generator)
            // The rule that needs it most comes first.
            let shaky = older.filter { $0.type == .translate }.shuffled(using: &generator)
                .sorted { learner.strength[$0.points?.first ?? ""] ?? 0.6 < learner.strength[$1.points?.first ?? ""] ?? 0.6 }
            var last: [Exercise] = []
            for sources in [[unused, shaky], [shaky, own.filter { $0.type == .translate }, unused]] {
                _ = sources.contains { picker.unseen(from: $0, into: &last) }
            }
            // The lesson keeps its length.
            var spare = last.count
            for index in closing.indices.reversed() where spare > 0 && closing[index].sentence.map(asked.contains) == true {
                closing.remove(at: index)
                spare -= 1
            }
            closing.removeLast(min(spare, closing.count))
            let fresh = Set(picker.new)
            lesson = ramp(warmup, vocabulary) + main.filter { $0.phase == 0 }
            if let picture = picker.picture(first: fresh, seed: seed) { lesson = insert(picture, into: lesson, new: fresh, vocabulary: vocabulary) }
            // The words once more before you have to write them.
            if let match = matchRound(for: main + closing, first: fresh, vocabulary: vocabulary, seed: seed, id: "\(point.id).match") {
                lesson.append(match)
            }
            lesson += ramp(main.filter { $0.phase > 0 } + closing, vocabulary)
            lesson = apart(familiar(lesson, known: learner.words, vocabulary: vocabulary)) + ramp(last, vocabulary)
            let shown = Set(lesson.compactMap(\.sentence))
            if let aloud = picker.aloud(from: spoken.filter { $0.sentence.map(shown.contains) == true }, butNot: lesson.last?.sentence) {
                picker.take(aloud, into: &lesson)
            }
            return lesson
        case let .practice(round):
            // Round 1 covers every rule once and may bring a few new words, and you build or write as much as in the lessons;
            // round 2 is about writing and speaking: one sentence to read aloud, then some to say with only the English to go by.
            var targets = round == 1 ? [2, 2, 4, 4, 0] : [0, 2, 3, 4, 3]
            let budget = round == 1 ? 4 : 0
            let pool = playable.filter { round > 1 || $0.stage < 3 }.shuffled(using: &generator).first([.fill, .say])
            var mixedIn: [Exercise] = []
            for _ in 0..<3 {
                let shuffled = older.shuffled(using: &generator)
                if let exercise = picker.best(shuffled, budget: 0, kinds: recall.union([.spot]), avoiding: mixedIn.map(\.kind)) {
                    picker.take(exercise, into: &mixedIn)
                    targets[exercise.bucket] = max(0, targets[exercise.bucket] - 1)
                }
            }
            var main: [Exercise] = []
            if round == 1 {
                for point in chapter.grammarPoints where main.count < 9 {
                    let own = pool.filter { ($0.points ?? []).contains(point.id) }
                    // In the way that's still missing most, the easier one first.
                    for bucket in (0...3).sorted(by: { (targets[$0], -$0) > (targets[$1], -$1) }) {
                        guard let exercise = picker.best(own, budget: budget - picker.new.count, avoiding: main.map(\.kind), bucket: bucket) else { continue }
                        picker.take(exercise, into: &main)
                        targets[bucket] = max(0, targets[bucket] - 1)
                        break
                    }
                }
            }
            // Two of the chapter's longer sentences: to understand and to put together at first, later to write.
            let long = pool.filter { isLong($0, vocabulary) }
            for bucket in round == 1 ? [0, 2] : [2, 3] {
                if let exercise = picker.best(long, budget: budget - picker.new.count, bucket: bucket) {
                    picker.take(exercise, into: &main)
                    targets[bucket] = max(0, targets[bucket] - 1)
                }
            }
            for (bucket, target) in targets.enumerated() {
                for _ in 0..<target where main.count + mixedIn.count < practiceLength {
                    let left = budget - picker.new.count
                    let kinds = main.filter { $0.bucket == bucket }.map(\.kind)
                    if let exercise = picker.best(pool, budget: left, avoiding: kinds, bucket: bucket) ?? picker.best(pool, budget: left)
                        ?? picker.best(pool, budget: .max, perItem: .max) {
                        picker.take(exercise, into: &main)
                    }
                }
            }
            lesson = wordsFirst(ramp(main + mixedIn, vocabulary), known: learner.words, vocabulary: vocabulary)
            let fresh = Set(picker.new)
            if round == 1, let picture = picker.picture(first: fresh, seed: seed) {
                lesson = insert(picture, into: lesson, new: fresh, vocabulary: vocabulary)
            }
            return familiar(lesson, known: learner.words, vocabulary: vocabulary)
        case .story, .yourTurn:
            return []
        }
    }

    // MARK: - Tests

    /// How many questions a test on this many grammar points has, and how many hearts: every mistake costs one,
    /// and without hearts it's over.
    public static func testSize(points: Int) -> (questions: Int, hearts: Int) {
        let questions = min(20, max(8, 2 * points))
        return (questions, questions <= 10 ? 2 : questions <= 15 ? 3 : 4)
    }

    /// A test on the grammar you'd skip by jumping ahead: every point gets a form to pick or a mistake to find, and a
    /// sentence to build or write. With more than twenty points, it samples them evenly.
    public static func test(points: [GrammarPoint], chapters: [Chapter], seed: UInt64, learner: Learner, vocabulary: Vocabulary) -> [Exercise] {
        guard !points.isEmpty else { return [] }
        let questions = testSize(points: points.count).questions
        var generator = SeededGenerator(seed: seed)
        let ids = points.map(\.id)
        let count = min(ids.count, questions)
        let start = Int.random(in: 0..<ids.count, using: &generator)
        let sample = (0..<count).map { ids[(start + $0 * ids.count / count) % ids.count] }.shuffled(using: &generator)

        let last = chapters.lastIndex { chapter in chapter.grammarPoints.contains { ids.contains($0.id) } } ?? 0
        let reached = chapters.prefix(last + 1)
        let known = Set(reached.dropLast().flatMap { $0.grammarPoints.map(\.id) }).union(ids).union(learner.points)
        let recognise: Set<ExerciseKind> = [.pickForm, .chips, .spot], produce: Set<ExerciseKind> = [.build, .translate]
        let pool = reached.flatMap(\.exercises).filter {
            ($0.type.map(recognise.union(produce).contains) ?? false) && !($0.points ?? []).isEmpty && known.isSuperset(of: $0.points ?? [])
        }.shuffled(using: &generator)
        var picker = Picker(learner: learner, vocabulary: vocabulary)
        var picked: [Exercise] = []
        for round in 0..<8 {
            for (index, id) in sample.enumerated() where picked.count < questions {
                let own = pool.filter { $0.points?.first == id }
                let kinds = (index + round) % 2 == 0 ? recognise : produce
                let recent = picked.suffix(2).map(\.kind)
                let next = picker.best(own, budget: .max, perItem: .max, kinds: kinds, avoiding: recent)
                    ?? picker.best(own, budget: .max, perItem: .max, avoiding: recent)
                if let next { picker.take(next, into: &picked) }
            }
        }
        return familiar(picked, known: learner.words, vocabulary: vocabulary)
    }

    /// The review step of a chapter: one item each on as many rules of the chapters before as fit, the shakiest first,
    /// from picking a form to writing and speaking. Nothing here is just "what does it mean", or reading aloud.
    static func lookBack(at chapters: [Chapter], seed: UInt64, learner: Learner, vocabulary: Vocabulary, speaking: Bool) -> [Exercise] {
        guard !chapters.isEmpty else { return [] }
        var generator = SeededGenerator(seed: seed)
        // Rules you never practised in the app sit in the middle; a little luck makes a second go differ from the first.
        var strength: [String: Double] = [:]
        for point in chapters.flatMap(\.grammarPoints) {
            strength[point.id] = (learner.strength[point.id] ?? 0.6) + Double.random(in: 0..<0.2, using: &generator)
        }
        func shakiest(_ points: [String]) -> [String] { points.sorted { (strength[$0] ?? 1, $0) < (strength[$1] ?? 1, $1) } }
        // Two from every chapter, then the shakiest of all the others.
        var points = chapters.flatMap { shakiest($0.grammarPoints.map(\.id)).prefix(2) }
        let firsts = Set(points)
        points += shakiest(chapters.flatMap { $0.grammarPoints.map(\.id) }.filter { !firsts.contains($0) })
        points = points.prefix(lookBackLength).shuffled(using: &generator)

        let taught = learner.points.union(chapters.flatMap { $0.grammarPoints.map(\.id) })
        let say = speaking ? 4 : 3
        return goOver(points, in: chapters, taught: taught, buckets: [1, 1, 2, 3, 1, 2, 3, 2, 3, 1, say, 2, 3, say], using: &generator,
                      learner: learner, vocabulary: vocabulary, speaking: speaking)
    }

    /// One item on each of these rules in turn until the buckets are used up, along with the `given` items, in order from picking
    /// a form to writing and speaking.
    private static func goOver(_ points: [String], in chapters: [Chapter], taught: Set<String>, buckets: [Int], with given: [Exercise] = [],
                               using generator: inout SeededGenerator, learner: Learner, vocabulary: Vocabulary, speaking: Bool) -> [Exercise] {
        guard !points.isEmpty else { return [] }
        let pool = chapters.flatMap(\.exercises).filter {
            $0.type != nil && $0.bucket > 0 && $0.type != .heard && $0.type != .speak && (speaking || $0.stage < 3)
                && !($0.points ?? []).isEmpty && taught.isSuperset(of: $0.points ?? [])
        }.shuffled(using: &generator)
        var picker = Picker(learner: learner, vocabulary: vocabulary)
        var picked: [Exercise] = []
        for exercise in given { picker.take(exercise, into: &picked) }
        for (index, bucket) in buckets.enumerated() {
            let own = pool.filter { $0.points?.first == points[index % points.count] }
            let recent = picked.suffix(2).map(\.kind)
            // Words you know come first, since this is about the rules; if you jumped here, a few new ones may come along.
            var next: Exercise?
            for budget in [0, maxNewWords - picker.new.count] where next == nil {
                next = picker.best(own, budget: budget, avoiding: recent, bucket: bucket) ?? picker.best(own, budget: budget, avoiding: recent)
            }
            if next == nil {
                next = picker.best(pool, budget: 0, avoiding: recent, bucket: bucket) ?? picker.best(pool, budget: .max, perItem: .max)
            }
            if let next { picker.take(next, into: &picked) }
        }
        return familiar(ramp(picked, vocabulary), known: learner.words, vocabulary: vocabulary)
    }

    /// The kinds of item after each bite's cards: understand, recognise, assemble. Whole sentences wait for the end of the lesson.
    static func slots(bites: Int) -> [Int] { bites == 1 ? [0, 0, 1, 1, 2, 2] : [0, 1, 2] }

    /// From easy to hard, and whole sentences from short to long.
    static func ramp(_ items: [Exercise], _ vocabulary: Vocabulary) -> [Exercise] {
        func length(_ exercise: Exercise) -> Int {
            exercise.phase == 0 ? 0 : exercise.sentence.map { vocabulary.tokens(of: $0).count } ?? 0
        }
        return items.enumerated().sorted {
            ($0.element.rank, length($0.element), $0.offset) < ($1.element.rank, length($1.element), $1.offset)
        }.map(\.element)
    }

    /// The picture of a new word follows the sentences you only have to understand, once you've met the word. One of a word
    /// you know comes first of all.
    static func insert(_ picture: Exercise, into lesson: [Exercise], new: Set<String>, vocabulary: Vocabulary) -> [Exercise] {
        var items = lesson
        var place = 0
        if let word = picture.word, new.contains(word), let first = items.firstIndex(where: { vocabulary.lemmas(of: $0).contains(word) }) {
            place = first + 1
            while place < items.count, items[place].bucket == 0, items[place].part == items[first].part { place += 1 }
        }
        items.insert(picture, at: place)
        return items
    }

    /// Whatever needs a word waits for the item that brings it.
    static func wordsFirst(_ lesson: [Exercise], known: Set<String>, vocabulary: Vocabulary) -> [Exercise] {
        var known = known, out: [Exercise] = [], waiting: [Exercise] = []
        func isReady(_ exercise: Exercise) -> Bool {
            !exercise.needsEveryWord || vocabulary.lemmas(of: exercise).allSatisfy(known.contains)
        }
        for exercise in lesson {
            guard isReady(exercise) else { waiting.append(exercise); continue }
            out.append(exercise)
            known.formUnion(vocabulary.lemmas(of: exercise))
            out += waiting.filter(isReady)
            waiting.removeAll(where: isReady)
        }
        return out + waiting
    }

    /// Swaps tiles that don't belong, and that you've never met, for words you know.
    static func familiar(_ lesson: [Exercise], known: Set<String>, vocabulary: Vocabulary) -> [Exercise] {
        var met = known
        for exercise in lesson { met.formUnion(vocabulary.lemmas(of: exercise)) }
        let spare = lesson.compactMap(\.sentence).flatMap { vocabulary.tokens(of: $0).dropFirst() }
        var known = known
        return lesson.map { exercise in
            known.formUnion(vocabulary.lemmas(of: exercise))
            guard exercise.type == .build || exercise.type == .hear, var tiles = exercise.tiles, let sentence = exercise.sentence else { return exercise }
            let needed = Set(vocabulary.tokens(of: sentence))
            let phrases = known.filter { $0.contains(" ") }.flatMap { $0.lowercased().split(separator: " ").map(String.init) }
            for (index, tile) in tiles.enumerated() where !needed.contains(tile) {
                guard let word = vocabulary.entry(tile), !word.isName, !known.contains(word.lemma), !phrases.contains(tile.lowercased()) else { continue }
                let taken = Set(tiles.map { $0.lowercased() })
                let other = spare.first { token in
                    !taken.contains(token.lowercased()) && vocabulary.entry(token).map { $0.isName || known.contains($0.lemma) } ?? false
                }
                if let other { tiles[index] = other }
            }
            return tiles == exercise.tiles ? exercise : exercise.with(tiles: tiles)
        }
    }

    /// No sentence right after itself, when you've just seen the answer: one of the two changes places with a neighbour.
    static func apart(_ lesson: [Exercise]) -> [Exercise] {
        var items = lesson
        func same(_ a: Int, _ b: Int) -> Bool { items[a].sentence != nil && items[a].sentence == items[b].sentence }
        // Within a bite, past the picture, or among the whole sentences at the end, so nothing gets ahead of its card.
        func exchangeable(_ a: Int, _ b: Int) -> Bool {
            [items[a], items[b]].allSatisfy { $0.type != .match } && (items[a].points == nil || items[b].points == nil
                || (items[a].phase > 0 && items[b].phase > 0) || (items[a].points == items[b].points && items[a].part == items[b].part))
        }
        for index in items.indices.dropLast() where same(index, index + 1) {
            if index + 2 < items.count, !same(index, index + 2), exchangeable(index + 1, index + 2) {
                items.swapAt(index + 1, index + 2)
            } else if index > 1, !same(index - 2, index), !same(index - 1, index), exchangeable(index - 1, index),
                      items[index].stage == 2, items[index - 1].stage == 2 {  // no new words in either
                items.swapAt(index - 1, index)
            }
        }
        return items
    }

    /// Little words with too many meanings to pair up with one: they are learned in sentences.
    public static let unpaired: Set<String> = [
        "biti", "se", "u", "na", "za", "i", "a", "ne", "nije", "nisam", "me", "te", "ga", "ju", "nas", "vas", "ih", "mu", "joj", "nam", "vam",
        "im", "iz", "s", "sa", "od", "do", "mi²", "ti²", "je²", "te²", "se²", "past³", "notpast³",
        "li", "to²", "da²", "s²", "sa²", "ni", "kim",
    ]

    /// "Match the pairs": up to five words from these exercises with their meanings, this lesson's new words first.
    static func matchRound(for exercises: [Exercise], first: Set<String> = [], vocabulary: Vocabulary, seed: UInt64, id: String) -> Exercise? {
        var words: [Word] = []
        var lemmas: Set<String> = []
        var meanings: Set<String> = []
        for exercise in exercises {
            for word in vocabulary.words(of: exercise) where !word.isName && !unpaired.contains(word.lemma) {
                if lemmas.contains(word.lemma) || meanings.contains(word.brief) { continue }
                if Normalizer.folded(word.lemma) == Normalizer.folded(word.brief) { continue }
                lemmas.insert(word.lemma)
                meanings.insert(word.brief)
                words.append(word)
            }
        }
        guard words.count >= 4 else { return nil }
        var generator = SeededGenerator(seed: seed &+ 17)
        let shuffled = words.shuffled(using: &generator)
        let chosen = (shuffled.filter { first.contains($0.lemma) } + shuffled.filter { !first.contains($0.lemma) }).prefix(5)
        return Exercise(id: id, kind: ExerciseKind.match.rawValue, pairs: chosen.map { [$0.name, $0.brief] })
    }

    /// A question about one word with a picture. `naming` shows the picture and asks for the word; that needs three other words
    /// of its kind that you know, or it's asked the other way round.
    static func pictureQuestion(_ word: Word, naming: Bool, known: [Word], all: [Word], using generator: inout SeededGenerator) -> Exercise? {
        guard let picture = word.clearPicture else { return nil }
        let explain = "**\(word.name)** = \(word.brief)"
        let others = known.filter { $0.lemma != word.lemma && $0.kind == word.kind && !$0.looksLike(word) }.shuffled(using: &generator)
        if naming, others.count >= 3 {
            return Exercise(id: "word.\(word.lemma).name", kind: ExerciseKind.picture.rawValue, prompt: picture,
                            options: ([word] + others.prefix(3)).map(\.name).shuffled(using: &generator), answer: word.name,
                            explain: explain, word: word.lemma)
        }
        // Pictures speak for themselves, so words you haven't met may stand there too; better ones of the same kind.
        var choice = others
        let rest = all.filter { $0.lemma != word.lemma && !$0.looksLike(word) }.shuffled(using: &generator)
        for candidate in rest.filter({ $0.kind == word.kind }) + rest where choice.count < 3 {
            if !choice.contains(where: { $0.lemma == candidate.lemma }) { choice.append(candidate) }
        }
        guard choice.count >= 3 else { return nil }
        let pictures = [picture] + choice.prefix(3).compactMap(\.clearPicture)
        return Exercise(id: "word.\(word.lemma).picture", kind: ExerciseKind.picture.rawValue, prompt: word.name,
                        options: pictures.shuffled(using: &generator), answer: picture, explain: explain, word: word.lemma)
    }

    /// Grammar points whose review is due, most overdue first.
    public static func duePoints(chapters: [Chapter], memory: [String: MemoryState], now: Date) -> [String] {
        let known = Set(chapters.flatMap { $0.grammarPoints.map(\.id) })
        return memory
            .filter { known.contains($0.key) && $0.value.due <= now }
            .sorted { $0.value.due < $1.value.due }
            .map(\.key)
    }

    /// How many due rules one review takes on. A rule sticks better with one try on each of several days than with three on one.
    public static let reviewRules = 8

    /// How many of your earlier mistakes come back in one review.
    public static let reviewMistakes = 4

    /// A review across chapters: one item each on the rules that are due, most overdue first, then a second round.
    /// Nothing in that is just "what does it mean", or reading aloud. Your earlier mistakes, of any kind, take the place of
    /// items in the second round.
    public static func review(chapters: [Chapter], memory: [String: MemoryState], mistakes: [Exercise] = [], now: Date, seed: UInt64,
                              learner: Learner, vocabulary: Vocabulary, speaking: Bool = true) -> [Exercise] {
        let due = Array(duePoints(chapters: chapters, memory: memory, now: now).prefix(reviewRules))
        guard !due.isEmpty else { return [] }
        var generator = SeededGenerator(seed: seed)
        let say = speaking ? 4 : 3
        // At most three items on a rule: with one or two due, it's a short review.
        var buckets = Array([1, 2, 3, 2, 3, 1, 2, 3, say, 3, 2, say].prefix(max(6, 3 * due.count)))
        // Every due rule keeps its item. A mistake replaces the kind of item it is, so there's as much to write and say as before.
        let back = Array(mistakes.prefix(min(reviewMistakes, buckets.count - due.count)))
        for mistake in back {
            let own = min(max(mistake.bucket, 1), say)
            if let slot = buckets.indices.min(by: { (abs(buckets[$0] - own), -$0) < (abs(buckets[$1] - own), -$1) }) { buckets.remove(at: slot) }
        }
        // Points you were never taught stay out, even where a due one shares a sentence with them.
        return goOver(due, in: chapters, taught: learner.points.union(due), buckets: buckets, with: back, using: &generator,
                      learner: learner, vocabulary: vocabulary, speaking: speaking)
    }

    /// The mistakes to bring back in a review: only from earlier days, since today's have just been repeated. Half are the
    /// latest, half have waited longest, so none is forgotten.
    public static func earlierMistakes(chapters: [Chapter], progress: CourseProgress, now: Date, speaking: Bool = true,
                                       listening: Bool = true, calendar: Calendar = .current) -> [Exercise] {
        let today = calendar.startOfDay(for: now)
        let earlier = progress.mistakes.filter { $0.value < today }
        guard !earlier.isEmpty else { return [] }
        let found = chapters.flatMap { chapter in
            chapter.exercises.filter {
                earlier[$0.id] != nil && $0.type != nil && (speaking || $0.stage < 3) && (listening || $0.mode != .listen)
                    && progress.introducedPoints.isSuperset(of: $0.points ?? [])
            }
        }
        .sorted { (earlier[$0.id] ?? today, $0.id) > (earlier[$1.id] ?? today, $1.id) }
        guard found.count > reviewMistakes else { return found }
        return Array(found.prefix(reviewMistakes / 2) + found.suffix(reviewMistakes - reviewMistakes / 2))
    }
}

extension LessonPlanner {
    /// Practice for words you keep looking up: sentences with each of them, first to understand, then to build, then
    /// to write.
    public static func words(_ lemmas: [String], chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary, seed: UInt64,
                             speaking: Bool = true, listening: Bool = true) -> [Exercise] {
        var generator = SeededGenerator(seed: seed)
        let wanted = Set(lemmas)
        var pools: [String: [Exercise]] = [:]
        for exercise in taught(started(chapters, progress).flatMap(\.exercises), progress).shuffled(using: &generator) {
            // The gap is about a form, and mostly of another word.
            guard exercise.type != nil, ![.match, .picture, .fill].contains(exercise.type), speaking || exercise.mode != .speak,
                  listening || exercise.mode != .listen else { continue }
            for lemma in vocabulary.lemmas(of: exercise) where wanted.contains(lemma) { pools[lemma, default: []].append(exercise) }
        }
        var picker = Picker(learner: Learner(progress), vocabulary: vocabulary)
        var lesson: [Exercise] = []
        for bucket in [0, 2, 3] {
            for lemma in lemmas where lesson.count < practiceLength {
                let pool = pools[lemma] ?? []
                if let next = picker.best(pool, budget: 0, bucket: bucket) ?? picker.best(pool, budget: maxNewWords) {
                    picker.take(next, into: &lesson)
                }
            }
        }
        return lesson.enumerated().sorted { ($0.element.rank, $0.offset) < ($1.element.rank, $1.offset) }.map(\.element)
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

    /// Items made of words you have met (all items if that leaves too few).
    static func familiar(_ exercises: [Exercise], _ progress: CourseProgress, _ vocabulary: Vocabulary?) -> [Exercise] {
        guard let vocabulary else { return exercises }
        let familiar = exercises.filter { vocabulary.lemmas(of: $0).allSatisfy(progress.seenWords.contains) }
        return familiar.count >= 12 ? familiar : exercises
    }

    /// The 60-second speed round: quick recognition items from chapters you have started, one chapter's own first if you say which.
    public static func speedRound(chapters: [Chapter], chapter id: String? = nil, progress: CourseProgress, vocabulary: Vocabulary? = nil,
                                  seed: UInt64) -> [Exercise] {
        let quick: Set<ExerciseKind> = [.pickForm, .pickSentence, .chips, .spot]
        let pool = started(chapters, progress).flatMap(\.exercises).filter {
            ($0.type.map(quick.contains) ?? false)
                && ($0.type != .pickSentence || vocabulary?.canPick($0.sentence, known: progress.seenWords) ?? true)
        }
        var generator = SeededGenerator(seed: seed)
        let items = familiar(taught(pool, progress), progress, vocabulary).shuffled(using: &generator)
        let own = Set(chapters.first { $0.id == id }?.exercises.map(\.id) ?? [])
        return Array((items.filter { own.contains($0.id) } + items.filter { !own.contains($0.id) }).prefix(150))
    }

    /// Nouns for the gender game, one per dictionary form, from chapters you have started.
    public static func sortingWords(chapters: [Chapter], progress: CourseProgress, seed: UInt64) -> [Word] {
        var seen: Set<String> = []
        var words: [Word] = []
        let source = chapters.filter { progress.level($0.id) > 0 || $0.number <= 3 }
        for word in source.flatMap({ $0.words ?? [] }) where word.g != nil && !word.isName {
            if seen.insert(word.lemma).inserted { words.append(word) }
        }
        var generator = SeededGenerator(seed: seed)
        return words.shuffled(using: &generator)
    }

    /// A listening or speaking workout from chapters you have started.
    public static func practice(_ kind: PracticeKind, chapters: [Chapter], progress: CourseProgress, vocabulary: Vocabulary? = nil,
                                seed: UInt64, length: Int = 12) -> [Exercise] {
        let kinds: Set<ExerciseKind> = kind == .listening ? [.hear, .heard, .listen] : [.speak, .say]
        let pool = started(chapters, progress).flatMap(\.exercises).filter { exercise in
            guard exercise.type.map(kinds.contains) ?? false else { return false }
            // Without the Croatian on screen, you can only say words you've met.
            return exercise.type != .say || vocabulary?.lemmas(of: exercise).allSatisfy(progress.seenWords.contains) ?? false
        }
        var generator = SeededGenerator(seed: seed)
        return Array(familiar(taught(pool, progress), progress, vocabulary).shuffled(using: &generator).prefix(length))
            .sorted { $0.rank < $1.rank }
    }

    /// Practice for one grammar point, easiest items first.
    public static func point(_ pointID: String, chapters: [Chapter], seed: UInt64, learner: Learner,
                             vocabulary: Vocabulary, speaking: Bool = true) -> [Exercise] {
        let pool = chapters.flatMap(\.exercises)
            .filter { $0.type != nil && $0.type != .picture && (speaking || $0.stage < 3) && ($0.points ?? []).contains(pointID) }
        var generator = SeededGenerator(seed: seed)
        var picker = Picker(learner: learner, vocabulary: vocabulary)
        return familiar(picker.pick(from: pool.shuffled(using: &generator), shares: reviewMix, length: reviewLength, cover: [pointID]),
                        known: learner.words, vocabulary: vocabulary)
    }
}

private extension [Exercise] {
    /// These kinds before the others, so they win where several items fit equally well.
    func first(_ kinds: Set<ExerciseKind>) -> [Exercise] {
        filter { $0.type.map(kinds.contains) ?? false } + filter { !($0.type.map(kinds.contains) ?? false) }
    }
}

/// Picks a lesson's items one by one and keeps track of what you've met on the way.
struct Picker {
    var known: Set<String>
    let vocabulary: Vocabulary
    /// Words met for the first time in this lesson, in order.
    private(set) var new: [String] = []
    /// How often each word and sentence has come up in this lesson.
    private var wordCount: [String: Int] = [:]
    private var used: [String: Int] = [:]
    private var taken: Set<String> = []
    private let practised: Set<String>

    init(learner: Learner, vocabulary: Vocabulary) {
        known = learner.words
        practised = learner.sentences
        self.vocabulary = vocabulary
    }

    func newWords(_ exercise: Exercise) -> [String] {
        vocabulary.lemmas(of: exercise).filter { !known.contains($0) }
    }

    /// Producing a sentence, or finding the mistake in it, needs every word known; recognising it may bring a few new ones.
    /// "What does this mean?" is for sentences with a new word. Once you know them all, you'd guess it from two or three, so
    /// it's the other way round: the English, and close Croatian sentences to pick from.
    func fits(_ exercise: Exercise, budget: Int, perItem: Int = 3) -> Bool {
        let count = newWords(exercise).count
        if exercise.needsEveryWord && count > 0 { return false }
        if exercise.type == .pickSentence { return vocabulary.canPick(exercise.sentence, known: known) }
        if exercise.type == .meaning && count == 0 && vocabulary.canPick(exercise.sentence, known: known) { return false }
        if exercise.needsEveryWord { return true }
        return count <= min(max(budget, 0), perItem)
    }

    /// Whether the sentence hasn't come up in this lesson yet.
    func fresh(_ exercise: Exercise) -> Bool {
        exercise.sentence.map { used[$0] == nil } ?? true
    }

    mutating func take(_ exercise: Exercise, into picked: inout [Exercise]) {
        let words = newWords(exercise)
        new += words
        known.formUnion(words)
        taken.insert(exercise.id)
        if let sentence = exercise.sentence { used[sentence, default: 0] += 1 }
        for lemma in vocabulary.lemmas(of: exercise) { wordCount[lemma, default: 0] += 1 }
        picked.append(exercise)
    }

    /// One word and its picture. A word that is new in this lesson: "Which of these is pas?", with four pictures. One from
    /// earlier: its picture, and four words to choose from, which is harder.
    func picture(first: Set<String>, seed: UInt64) -> Exercise? {
        var generator = SeededGenerator(seed: seed &+ 29)
        let met = vocabulary.pictures.filter { known.contains($0.lemma) }
        if let word = met.filter({ first.contains($0.lemma) }).randomElement(using: &generator) {
            return LessonPlanner.pictureQuestion(word, naming: false, known: met, all: vocabulary.pictures, using: &generator)
        }
        guard let word = met.randomElement(using: &generator) else { return nil }
        return LessonPlanner.pictureQuestion(word, naming: true, known: met, all: vocabulary.pictures, using: &generator)
    }

    /// The most useful item: a sentence that hasn't come up in this lesson, another kind of task than the last ones,
    /// a sentence you've never practised, and few new words.
    func best(_ pool: [Exercise], budget: Int, perItem: Int = 3, kinds: Set<ExerciseKind>? = nil, avoiding: [String] = [],
              bucket: Int? = nil) -> Exercise? {
        var winner: (exercise: Exercise, score: (Int, Int, Int, Int))?
        for exercise in pool {
            if let bucket, exercise.bucket != bucket { continue }
            if let kinds, !(exercise.type.map(kinds.contains) ?? false) { continue }
            guard !taken.contains(exercise.id), fits(exercise, budget: budget, perItem: perItem) else { continue }
            let sentence = exercise.sentence ?? exercise.id
            let score = (used[sentence] ?? 0, avoiding.contains(exercise.kind) ? 1 : 0, practised.contains(sentence) ? 1 : 0,
                         max(0, newWords(exercise).count - 2))
            if let best = winner?.score, !(score < best) { continue }
            winner = (exercise, score)
        }
        return winner?.exercise
    }

    /// The items that follow one bite's cards, from understanding to typing a word. After picking the new form you type it; a later
    /// bite asks in other ways than the `earlier` ones.
    mutating func bite(from pool: [Exercise], slots: [Int], budget: Int, earlier: [Exercise] = []) -> [Exercise] {
        let pool = pool.first([.fill])
        var picked: [Exercise] = []
        for bucket in slots {
            let kinds = (earlier + picked).filter { $0.bucket == bucket }.map(\.kind)
            let left = budget - new.count
            // If you jumped here, many words are new: then recognising comes first, however many it takes.
            let next = best(pool, budget: left, avoiding: kinds, bucket: bucket) ?? best(pool, budget: left, avoiding: kinds)
                ?? best(pool, budget: .max, perItem: .max, avoiding: kinds, bucket: bucket)
                ?? best(pool, budget: .max, perItem: .max, avoiding: kinds)
            if let next { take(next, into: &picked) }
        }
        return picked.enumerated().sorted { ($0.element.rank, $0.offset) < ($1.element.rank, $1.offset) }.map(\.element)
    }

    /// Whole sentences to write at the end, from every bite, first those with new words that came up only once. Where there are too
    /// few, something to put together takes their place.
    mutating func closing(from pool: [Exercise], length: Int) -> [Exercise] {
        var picked: [Exercise] = []
        for _ in 0..<length {
            var winner: (exercise: Exercise, score: (Int, Int, Int, Int, Int, Int))?
            for exercise in pool where (exercise.stage == 2 || exercise.type == .build) && !taken.contains(exercise.id) && fits(exercise, budget: 0) {
                let again = picked.contains { $0.sentence != nil && $0.sentence == exercise.sentence } ? 1 : 0
                let rare = vocabulary.lemmas(of: exercise).filter { new.contains($0) && (wordCount[$0] ?? 0) < 2 }.count
                let score = (again, exercise.phase == 1 ? 0 : 1, picked.filter { $0.part == exercise.part }.isEmpty ? 0 : 1, -rare,
                             picked.filter { $0.kind == exercise.kind }.count, exercise.sentence.flatMap { used[$0] } ?? 0)
                if let best = winner?.score, !(score < best) { continue }
                winner = (exercise, score)
            }
            guard let winner else { break }
            take(winner.exercise, into: &picked)
        }
        return picked
    }

    /// A whole sentence this lesson hasn't had, with words you know, the first in the pool that does best: one you've never
    /// practised, and to translate rather than to write down by ear.
    mutating func unseen(from pool: [Exercise], into picked: inout [Exercise]) -> Bool {
        func score(_ exercise: Exercise) -> (Int, Int) {
            (exercise.sentence.map { practised.contains($0) } == true ? 1 : 0, exercise.type == .translate ? 0 : 1)
        }
        let whole = pool.filter {
            ($0.type == .translate || $0.type == .listen) && !taken.contains($0.id) && fresh($0) && fits($0, budget: 0)
        }
        guard let best = whole.min(by: { score($0) < score($1) }) else { return false }
        take(best, into: &picked)
        return true
    }

    /// A sentence from this lesson to say: with only the English to go by if there is one, else to read aloud. The longest one.
    func aloud(from pool: [Exercise], butNot last: String?) -> Exercise? {
        func length(_ exercise: Exercise) -> Int { exercise.sentence.map { vocabulary.tokens(of: $0).count } ?? 0 }
        let met = pool.filter { exercise in exercise.sentence.map { used[$0] != nil && $0 != last } ?? false }
        for kind in [ExerciseKind.say, .speak] {
            if let best = met.filter({ $0.type == kind }).max(by: { length($0) < length($1) }) { return best }
        }
        return nil
    }

    /// Fills a review bucket by bucket, each sentence at most once, easier buckets first.
    mutating func pick(from pool: [Exercise], shares: [Double], length: Int, cover: [String] = []) -> [Exercise] {
        guard length > 0 else { return [] }
        var picked: [Exercise] = []
        let targets = shares.map { Int(($0 * Double(length)).rounded()) }
        func allowed(_ exercise: Exercise, _ picker: Picker) -> Bool {
            !picker.taken.contains(exercise.id) && picker.fits(exercise, budget: .max, perItem: .max)
        }
        // Cover each listed grammar point once, in an easy bucket, so later items build on it.
        for point in cover where picked.count < length {
            let match = pool.first { ($0.points ?? []).contains(point) && $0.bucket <= 1 && fresh($0) && allowed($0, self) }
            if let match { take(match, into: &picked) }
        }
        for bucket in 0..<targets.count {
            for exercise in pool where picked.count < length && exercise.bucket == bucket {
                if picked.filter({ $0.bucket == bucket }).count >= targets[bucket] { break }
                if fresh(exercise) && allowed(exercise, self) { take(exercise, into: &picked) }
            }
        }
        // Not enough? Top up with anything allowed, then allow a sentence twice.
        for exercise in pool where picked.count < length && fresh(exercise) && allowed(exercise, self) {
            take(exercise, into: &picked)
        }
        for exercise in pool where picked.count < length && allowed(exercise, self) {
            take(exercise, into: &picked)
        }
        return picked.sorted { $0.rank < $1.rank }
    }
}
