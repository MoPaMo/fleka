import Foundation

/// A word you tapped in a lesson to see what it means.
public struct WordLookup: Codable, Sendable, Equatable {
    /// The days you looked it up, oldest first.
    public var days: [String] = []
    /// The sentence you last looked it up in.
    public var sentence: String?
    /// Days since then on which you knew it without looking.
    public var knownDays: [String] = []

    public init() {}

    /// Needed again on another day: it hasn't stuck.
    public var isWeak: Bool { days.count >= 2 }
}

/// A looked-up word as the list shows it.
public struct LookedUpWord: Sendable, Equatable, Identifiable {
    public let word: Word
    public let lookup: WordLookup
    public let sentence: Sentence?

    public var id: String { word.lemma }
}

extension CourseProgress {
    /// Days on which you have to know a word without looking before it leaves the list.
    static let daysToKnowAWord = 2

    /// Files the words you looked up, or got wrong because you used another word, and those you knew without looking.
    mutating func bookWords(_ summary: LessonSummary, today: String) {
        var needed = summary.lookups
        for attempt in summary.attempts where !attempt.right {
            for finding in attempt.findings where finding.cause == .word || attempt.exercise.type == .picture {
                if let key = finding.key, case let .word(lemma) = SpotKey(key) { needed[lemma] = attempt.exercise.sentence ?? "" }
            }
        }
        for (lemma, sentence) in needed where !LessonPlanner.unpaired.contains(lemma) {
            var entry = lookups[lemma] ?? WordLookup()
            if entry.days.last != today { entry.days.append(today) }
            if !sentence.isEmpty || entry.sentence == nil { entry.sentence = sentence }
            entry.knownDays = []
            lookups[lemma] = entry
        }
        let known = Set(summary.attempts.filter(\.right).flatMap(\.tested))
        for (lemma, entry) in lookups where needed[lemma] == nil && known.contains(SpotKey.word(lemma).raw) {
            guard entry.days.last != today, entry.knownDays.last != today else { continue }
            var updated = entry
            updated.knownDays.append(today)
            lookups[lemma] = updated.knownDays.count >= CourseProgress.daysToKnowAWord ? nil : updated
        }
    }

    /// The words you looked up, the ones you needed on most days first, then the latest.
    public func lookedUpWords(chapters: [Chapter]) -> [LookedUpWord] {
        var words: [String: Word] = [:]
        for word in chapters.flatMap({ $0.words ?? [] }) where words[word.lemma] == nil { words[word.lemma] = word }
        let list = lookups.compactMap { lemma, lookup -> LookedUpWord? in
            guard let word = words[lemma] else { return nil }
            var sentence = lookup.sentence.flatMap { id in chapters.lazy.compactMap { $0.sentence(id) }.first }
            if sentence == nil {  // missed in a picture question: the first sentence it came up in
                let forms = Set(chapters.lazy.flatMap { $0.words ?? [] }.filter { $0.lemma == lemma }.map(\.form))
                sentence = chapters.lazy.flatMap(\.sentences).first {
                    Normalizer.displayTokens($0.hr).contains { forms.contains($0.lowercased()) }
                }
            }
            return LookedUpWord(word: word, lookup: lookup, sentence: sentence)
        }
        return list.sorted { a, b in
            (b.lookup.days.count, b.lookup.days.last ?? "", a.id) < (a.lookup.days.count, a.lookup.days.last ?? "", b.id)
        }
    }

    /// The words as Anki imports them: Croatian, English, and an example with its translation, separated by tabs.
    public static func ankiText(_ words: [LookedUpWord]) -> String {
        words.map { [$0.word.entry, $0.word.en, $0.sentence?.hr ?? "", $0.sentence?.en ?? ""].joined(separator: "\t") }
            .joined(separator: "\n")
    }
}
