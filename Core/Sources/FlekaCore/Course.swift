import Foundation

/// One Easy Croatian chapter as the app plays it (content/chapters/*.json).
public struct Chapter: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public let number: Int
    public let title: String
    public let unit: Int
    public let unitName: String?
    public let ecUrl: String?
    public let grammarPoints: [GrammarPoint]
    public let tip: TipCard?
    public let sentences: [Sentence]
    public let exercises: [Exercise]
    public let forms: [String: [[String]]]?
    /// English meanings for the word forms this chapter introduces.
    public let words: [Word]?
    /// Free-writing tasks, checked by the writing grader.
    public let writing: [WritingPrompt]?

    public func sentence(_ id: String?) -> Sentence? {
        guard let id else { return nil }
        return sentences.first { $0.id == id }
    }

    public var lexicon: FormLexicon { FormLexicon(forms ?? [:]) }
}

public struct GrammarPoint: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public let title: String
    public let terms: [String]?
    /// One to three short lines, shown right before the point's first exercise.
    public let intro: [String]?
    /// A small table of examples for the intro, two or three columns.
    public let table: [[String]]?
    /// A sentence id to play under the intro.
    public let example: String?
    /// The short teaching sequence: 2 to 4 cards shown before the point's first exercise.
    public let teach: [TeachCard]?
    /// The rule in one line, shown after a mistake.
    public let rule: String?
}

/// One screen of teaching. Text may mark the part that matters with **bold**.
public struct TeachCard: Codable, Sendable, Equatable {
    public let title: String?
    public let text: [String]
    public let table: [[String]]?
    /// Sentence ids to show and play.
    public let examples: [String]?
    /// A quick check at the end of the card.
    public let question: TeachQuestion?
}

public struct TeachQuestion: Codable, Sendable, Equatable {
    public let prompt: String
    public let en: String?
    public let options: [String]
    public let answer: String
    public let explain: String
}

/// A word form with its dictionary form and English meaning.
public struct Word: Codable, Sendable, Equatable, Hashable {
    public let form: String
    public let lemma: String
    public let en: String
    /// Gender of a noun: "f", "m" or "n"; nil for other words.
    public let g: String?
}

/// A short writing task: a few sentences of your own, checked by the grader.
public struct WritingPrompt: Codable, Sendable, Identifiable, Equatable, Hashable {
    public let id: String
    /// What to write, in English.
    public let task: String
    /// Croatian words or patterns to use.
    public let hint: [String]?
    /// One good answer, for when there is no grader.
    public let example: String
    public let points: [String]?
}

public struct TipCard: Codable, Sendable, Equatable {
    public let title: String
    public let paragraphs: [String]
    public let table: TipTable?
    public let examples: [String]?
}

public struct TipTable: Codable, Sendable, Equatable {
    public let head: [String]
    public let rows: [[String]]
}

public struct Sentence: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public let hr: String
    public let en: String
    public let audio: AudioHint?
}

public struct AudioHint: Codable, Sendable, Equatable {
    public let priority: Int?
    public let voice: String?
    public let skip: Bool?
}

public enum ExerciseKind: String, Codable, Sendable {
    case pickForm, chips, build, translate, listen, speak, meaning, hear, match, spot, clitic, transform, aspect, grid, dialogue, write
}

public struct Exercise: Codable, Sendable, Identifiable, Equatable {
    public let id: String
    public let kind: String
    public let points: [String]?
    public let sentence: String?
    public let prompt: String?
    public let en: String?
    public let options: [String]?
    public let answer: String?
    public let answers: [String]?
    public let tiles: [String]?
    public let explain: String?
    /// Match exercises: [Croatian, English] pairs.
    public let pairs: [[String]]?

    public init(id: String, kind: String, points: [String]? = nil, sentence: String? = nil, prompt: String? = nil,
                en: String? = nil, options: [String]? = nil, answer: String? = nil, answers: [String]? = nil,
                tiles: [String]? = nil, explain: String? = nil, pairs: [[String]]? = nil) {
        self.id = id
        self.kind = kind
        self.points = points
        self.sentence = sentence
        self.prompt = prompt
        self.en = en
        self.options = options
        self.answer = answer
        self.answers = answers
        self.tiles = tiles
        self.explain = explain
        self.pairs = pairs
    }

    /// nil for kinds this build doesn't know yet, so newer content packs still load.
    public var type: ExerciseKind? { ExerciseKind(rawValue: kind) }

    public var acceptedAnswers: [String] {
        if let answers, !answers.isEmpty { return answers }
        return answer.map { [$0] } ?? []
    }
}

/// Fills the "___" gap in a prompt such as "Ana čita knjig___."
public enum Blank {
    public static let marker = "___"

    /// The prompt with the gap filled, and the whole word that now contains the filler.
    public static func fill(_ prompt: String, with filler: String) -> (sentence: String, word: String) {
        guard let range = prompt.range(of: marker) else { return (prompt, filler) }
        let sentence = prompt.replacingCharacters(in: range, with: filler)
        let before = prompt[..<range.lowerBound]
        let after = prompt[range.upperBound...]
        let stem = before.reversed().prefix { $0.isLetter }.reversed()
        let tail = after.prefix { $0.isLetter }
        return (sentence, String(stem) + filler + String(tail))
    }
}
