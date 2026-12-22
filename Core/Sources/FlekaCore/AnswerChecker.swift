import Foundation

/// Known inflected forms for the words in a chapter: form → (lemma, grammatical tags).
public struct FormLexicon: Sendable, Equatable {
    public struct Analysis: Sendable, Equatable {
        public let lemma: String
        public let tags: String
    }

    private var byForm: [String: [Analysis]] = [:]

    public init(_ forms: [String: [[String]]] = [:]) {
        for (lemma, entries) in forms {
            for entry in entries where entry.count >= 2 {
                let form = Normalizer.basic(entry[0])
                byForm[form, default: []].append(Analysis(lemma: lemma, tags: entry[1]))
            }
        }
    }

    public func analyses(of form: String) -> [Analysis] {
        byForm[Normalizer.basic(form)] ?? []
    }

    public var isEmpty: Bool { byForm.isEmpty }
}

/// Why an accepted answer still deserves a note.
public enum AnswerFlag: Sendable, Equatable {
    case missingDiacritics(typed: String, expected: String)
    case cSwap(typed: String, expected: String)
    case typo(typed: String, expected: String)
    /// Same words in another order that Croatian allows; the usual order is shown.
    case wordOrder(expected: String)
}

/// The right word in the wrong form: "kava is the dictionary form. You need the object form: kavu."
public struct Diagnosis: Sendable, Equatable {
    public let typed: String
    public let typedTags: String
    public let expected: String
    public let expectedTags: String
    public let lemma: String

    public var message: String {
        let yours = Diagnosis.name(typedTags), needed = Diagnosis.name(expectedTags)
        if yours == needed { return "Not **\(typed)** but **\(expected)**." }
        return "**\(typed)** is \(yours). You need \(needed): **\(expected)**."
    }

    /// What a form is called when Fleka talks to you.
    static func name(_ tags: String) -> String { names[tags] ?? tags }

    static let names: [String: String] = [
        "N sg": "the dictionary form", "N/A sg": "the dictionary form", "A sg": "the object form", "A/G sg": "the form in -a",
        "DL sg": "the form for *where* and *to whom*", "G sg": "the *of* form",
        "inf": "the dictionary form", "pres-1": "the *I* form", "pres-2": "the *you* form for a friend", "pres-3": "the *he/she* form",
        "pres-1pl": "the *we* form", "pres-2pl": "the polite *you* form", "pres-3pl": "the *they* form",
        "masc": "masculine", "fem": "feminine", "neut": "neuter", "neut, or plural (only women)": "neuter",
        "masc before a noun, or plural (men or mixed)": "the form with -i", "fem A": "the feminine object form",
        "A, male person or animal": "the object form for someone alive", "plural (only women)": "the form for several women",
        "fem DL": "the form with -oj", "masc or neut DL": "the form with -om", "fem G": "the form with -e",
        "fem G, or plural (only women)": "the form with -e", "neut, or fem G": "the form with -e",
        "neut, fem G, or plural (only women)": "the form with -e", "A, male person or animal, or G": "the form with -og",
        "N": "the form for whoever does it", "A": "the object form", "DL": "the form for *to whom*",
        "N/A pl": "the form for several", "fem G, or fem plural": "the form with -e", "neut, fem G, or fem plural": "the form with -e",
        "fem, or neut plural": "the form with -a", "past, he": "the past of a man", "past, she": "the past of a woman",
        "past, it": "the past of *it*", "past, men or mixed": "the past of several people", "past, women": "the past of several women",
    ]
}

public struct CheckResult: Sendable, Equatable {
    public let accepted: Bool
    /// The accepted answer closest to what was typed, for display.
    public let closestAnswer: String
    public let flags: [AnswerFlag]
    public let diagnoses: [Diagnosis]
    /// Indices of the learner's words that are wrong or extra.
    public let wrongWordIndices: [Int]
    /// Right words, wrong order (typical for clitics).
    public let wordOrderOnly: Bool
    /// Differences no form diagnosis explains: other words, missing words, extra words, typos.
    public var edits: [WordEdit] = []
}

/// One word that differs from the answer: swapped (both set), missing (`typed` nil) or extra (`expected` nil).
public struct WordEdit: Sendable, Equatable {
    public let typed: String?
    public let expected: String?
    public var isTypo = false
}

public enum AnswerChecker {
    /// Words shorter than this never get typo tolerance.
    static let minTypoLength = 5

    /// č and ć: confusing them is a real spelling error, not a missing diacritic.
    static let cLetters: Set<Character> = ["č", "ć"]

