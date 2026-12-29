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
    /// A short story in the chapter's words and grammar: its last step.
    public var story: Story?
    /// Set phrases that get you by, as a step of their own before the story.
    public var phrases: PhraseSet? = nil

    public func sentence(_ id: String?) -> Sentence? {
        guard let id else { return nil }
        return sentences.first { $0.id == id }
    }

    public var lexicon: FormLexicon { FormLexicon(chapters: [self]) }

    /// The words you choose from, by tapping: the options, the right one, and the grammar point they're about.
    var choices: [(options: [String], answer: String, point: String)] {
        var out: [(options: [String], answer: String, point: String)] = []
        for point in grammarPoints {
            for question in (point.teach ?? []).compactMap(\.question) { out.append((question.options, question.answer, point.id)) }
        }
        for exercise in exercises {
            guard let point = exercise.points?.first, let answer = exercise.acceptedAnswers.first else { continue }
            switch exercise.type {
            case .pickForm?, .ask?: out.append((exercise.options ?? [], answer, point))
            case .chips?:
                let word = { Blank.fill(exercise.prompt ?? "", with: $0).word }
                out.append(((exercise.options ?? []).map(word), word(answer), point))
            case .build?: out.append((exercise.tiles ?? [], answer, point))
            default: continue
            }
        }
        return out
    }
}

/// Phrases learned whole. They're kept apart from the chapter's sentences and exercises, so that nothing else draws on them.
public struct PhraseSet: Codable, Sendable, Equatable {
    /// Holds the title and the cards. It isn't one of the chapter's grammar points, and no review asks for it.
    public let point: GrammarPoint
    public let sentences: [Sentence]
    public let exercises: [Exercise]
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
    /// What you can do afterwards, as "Say what you're reading."
    public let goal: String?

    /// A point is taught in bites: a card or two, then practice on just that.
    public var bites: Int { (teach ?? []).map(\.part).max() ?? 1 }

    /// The cards of the bites after `seen`, up to `bite`.
    public func cards(after seen: Int, upTo bite: Int) -> [TeachCard] {
        (teach ?? []).filter { $0.part > seen && $0.part <= bite }
    }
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
    /// How German does the same thing.
    public let compare: String?
    /// The bite this card belongs to; nil is the first.
    public let bite: Int?
    /// "In detail", below the question: reasons, exceptions, and how people really say it. You can go on without it.
    public let more: [Detail]?

    public var part: Int { bite ?? 1 }

    /// A heading with a few lines, a table, or both.
    public struct Detail: Codable, Sendable, Equatable {
        public let title: String
        public let text: [String]?
        public let table: [[String]]?
        /// The table's first row names its columns.
        public let head: Bool?
    }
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
    /// The dictionary entry with the form worth learning, as "pisati (piše)", where that differs from the lemma.
    public let show: String?
    /// Its picture, by file name.
    public var pic: String? = nil
    /// Set if the picture says it all without the word beside it: the kind of thing it shows, as "animal". Pictures of one
    /// kind stand beside each other in a question, unless they are too alike: those share a second name, as "place/water".
    public var group: String? = nil
    /// Which letter of the entry is stressed, if that isn't in the first syllable.
    public var stress: Int? = nil

    /// The picture, if it can stand for the word.
    public var clearPicture: String? { group == nil ? nil : pic }
    /// The dictionary form as people write it. A second meaning has its own lemma: mi² is "to me", not "we".
    public var name: String { lemma.trimmingCharacters(in: ["²", "³"]) }
    var kind: Substring? { group?.prefix { $0 != "/" } }
    func looksLike(_ other: Word) -> Bool { group == other.group && group?.contains("/") == true }

    /// What a word card prints.
    public var entry: String { show ?? name }
    /// Ana, Goran: recognised without a word card.
    public var isName: Bool { en == "a name" }
    /// The meaning without remarks, short enough for a button: "here", not "here (to this place)".
    public var brief: String {
        var text = en.prefix { $0 != "(" && $0 != ";" }
        if text.count > 18, let comma = text.firstIndex(of: ",") { text = text[..<comma] }
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? en : trimmed
    }

