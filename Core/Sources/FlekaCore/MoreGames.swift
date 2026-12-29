import Foundation

// MARK: - Odd one out

public struct OddRound: Identifiable, Equatable, Sendable {
    public let id: Int
    public let words: [Word]
    /// Which of them doesn't belong.
    public let odd: Int
    /// What the other three are, as "drinks".
    public let group: String
}

extension LessonPlanner {
    private static let groupNames = ["animal": "animals", "body": "parts of the body", "color": "colours",
                                     "drink": "drinks", "food": "food", "place": "places", "ride": "ways to get around",
                                     "sport": "sports and games", "wear": "things to wear", "weather": "weather"]
    /// Too close: fish is food as well as an animal.
    private static let overlapping: Set<Set<String>> = [["food", "animal"]]

    /// Three words of one kind and one of another, only words you've met. Empty if there aren't enough of them yet.
    public static func oddRounds(chapters: [Chapter], chapter id: String? = nil, progress: CourseProgress, count: Int = 60,
                                 seed: UInt64) -> [OddRound] {
        // No verbs: among nouns, their -ti gives them away.
        let words = gameWords(chapters: chapters, chapter: id, progress: progress, seed: seed)
            .filter { $0.group != nil && $0.kind != "action" }
        let kinds = Dictionary(grouping: words) { String($0.kind ?? "") }
        var generator = SeededGenerator(seed: seed)
        // "Things" is too loose to be what three words have in common.
        let majorities = kinds.keys.sorted().filter { groupNames[$0] != nil && (kinds[$0]?.count ?? 0) >= 3 }
        var order: [String] = []
        var rounds: [OddRound] = []
        var last: Set<String> = []
        for turn in 0..<(count * 2) where rounds.count < count {
            if order.isEmpty { order = majorities.shuffled(using: &generator) }
            guard let kind = order.popLast(), let group = groupNames[kind] else { break }
            let three = Array((kinds[kind] ?? []).shuffled(using: &generator).prefix(3))
            let others = words.filter { word in
                let other = String(word.kind ?? "")
                return other != kind && !overlapping.contains([kind, other])
            }
            guard let stranger = others.randomElement(using: &generator) else { continue }
            var four = three
            let odd = Int.random(in: 0...3, using: &generator)
            four.insert(stranger, at: odd)
            let lemmas = Set(four.map(\.lemma))
            if lemmas == last { continue }
            last = lemmas
            rounds.append(OddRound(id: turn, words: four, odd: odd, group: group))
        }
        return rounds
    }
}

// MARK: - Cases and tables

public enum GrammarCase: String, CaseIterable, Sendable {
    case nominative, accusative, genitive, dative

    public var title: String {
        switch self {
        case .nominative: return "Nom"
        case .accusative: return "Acc"
        case .genitive: return "Gen"
        case .dative: return "Dat / Loc"
        }
    }

    public var hint: String {
        switch self {
        case .nominative: return "who does it"
        case .accusative: return "the object"
        case .genitive: return "of"
        case .dative: return "to, in, at"
        }
    }

    /// The tags a form table marks it with, when the form is only that case.
    var tag: String {
        switch self {
        case .nominative: return "N sg"
        case .accusative: return "A sg"
        case .genitive: return "G sg"
        case .dative: return "DL sg"
        }
    }

    /// Also the ones where it looks like another case.
    var tags: Set<String> {
        switch self {
        case .nominative: return ["N sg", "N/A sg"]
        case .accusative: return ["A sg", "N/A sg", "A/G sg"]
        case .genitive: return ["G sg", "A/G sg"]
        case .dative: return ["DL sg"]
        }
    }

    /// The cases you've been taught. Without the accusative there is nothing to tell apart.
    public static func taught(_ progress: CourseProgress) -> [GrammarCase] {
        let points: [GrammarCase: [String]] = [.accusative: ["ec03.a-u"], .genitive: ["ec20.of"], .dative: ["ec15.where-u", "ec15.where-i"]]
        return allCases.filter { $0 == .nominative || (points[$0] ?? []).contains(where: progress.introducedPoints.contains) }
    }
}