    public static func check(_ input: String, accepted: [String], lexicon: FormLexicon = FormLexicon()) -> CheckResult {
        guard let first = accepted.first else {
            return CheckResult(accepted: false, closestAnswer: "", flags: [], diagnoses: [], wrongWordIndices: [], wordOrderOnly: false)
        }
        let typed = Normalizer.basic(input)

        // 1. Exact match.
        if let hit = accepted.first(where: { Normalizer.basic($0) == typed }) {
            return CheckResult(accepted: true, closestAnswer: hit, flags: [], diagnoses: [], wrongWordIndices: [], wordOrderOnly: false)
        }

        // 2. Same letters apart from diacritics.
        let typedFolded = Normalizer.folded(input)
        if let hit = accepted.first(where: { Normalizer.folded($0) == typedFolded }) {
            let flags = diacriticFlags(typed: Normalizer.displayTokens(input), expected: Normalizer.displayTokens(hit))
            return CheckResult(accepted: true, closestAnswer: hit, flags: flags, diagnoses: [], wrongWordIndices: [], wordOrderOnly: false)
        }

        // 3. Word-level comparison with the closest answer.
        let typedWords = Normalizer.tokens(input)
        let typedShown = Normalizer.displayTokens(input)
        let typedFoldedWords = typedWords.map(Normalizer.folded)
        var best: (answer: String, ops: [EditOp], cost: Int) = (first, [], Int.max)
        for answer in accepted {
            let ops = align(typedFoldedWords, Normalizer.foldedTokens(answer))
            let cost = ops.filter { !$0.isMatch }.count
            if cost < best.cost { best = (answer, ops, cost) }
        }
        let expectedWords = Normalizer.tokens(best.answer)
        let expectedShown = Normalizer.displayTokens(best.answer)
        let expectedFoldedWords = expectedWords.map(Normalizer.folded)

        if typedFoldedWords.count == expectedFoldedWords.count,
           typedFoldedWords.sorted() == expectedFoldedWords.sorted() {
            if freeOrderAllowed(typed: typedFoldedWords, expected: expectedFoldedWords) {
                return CheckResult(accepted: true, closestAnswer: best.answer, flags: [.wordOrder(expected: best.answer)],
                                   diagnoses: [], wrongWordIndices: [], wordOrderOnly: true)
            }
            let wrong = typedFoldedWords.indices.filter { typedFoldedWords[$0] != expectedFoldedWords[$0] }
            return CheckResult(accepted: false, closestAnswer: best.answer, flags: [], diagnoses: [], wrongWordIndices: wrong, wordOrderOnly: true)
        }

        var diagnoses: [Diagnosis] = []
        var wrong: [Int] = []
        var typos: [AnswerFlag] = []
        var edits: [WordEdit] = []
        for op in best.ops {
            switch op {
            case .match:
                continue
            case let .substitute(i, j):
                let t = typedWords[i], e = expectedWords[j]
                if let d = diagnose(typed: t, expected: e, lexicon: lexicon) {
                    diagnoses.append(Diagnosis(typed: typedShown[i], typedTags: d.typedTags,
                                               expected: expectedShown[j], expectedTags: d.expectedTags, lemma: d.lemma))
                    wrong.append(i)
                } else if isTypo(typed: t, expected: e, lexicon: lexicon) {
                    typos.append(.typo(typed: typedShown[i], expected: expectedShown[j]))
                    edits.append(WordEdit(typed: typedShown[i], expected: expectedShown[j], isTypo: true))
                } else {
                    wrong.append(i)
                    edits.append(WordEdit(typed: typedShown[i], expected: expectedShown[j]))
                }
            case let .insert(i):
                wrong.append(i)
                edits.append(WordEdit(typed: typedShown[i], expected: nil))
            case let .delete(j):
                edits.append(WordEdit(typed: nil, expected: expectedShown[j]))
            }
        }
        let hasStructuralError = best.ops.contains { op in
            switch op {
            case .insert, .delete: return true
            case .match, .substitute: return false
            }
        }
        let isAccepted = wrong.isEmpty && !hasStructuralError && typos.count == 1
        return CheckResult(accepted: isAccepted, closestAnswer: best.answer, flags: isAccepted ? typos : [],
                           diagnoses: diagnoses, wrongWordIndices: wrong, wordOrderOnly: false, edits: edits)
    }

    // MARK: - Word order

    /// Words that must sit in second position (folded spelling).
    static let secondPosition: Set<String> = [
        "je", "sam", "si", "smo", "ste", "su", "se", "mi", "ti", "mu", "joj", "nam", "vam", "im", "me", "te",
        "ga", "ju", "nas", "vas", "ih", "li", "bi", "bih", "bismo", "biste", "cu", "ces", "ce", "cemo", "cete",
    ]
    /// Words glued to the word after them: ne and prepositions.
    static let gluedToNext: Set<String> = [
        "ne", "ni", "u", "na", "za", "oko", "s", "sa", "k", "ka", "kod", "iz", "od", "do", "o", "po", "pri",
        "prema", "bez", "uz", "kroz", "pod", "nad", "pred", "medu", "izmedu", "preko", "osim", "protiv", "zbog",
    ]
    /// Question words stay first.
    static let questionWords: Set<String> = [
        "sto", "tko", "koga", "kome", "kamo", "kuda", "gdje", "kada", "kad", "kako", "koliko", "kakav", "kakva",
        "kakvo", "zasto", "ciji", "cija", "cije", "koji", "koja", "koje", "odakle",
    ]