    public init(form: String, lemma: String, en: String, g: String? = nil, show: String? = nil) {
        self.form = form
        self.lemma = lemma
        self.en = en
        self.g = g
        self.show = show
    }
}

/// A few lines with Fleka, Ana, Ivan and Grandma, a question here and there, and a picture before and after.
public struct Story: Codable, Sendable, Equatable {
    public let title: String
    public let en: String
    public let lines: [StoryLine]
    /// The picture of where it starts. It gives none of the answers away.
    public var scene: String? = nil
    /// The picture of how it turned out, for after the last question.
    public var ending: String? = nil
    /// The two things to do after the last line.
    public var gaps: StoryGaps? = nil
    public var order: StoryOrder? = nil

    /// Screens of the story: its lines, then the tasks after them.
    public var steps: Int { lines.count + (gaps == nil ? 0 : 1) + (order == nil ? 0 : 1) }
    /// Everything you answer, on a line or after the last one.
    public var questions: Int { lines.filter(\.hasTask).count + steps - lines.count }
}

/// Sentences with one word missing each, and the words to fill them from.
public struct StoryGaps: Codable, Sendable, Equatable {
    public struct Sentence: Codable, Sendable, Equatable {
        public let before: String
        public let answer: String
        public let after: String
    }
    public let sentences: [Sentence]
    public let bank: [String]
}

/// Things the story said, to put back in its order.
public struct StoryOrder: Codable, Sendable, Equatable {
    public let events: [String]
    public let shown: [String]
}

public struct StoryLine: Codable, Sendable, Equatable, Identifiable {
    public let id: String
    public let hr: String
    public let en: String
    /// ana, ivan, baka, fleka, goran, ivana, luka, marko, petra, djed, maja, mama, tata, josip or nika; nil is the narrator.
    public let who: String?
    /// A question about what you've just read.
    public let ask: TeachQuestion?
    /// As in Sentence.
    public var senses: [String: String]? = nil

    /// A line that isn't in the course: what Grandma says back in "Your turn".
    public init(id: String, hr: String, en: String, who: String?) {
        self.id = id
        self.hr = hr
        self.en = en
        self.who = who
        ask = nil
    }
    /// At most one of these or `ask`: each line has one thing to do, if any.
    public var tap: Tap? = nil
    public var build: Build? = nil
    public var ending: Ending? = nil
    /// The question's line is heard first and read once you've answered.
    public var listen: Bool? = nil

    public var hasTask: Bool { ask != nil || tap != nil || build != nil || ending != nil }

    /// "Tap the word that means …".
    public struct Tap: Codable, Sendable, Equatable {
        public let en: String
        public let answer: String
    }

    /// Put the line together from tiles; `accept` is every right order, words joined by spaces.
    public struct Build: Codable, Sendable, Equatable {
        public let tiles: [String]
        public let accept: [String]

        public func accepts(_ words: [String]) -> Bool {
            let given = words.joined(separator: " ").lowercased()
            return accept.contains { $0.lowercased() == given }
        }
    }

    /// How does the line end?
    public struct Ending: Codable, Sendable, Equatable {
        public let start: String
        public let answer: String
        public let options: [String]
    }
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
    /// Behind each word of the English, the Croatian forms it stands for: "mama||kuha|juhu" for "Mom is cooking soup."
    public var taps: String? = nil
    /// Words that mean something else here than usual, and the entry that says what: "mi": "mi²" in Ana mi piše.
    public var senses: [String: String]? = nil
}

public struct AudioHint: Codable, Sendable, Equatable {
    public let priority: Int?
    public let voice: String?
    public let skip: Bool?
}

public enum ExerciseKind: String, Codable, Sendable {
    case pickForm, pickSentence, chips, fill, build, translate, listen, speak, say, meaning, heard, ask, picture, hear, match, spot, clitic, transform, aspect, grid, dialogue, write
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
    /// The bite of its first grammar point this needs; nil is the first.
    public let bite: Int?
    /// Left out of the lesson that teaches the point: for practice and reviews.
    public let extra: Bool?
    /// One line about the sentence, shown the first time you answer it.
    public let note: String?
    /// The dictionary form a picture question is about.
    public let word: String?
    /// The dictionary form to start from when you type a missing word: brat for bratu.
    public let hint: String?