public struct CaseCard: Identifiable, Equatable, Sendable {
    public let id: Int
    public let form: String
    public let lemma: String
    public let en: String
    public let answer: GrammarCase
}

public struct FormTable: Identifiable, Equatable, Sendable {
    public struct Row: Equatable, Sendable {
        /// "ja", "mi" or "Acc".
        public let label: String
        public let form: String
    }

    public var id: String { lemma }
    public let lemma: String
    public let en: String
    public let rows: [Row]
}

extension LessonPlanner {
    /// Every word's forms from all chapters, for the words you've met: a chapter's own first.
    private static func metForms(_ chapters: [Chapter], chapter id: String?, progress: CourseProgress,
                                 generator: inout SeededGenerator) -> [(word: Word, forms: [(form: String, tag: String)])] {
        var forms: [String: [(form: String, tag: String)]] = [:]
        var words: [String: Word] = [:]
        for chapter in chapters {
            for word in chapter.words ?? [] where words[word.lemma] == nil || word.form == word.lemma {
                words[word.lemma] = word
            }
            for (lemma, rows) in chapter.forms ?? [:] {
                for row in rows where row.count == 2 && !(forms[lemma] ?? []).contains(where: { $0.form == row[0] && $0.tag == row[1] }) {
                    forms[lemma, default: []].append((row[0], row[1]))
                }
            }
        }
        let own = Set(chapters.first { $0.id == id }?.words?.map(\.lemma) ?? [])
        let met = forms.keys.sorted().filter { progress.seenWords.contains($0) && words[$0] != nil && words[$0]?.isName == false }
        let order = met.filter(own.contains).shuffled(using: &generator) + met.filter { !own.contains($0) }.shuffled(using: &generator)
        return order.compactMap { lemma in words[lemma].map { ($0, forms[lemma] ?? []) } }
    }

    /// Noun forms to sort by case, the cases taking turns. Only forms that can't be anything else. Empty if there are too few.
    public static func caseCards(chapters: [Chapter], chapter id: String? = nil, progress: CourseProgress, count: Int = 60,
                                 seed: UInt64) -> [CaseCard] {
        var generator = SeededGenerator(seed: seed)
        let taught = GrammarCase.taught(progress)
        var pools: [GrammarCase: [(form: String, word: Word)]] = [:]
        for (word, forms) in metForms(chapters, chapter: id, progress: progress, generator: &generator) where word.g != nil {
            for (form, tags) in Dictionary(grouping: forms, by: \.form).sorted(by: { $0.key < $1.key }) {
                let tags = Set(tags.map(\.tag))
                if tags.count == 1, let answer = taught.first(where: { tags.contains($0.tag) }) {
                    pools[answer, default: []].append((form, word))
                }
            }
        }
        let cases = taught.filter { (pools[$0]?.count ?? 0) >= 3 }
        guard cases.count >= 2 else { return [] }
        var decks = cases.reduce(into: [GrammarCase: [(form: String, word: Word)]]()) { $0[$1] = pools[$1]?.shuffled(using: &generator) }
        var cards: [CaseCard] = []
        var turn: [GrammarCase] = []
        while cards.count < count {
            // Each case as often as the others, in no order you can guess.
            if turn.isEmpty { turn = (cases + cases).shuffled(using: &generator) }
            let answer = turn.removeLast()
            guard var deck = decks[answer], !deck.isEmpty else { break }
            let next = deck.removeFirst()
            deck.append(next)
            decks[answer] = deck
            cards.append(CaseCard(id: cards.count, form: next.form, lemma: next.word.lemma, en: next.word.brief, answer: answer))
        }
        return cards
    }

