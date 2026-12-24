import Foundation

/// What the learning widgets draw from: words and quick questions out of what you've covered, never beyond it.
/// The app fills it as you leave; the widgets pick from it by themselves for days.
public struct WidgetDeck: Codable, Sendable, Equatable {
    /// A word you've met, with a sentence you've practised that uses it.
    public struct Vocab: Codable, Sendable, Equatable {
        /// The dictionary form: "pas", "pisati (piše)".
        public let word: String
        public let meaning: String
        /// "masculine", "feminine" or "neuter" for a noun.
        public let gender: String?
        public let example: String?
        public let translation: String?
        /// You had to look it up, so it comes round more often.
        public let weak: Bool

        public init(word: String, meaning: String, gender: String? = nil, example: String? = nil,
                    translation: String? = nil, weak: Bool = false) {
            self.word = word
            self.meaning = meaning
            self.gender = gender
            self.example = example
            self.translation = translation
            self.weak = weak
        }
    }

    /// A sentence with a gap, and the forms to pick from.
    public struct Quiz: Codable, Sendable, Equatable, Identifiable {
        public let id: String
        public let prompt: String
        public let meaning: String
        public let options: [String]
        public let answer: String
        /// The options are endings, "-u", not whole words.
        public let endings: Bool
        public let explain: String?

        public init(id: String, prompt: String, meaning: String, options: [String], answer: String,
                    endings: Bool = false, explain: String? = nil) {
            self.id = id
            self.prompt = prompt
            self.meaning = meaning
            self.options = options
            self.answer = answer
            self.endings = endings
            self.explain = explain
        }

        /// The sentence with the right form in it.
        public var solved: String { Blank.fill(prompt, with: answer).sentence }
        public func label(_ option: String) -> String { endings ? "-" + option : option }
    }

    static let maxQuizzes = 40, maxMissed = 20
    private static let genders = ["m": "masculine", "f": "feminine", "n": "neuter"]

    public var words: [Vocab]
    public var quizzes: [Quiz]

    public init(words: [Vocab] = [], quizzes: [Quiz] = []) {
        self.words = words
        self.quizzes = quizzes
    }

    public init(_ progress: CourseProgress, chapters: [Chapter], vocabulary: Vocabulary, now: Date,
                calendar: Calendar = .current) {
        let finished = chapters.filter { progress.isPractised($0) }
        let covered = progress.seenSentences.union(finished.flatMap { $0.sentences.map(\.id) })
        self.init(words: WidgetDeck.wordsMet(progress, chapters: chapters, covered: covered, vocabulary: vocabulary),
                  quizzes: WidgetDeck.questions(progress, chapters: chapters, finished: Set(finished.map(\.id)),
                                        day: CourseProgress.day(now, calendar)))
    }

    /// Words you've met, each with the shortest covered sentence that has it.
    private static func wordsMet(_ progress: CourseProgress, chapters: [Chapter], covered: Set<String>,
                              vocabulary: Vocabulary) -> [Vocab] {
        var examples: [String: Sentence] = [:]
        var lengths: [String: Int] = [:]
        for sentence in chapters.flatMap(\.sentences) where covered.contains(sentence.id) && sentence.hr.count <= 36 {
            let length = Normalizer.displayTokens(sentence.hr).count
            guard length > 1 else { continue }
            for lemma in vocabulary.lemmas(in: sentence.hr, senses: sentence.senses) where length < lengths[lemma, default: .max] {
                examples[lemma] = sentence
                lengths[lemma] = length
            }
        }
        let met = progress.seenWords.union(progress.lookups.keys)
        var listed: Set<String> = []
        return chapters.flatMap { $0.words ?? [] }.compactMap { word -> Vocab? in
            // Names need no learning, and "i", "u" or "ne" make a poor word of the day.
            guard met.contains(word.lemma), !word.isName, word.name.count > 2, listed.insert(word.lemma).inserted else { return nil }
            let example = examples[word.lemma]
            return Vocab(word: word.entry, meaning: word.en.count <= 28 ? word.en : word.brief,
                         gender: word.g.flatMap { genders[$0] }, example: example?.hr, translation: example?.en,
                         weak: progress.lookups[word.lemma] != nil)
        }
    }

    /// Forms to pick from covered sentences: the ones you last got wrong first, then a fresh mix each day.
    private static func questions(_ progress: CourseProgress, chapters: [Chapter], finished: Set<String>, day: String) -> [Quiz] {
        var found: [Quiz] = []
        for chapter in chapters {
            for exercise in chapter.exercises where exercise.type == .pickForm || exercise.type == .chips {
                guard let points = exercise.points, points.allSatisfy({ progress.introducedPoints.contains($0) }),
                      finished.contains(chapter.id) || progress.mistakes[exercise.id] != nil
                          || progress.seenSentences.contains(exercise.sentence ?? ""),
                      let prompt = exercise.prompt, let meaning = exercise.en, let options = exercise.options,
                      let answer = exercise.acceptedAnswers.first, options.contains(answer) else { continue }
                found.append(Quiz(id: exercise.id, prompt: prompt, meaning: meaning, options: options, answer: answer,
                                  endings: exercise.type == .chips, explain: exercise.explain))
            }
        }
        let missed = found.filter { progress.mistakes[$0.id] != nil }
            .sorted { progress.mistakes[$0.id, default: .distantPast] > progress.mistakes[$1.id, default: .distantPast] }
        let others = found.filter { progress.mistakes[$0.id] == nil }
            .sorted { CourseProgress.stableHash(day + $0.id) < CourseProgress.stableHash(day + $1.id) }
        return Array((Array(missed.prefix(maxMissed)) + others).prefix(maxQuizzes))
    }

    /// The word for a day, picked by a hash of the day and the word, so meeting new words rarely changes today's.
    /// Words you had to look up come up about three times as often.
    public func word(on day: String) -> Vocab? {
        func rank(_ vocab: Vocab) -> Int { CourseProgress.stableHash(day + vocab.word) / (vocab.weak ? 3 : 1) }
        return words.min { rank($0) < rank($1) }
    }
}

/// Where you are in the quiz widget. The widget keeps it; the app never sees it.
public struct QuizState: Codable, Sendable, Equatable {
    public private(set) var day = ""
    /// The question on screen, and what you tapped.
    public private(set) var current: String?
    public private(set) var picked: String?
    /// Questions answered, so each comes round again only when you've done them all.
    public private(set) var answered: [String] = []
    /// Right answers today.
    public private(set) var right = 0

    public init() {}

    /// The question to show: the one you're on, or else the next you haven't answered.
    public mutating func show(_ deck: WidgetDeck, day: String) -> WidgetDeck.Quiz? {
        if self.day != day {
            self.day = day
            current = nil
            picked = nil
            right = 0
        }
        if let current, let quiz = deck.quizzes.first(where: { $0.id == current }) { return quiz }
        var next = deck.quizzes.first { !answered.contains($0.id) }
        if next == nil {
            answered = []
            next = deck.quizzes.first
        }
        current = next?.id
        picked = nil
        return next
    }

    /// Your answer to the question on screen. Only the first tap counts.
    public mutating func answer(_ option: String, to id: String, in deck: WidgetDeck) {
        guard picked == nil, id == current, let quiz = deck.quizzes.first(where: { $0.id == id }),
              quiz.options.contains(option) else { return }
        picked = option
        if option == quiz.answer { right += 1 }
        answered.append(id)
        if answered.count > 200 { answered.removeFirst(answered.count - 200) }
    }

    public mutating func next() {
        guard picked != nil else { return }
        current = nil
        picked = nil
    }
}