    /// Croatian word order is free, except for second-position words, words glued to the next one,
    /// and question words, which stay first.
    static func freeOrderAllowed(typed: [String], expected: [String]) -> Bool {
        if expected.contains(where: { secondPosition.contains($0) }) { return false }
        if let first = expected.first, questionWords.contains(first), typed.first != first { return false }
        for (index, word) in expected.enumerated() where gluedToNext.contains(word) && index + 1 < expected.count {
            let next = expected[index + 1]
            let kept = typed.indices.contains { j in typed[j] == word && j + 1 < typed.count && typed[j + 1] == next }
            if !kept { return false }
        }
        return true
    }

    // MARK: - Diacritics

    static func diacriticFlags(typed: [String], expected: [String]) -> [AnswerFlag] {
        var flags: [AnswerFlag] = []
        for (t, e) in zip(typed, expected) where t.lowercased() != e.lowercased() {
            let tc = Array(t.lowercased().replacingOccurrences(of: "dj", with: "đ"))
            let ec = Array(e.lowercased().replacingOccurrences(of: "dj", with: "đ"))
            guard tc.count == ec.count else {
                flags.append(.missingDiacritics(typed: t, expected: e))
                continue
            }
            let swapped = zip(tc, ec).contains { (a: Character, b: Character) -> Bool in
                a != b && cLetters.contains(a) && cLetters.contains(b)
            }
            flags.append(swapped ? .cSwap(typed: t, expected: e) : .missingDiacritics(typed: t, expected: e))
        }
        return flags
    }

    // MARK: - Diagnosis

    static func diagnose(typed: String, expected: String, lexicon: FormLexicon) -> Diagnosis? {
        let typedAnalyses = lexicon.analyses(of: typed)
        let expectedAnalyses = lexicon.analyses(of: expected)
        for e in expectedAnalyses {
            if let t = typedAnalyses.first(where: { $0.lemma == e.lemma && $0.tags != e.tags }) {
                return Diagnosis(typed: typed, typedTags: t.tags, expected: expected, expectedTags: e.tags, lemma: e.lemma)
            }
        }
        return nil
    }

    static func isTypo(typed: String, expected: String, lexicon: FormLexicon) -> Bool {
        guard expected.count >= minTypoLength, lexicon.analyses(of: typed).isEmpty else { return false }
        return levenshtein(Array(Normalizer.folded(typed)), Array(Normalizer.folded(expected))) == 1
    }

    // MARK: - Alignment

    enum EditOp: Equatable {
        case match(Int, Int)
        case substitute(Int, Int)
        case insert(Int)   // extra word typed by the learner
        case delete(Int)   // word of the answer that is missing

        var isMatch: Bool { if case .match = self { return true }; return false }
    }

    static func align(_ a: [String], _ b: [String]) -> [EditOp] {
        let n = a.count, m = b.count
        var d = Array(repeating: Array(repeating: 0, count: m + 1), count: n + 1)
        for i in 0...n { d[i][0] = i }
        for j in 0...m { d[0][j] = j }
        if n > 0 && m > 0 {
            for i in 1...n {
                for j in 1...m {
                    let cost: Int = a[i - 1] == b[j - 1] ? 0 : 1
                    let sub: Int = d[i - 1][j - 1] + cost
                    let skip: Int = min(d[i - 1][j], d[i][j - 1]) + 1
                    d[i][j] = min(sub, skip)
                }
            }
        }
        var ops: [EditOp] = []
        var i = n, j = m
        while i > 0 || j > 0 {
            let diagonalCost: Int = (i > 0 && j > 0 && a[i - 1] != b[j - 1]) ? 1 : 0
            if i > 0, j > 0, d[i][j] == d[i - 1][j - 1] + diagonalCost {
                ops.append(a[i - 1] == b[j - 1] ? .match(i - 1, j - 1) : .substitute(i - 1, j - 1))
                i -= 1; j -= 1
            } else if i > 0, d[i][j] == d[i - 1][j] + 1 {
                ops.append(.insert(i - 1))
                i -= 1
            } else {
                ops.append(.delete(j - 1))
                j -= 1
            }
        }
        return ops.reversed()
    }

    static func levenshtein(_ a: [Character], _ b: [Character]) -> Int {
        if a.isEmpty { return b.count }
        if b.isEmpty { return a.count }
        var prev = Array(0...b.count)
        var cur = Array(repeating: 0, count: b.count + 1)
        for i in 1...a.count {
            cur[0] = i
            for j in 1...b.count {
                let cost: Int = a[i - 1] == b[j - 1] ? 0 : 1
                let skip: Int = min(prev[j], cur[j - 1]) + 1
                cur[j] = min(skip, prev[j - 1] + cost)
            }
            swap(&prev, &cur)
        }
        return prev[b.count]
    }
}