    /// Verbs by person and nouns by case, with the rows you've been taught: three at least, so that there is something to choose.
    public static func formTables(chapters: [Chapter], chapter id: String? = nil, progress: CourseProgress, seed: UInt64) -> [FormTable] {
        var generator = SeededGenerator(seed: seed)
        let taught = progress.introducedPoints
        let persons: [(label: String, tag: String, point: String)] = [
            ("ja", "pres-1", "ec02.pres1"), ("ti", "pres-2", "ec02.pres1"), ("on, ona", "pres-3", "ec02.pres1"),
            ("mi", "pres-1pl", "ec06.we"), ("vi", "pres-2pl", "ec12.ti-vi"), ("oni", "pres-3pl", "ec25.they")
        ]
        let cases = GrammarCase.taught(progress)
        return metForms(chapters, chapter: id, progress: progress, generator: &generator).compactMap { word, forms in
            var rows: [FormTable.Row] = []
            if forms.contains(where: { $0.tag == "inf" }) {
                for person in persons where taught.contains(person.point) {
                    if let form = forms.first(where: { $0.tag == person.tag })?.form { rows.append(.init(label: person.label, form: form)) }
                }
            } else if word.g != nil {
                for one in cases {
                    // Its own form first, then one that two cases share.
                    let found = forms.first { $0.tag == one.tag } ?? forms.first { one.tags.contains($0.tag) }
                    if let found { rows.append(.init(label: one.title, form: found.form)) }
                }
                if rows.count != cases.count { return nil }
            }
            guard rows.count >= 3 else { return nil }
            return FormTable(lemma: word.name, en: word.brief, rows: rows)
        }
    }
}

// MARK: - Mini crossword

public struct Crossword: Equatable, Sendable {
    public struct Cell: Hashable, Sendable {
        public let row: Int
        public let column: Int
        public init(row: Int, column: Int) {
            self.row = row
            self.column = column
        }
    }

    public struct Entry: Identifiable, Equatable, Sendable {
        public let id: Int
        public let answer: String
        /// A sentence with the word left out.
        public let clue: String
        public let en: String
        public let cells: [Cell]
        public var isAcross: Bool { cells.count < 2 || cells[0].row == cells[1].row }
    }

    public let rows: Int
    public let columns: Int
    public let entries: [Entry]

    /// The letters that belong in the cells.
    public var letters: [Cell: Character] {
        entries.reduce(into: [:]) { letters, entry in
            for (cell, letter) in zip(entry.cells, entry.answer) { letters[cell] = letter }
        }
    }

    /// The keys of the keyboard.
    public static let alphabet: [Character] = Array("abcčćdđefghijklmnoprsštuvzž")
    static let widest = 9
    static let tallest = 9

    struct Clue {
        let answer: String
        let clue: String
        let en: String
    }

    /// Fits `count` words together, each crossing another one. nil if these won't.
    static func build(_ clues: [Clue], count: Int, generator: inout SeededGenerator) -> Crossword? {
        for _ in 0..<80 {
            var letters: [Cell: Character] = [:]
            var directions: [Cell: Set<Bool>] = [:]
            var placed: [(clue: Clue, cells: [Cell])] = []
            for clue in clues.shuffled(using: &generator) where placed.count < count {
                let word = Array(clue.answer)
                var options: [(cells: [Cell], area: Int)] = []
                if placed.isEmpty {
                    options = [((0..<word.count).map { Cell(row: 0, column: $0) }, word.count)]
                } else {
                    for (cell, letter) in letters {
                        for index in word.indices where word[index] == letter {
                            for across in [true, false] where directions[cell]?.contains(across) == false {
                                let cells = word.indices.map {
                                    Cell(row: cell.row + (across ? 0 : $0 - index), column: cell.column + (across ? $0 - index : 0))
                                }
                                if let area = fit(word, cells, across: across, into: letters, directions) { options.append((cells, area)) }
                            }
                        }
                    }
                }
                // The tightest fit; where several are as tight, any of them.
                guard let smallest = options.map(\.area).min() else { continue }
                let best = options.filter { $0.area == smallest }.map(\.cells).sorted { a, b in
                    (a[0].row, a[0].column, a[1].row) < (b[0].row, b[0].column, b[1].row)
                }
                guard let cells = best.randomElement(using: &generator) else { continue }
                let across = cells[0].row == cells[1].row
                for (cell, letter) in zip(cells, word) {
                    letters[cell] = letter
                    directions[cell, default: []].insert(across)
                }
                placed.append((clue, cells))
            }
            guard placed.count == count else { continue }
            let top = letters.keys.map(\.row).min() ?? 0, left = letters.keys.map(\.column).min() ?? 0
            let entries = placed
                .map { clue, cells in (clue, cells.map { Cell(row: $0.row - top, column: $0.column - left) }) }
                .sorted { ($0.1[0].row, $0.1[0].column) < ($1.1[0].row, $1.1[0].column) }
                .enumerated()
                .map { Entry(id: $0.offset, answer: $0.element.0.answer, clue: $0.element.0.clue, en: $0.element.0.en, cells: $0.element.1) }
            return Crossword(rows: (letters.keys.map(\.row).max() ?? 0) - top + 1,
                             columns: (letters.keys.map(\.column).max() ?? 0) - left + 1, entries: entries)
        }
        return nil
    }