    public var part: Int { bite ?? 1 }

    public init(id: String, kind: String, points: [String]? = nil, sentence: String? = nil, prompt: String? = nil,
                en: String? = nil, options: [String]? = nil, answer: String? = nil, answers: [String]? = nil,
                tiles: [String]? = nil, explain: String? = nil, pairs: [[String]]? = nil, bite: Int? = nil,
                extra: Bool? = nil, note: String? = nil, word: String? = nil, hint: String? = nil) {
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
        self.bite = bite
        self.extra = extra
        self.note = note
        self.word = word
        self.hint = hint
    }

    /// The same exercise with other tiles to choose from.
    func with(tiles: [String]) -> Exercise {
        Exercise(id: id, kind: kind, points: points, sentence: sentence, prompt: prompt, en: en, options: options, answer: answer,
                 answers: answers, tiles: tiles, explain: explain, pairs: pairs, bite: bite, extra: extra, note: note, word: word, hint: hint)
    }

    /// "Find the mistake" with none to find: the sentence as it should be, and no wrong word as the answer.
    public var withoutMistake: Exercise {
        let right = acceptedAnswers.first ?? ""
        return Exercise(id: id, kind: kind, points: points, sentence: sentence, prompt: right, en: en, answers: answers,
                        tiles: Normalizer.displayTokens(right), explain: explain, bite: bite, extra: extra, note: note)
    }

    /// nil for kinds this build doesn't know yet, so newer content packs still load.
    public var type: ExerciseKind? { ExerciseKind(rawValue: kind) }

    public var acceptedAnswers: [String] {
        if let answers, !answers.isEmpty { return answers }
        return answer.map { [$0] } ?? []
    }
}

extension Chapter {
    /// Adds what needs no content of its own, because it asks for something that's there in a harder way: a meaning to catch by ear
    /// alone, and a sentence to say with only the English to go by.
    public func withSpokenItems() -> Chapter {
        guard !exercises.contains(where: { $0.type == .heard || $0.type == .say }) else { return self }
        var translations: [String: Exercise] = [:]
        for exercise in exercises where exercise.type == .translate { translations[exercise.sentence ?? ""] = exercise }
        var all: [Exercise] = []
        for exercise in exercises {
            all.append(exercise)
            guard let id = exercise.sentence, let sentence = sentence(id) else { continue }
            let length = Normalizer.tokens(sentence.hr).count
            if exercise.type == .meaning, (2...7).contains(length) {
                all.append(Exercise(id: "\(id).heard", kind: ExerciseKind.heard.rawValue, points: exercise.points, sentence: id,
                                    prompt: exercise.prompt, options: exercise.options, answer: exercise.answer, explain: exercise.explain,
                                    bite: exercise.bite, extra: exercise.extra, note: exercise.note))
            } else if exercise.type == .speak, length >= 2, let typed = translations[id] {
                all.append(Exercise(id: "\(id).say", kind: ExerciseKind.say.rawValue, points: exercise.points, sentence: id, en: typed.en,
                                    answers: typed.answers, explain: exercise.explain, bite: exercise.bite, extra: exercise.extra,
                                    note: exercise.note))
            }
        }
        return with(exercises: all)
    }

    func with(exercises: [Exercise]) -> Chapter {
        Chapter(id: id, number: number, title: title, unit: unit, unitName: unitName, ecUrl: ecUrl, grammarPoints: grammarPoints, tip: tip,
                sentences: sentences, exercises: exercises, forms: forms, words: words, writing: writing, story: story,
                phrases: phrases)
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

public extension Chapter {
    /// The grammar points and the phrase step's: everything a lesson of this chapter can show a card for.
    var cardPoints: [GrammarPoint] { grammarPoints + (phrases.map { [$0.point] } ?? []) }
    /// The chapter's sentences and the phrases.
    var allSentences: [Sentence] { sentences + (phrases?.sentences ?? []) }

    /// A few words for the path and the stamps; `title` is the long one from Easy Croatian.
    var shortTitle: String { tip?.title ?? title }
}