    /// The area of the grid with this word in it, or nil if it can't go there.
    private static func fit(_ word: [Character], _ cells: [Cell], across: Bool, into letters: [Cell: Character],
                            _ directions: [Cell: Set<Bool>]) -> Int? {
        func step(_ cell: Cell, _ by: Int, along: Bool) -> Cell {
            Cell(row: cell.row + (along == across ? 0 : by), column: cell.column + (along == across ? by : 0))
        }
        guard let first = cells.first, let last = cells.last,
              letters[step(first, -1, along: true)] == nil, letters[step(last, 1, along: true)] == nil else { return nil }
        var new = 0
        for (cell, letter) in zip(cells, word) {
            if let there = letters[cell] {
                if there != letter || directions[cell]?.contains(across) == true { return nil }
            } else {
                // A new letter mustn't touch a neighbouring word.
                if letters[step(cell, -1, along: false)] != nil || letters[step(cell, 1, along: false)] != nil { return nil }
                new += 1
            }
        }
        guard new > 0, new < word.count else { return nil }
        let all = Array(letters.keys) + cells
        let width = all.map(\.column).max()! - all.map(\.column).min()! + 1
        let height = all.map(\.row).max()! - all.map(\.row).min()! + 1
        guard width <= widest, height <= tallest else { return nil }
        return width * height
    }
}

extension LessonPlanner {
    /// A crossword of `count` words from sentences you know all the words of: a chapter's own first, and forms that have changed
    /// before those that haven't. nil if there aren't enough.
    public static func crossword(chapters: [Chapter], chapter id: String? = nil, progress: CourseProgress, vocabulary: Vocabulary,
                                 count: Int, seed: UInt64) -> Crossword? {
        var generator = SeededGenerator(seed: seed)
        let begun = started(chapters, progress)
        let own = begun.filter { $0.id == id }.flatMap(\.sentences).shuffled(using: &generator)
        let rest = begun.filter { $0.id != id }.flatMap(\.sentences).shuffled(using: &generator)
        // A word on its own, as "Plešem.", is a poor clue: those come last.
        var changed: [Crossword.Clue] = [], plain: [Crossword.Clue] = [], bare: [Crossword.Clue] = []
        var used: Set<String> = []
        for sentence in own + rest where changed.count + plain.count < 60 {
            guard vocabulary.lemmas(in: sentence.hr, senses: sentence.senses).allSatisfy(progress.seenWords.contains) else { continue }
            let parts = sentence.hr.split(separator: " ").map(String.init)
            for index in parts.indices.shuffled(using: &generator) {
                let token = parts[index].trimmingCharacters(in: .punctuationCharacters)
                let answer = token.lowercased()
                guard (3...8).contains(answer.count), answer.allSatisfy(Crossword.alphabet.contains),
                      let word = vocabulary.entry(token), !word.isName, progress.seenWords.contains(word.lemma),
                      !used.contains(word.lemma), let range = parts[index].range(of: token) else { continue }
                var gapped = parts
                gapped[index].replaceSubrange(range, with: "____")
                let clue = Crossword.Clue(answer: answer, clue: gapped.joined(separator: " "), en: sentence.en)
                used.insert(word.lemma)
                if parts.count < 2 { bare.append(clue) } else if answer == word.lemma.lowercased() { plain.append(clue) } else { changed.append(clue) }
                break
            }
        }
        // Try with the most useful ones alone before taking any.
        let best = Array(changed.prefix(24))
        for pool in [best, best + Array(plain.prefix(12)), changed + plain, changed + plain + bare] where pool.count >= count {
            if let puzzle = Crossword.build(pool, count: count, generator: &generator) { return puzzle }
        }
        return nil
    }
}

// MARK: - Spell it and Bubbles

/// A word to put together, from letters or from bigger pieces.
public struct SpellWord: Identifiable, Equatable, Sendable {
    public var id: String { answer }
    public let answer: String
    /// "coffee", or "I sleep" for a verb.
    public let prompt: String
    public let picture: String?

    /// Its letters as Croatian counts them: lj, nj and dž are one each.
    var units: [String] {
        var units: [String] = []
        for letter in answer {
            if let last = units.last, ["lj", "nj", "dž"].contains(last + String(letter)) {
                units[units.count - 1] = last + String(letter)
            } else {
                units.append(String(letter))
            }
        }
        return units
    }

    /// Pieces of two letters; one that is left over stays with the last piece.
    public var pieces: [String] {
        let units = units
        var pieces = stride(from: 0, to: units.count, by: 2).map { units[$0..<min($0 + 2, units.count)].joined() }
        if pieces.count > 1, pieces[pieces.count - 1].count == 1 {
            let single = pieces.removeLast()
            pieces[pieces.count - 1] += single
        }
        return pieces
    }

    public static let keys = 9
    /// Letters that are easy to take for one another.
    private static let lookalikes: [Character: Character] = ["č": "ć", "ć": "č", "š": "s", "s": "š", "ž": "z", "z": "ž", "đ": "d", "d": "đ", "c": "č"]

    /// Nine letters to tap: the word's own, then the ones you might mistake for them, then any.
    public func grid(seed: UInt64) -> [Character] {
        var generator = SeededGenerator(seed: seed)
        var keys: [Character] = []
        for letter in answer where !keys.contains(letter) { keys.append(letter) }
        let close = keys.compactMap { Self.lookalikes[$0] }
        for letter in close + Crossword.alphabet.shuffled(using: &generator) where keys.count < Self.keys && !keys.contains(letter) {
            keys.append(letter)
        }
        return keys.shuffled(using: &generator)
    }
}

extension LessonPlanner {
    /// Words you've met, a chapter's own first. A verb is asked as "I sleep" once you know that form.
    public static func spellWords(chapters: [Chapter], chapter id: String? = nil, progress: CourseProgress, seed: UInt64) -> [SpellWord] {
        var mine: [String: String] = [:]
        if progress.introducedPoints.contains("ec02.pres1") {
            for chapter in chapters {
                for (lemma, rows) in chapter.forms ?? [:] where mine[lemma] == nil {
                    mine[lemma] = rows.first { $0.count == 2 && $0[1] == "pres-1" }?[0]
                }
            }
        }
        var seen: Set<String> = []
        return gameWords(chapters: chapters, chapter: id, progress: progress, seed: seed).compactMap { word in
            var answer = word.name.lowercased(), prompt = word.brief
            // Not the ones with se: "I am afraid" takes two words.
            if prompt.hasPrefix("to "), let form = mine[word.lemma], word.show?.contains(" se") != true, !prompt.hasPrefix("to be ") {
                answer = form.lowercased()
                prompt = "I " + prompt.dropFirst(3).prefix { $0 != "," }
            }
            guard (3...SpellWord.keys).contains(answer.count), answer.allSatisfy(Crossword.alphabet.contains), seen.insert(answer).inserted
            else { return nil }
            return SpellWord(answer: answer, prompt: prompt, picture: word.pic)
        }
    }
}
