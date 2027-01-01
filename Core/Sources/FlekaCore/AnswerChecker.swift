import Foundation

/// Known inflected forms for the words in a chapter: form → (lemma, grammatical tags).
public struct FormLexicon: Sendable, Equatable {
    public struct Analysis: Sendable, Equatable {
        public let lemma: String
        public let tags: String
    }

    private var byForm: [String: [Analysis]] = [:]
    /// The same forms without hooks, for what's typed without them: salica is a form of šalica too.
    private var byFolded: [String: [Analysis]] = [:]
    /// The other words the course shows, without hooks.
    private var otherWords: Set<String> = []
    /// Wrong options that are none of these, without hooks, and the grammar point that warns of them: gladana for gladna.
    private var madeUp: [String: String] = [:]
    /// Lemma -> how many letters all its forms share, not counting a vowel at the end: 3 for kuća, kuću, kući, 4 for vraćati, vraća.
    private var stems: [String: Int] = [:]

    public init(_ forms: [String: [[String]]] = [:]) {
        for (lemma, entries) in forms {
            var shared: [Character]?
            for entry in entries where entry.count >= 2 {
                let form = Normalizer.basic(entry[0]), folded = Normalizer.folded(form)
                let analysis = Analysis(lemma: lemma, tags: entry[1])
                byForm[form, default: []].append(analysis)
                byFolded[folded, default: []].append(analysis)
                shared = shared.map { AnswerChecker.start($0, sharedWith: Array(folded)) } ?? Array(folded)
            }
            while let last = shared?.last, "aeiou".contains(last) { shared?.removeLast() }
            stems[lemma] = shared?.count ?? 0
        }
    }

    /// Everything these chapters show: forms, words, and the mistakes their exercises warn of.
    public init(chapters: [Chapter]) {
        var forms: [String: [[String]]] = [:]
        for chapter in chapters { forms.merge(chapter.forms ?? [:]) { $1 } }
        self.init(forms)
        for word in chapters.flatMap({ $0.words ?? [] }) { otherWords.formUnion(Normalizer.foldedTokens(word.form)) }
        var seen: Set<String> = []
        for (options, answer, point) in chapters.flatMap(\.choices) {
            let new = options.filter { seen.insert($0).inserted }.flatMap(Normalizer.foldedTokens).filter { !knows($0) }
            // A question with an English answer has no Croatian forms to choose from.
            if new.isEmpty || !Normalizer.foldedTokens(answer).allSatisfy(knows) { continue }
            for word in new { madeUp[word] = point }
        }
    }

    public func analyses(of form: String) -> [Analysis] {
        byForm[Normalizer.basic(form)] ?? []
    }

    /// What a typed word may be, hooks or not.
    func analyses(typed word: String) -> [Analysis] {
        byFolded[Normalizer.folded(word)] ?? []
    }

    /// The grammar point whose exercises offer this made-up form as a wrong option.
    public func point(warningOf word: String) -> String? { madeUp[Normalizer.folded(word)] }

    /// True for every word the course shows, right or wrong: typing one instead of another is a mistake, not a typo.
    func knows(_ word: String) -> Bool {
        let folded = Normalizer.folded(word)
        return byFolded[folded] != nil || otherWords.contains(folded) || madeUp[folded] != nil
    }

    /// How many letters of this form belong to the part that never changes; nil for words that have no other forms on file.
    func stem(of form: String) -> Int? {
        analyses(of: form).compactMap { stems[$0.lemma] }.min()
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

/// The right word in the wrong form: "kava is the dictionary form. You need the accusative: kavu."
public struct Diagnosis: Sendable, Equatable {
    public let typed: String
    public let typedTags: String
    public let expected: String
    public let expectedTags: String
    public let lemma: String

    public var message: String {
        let yours = Diagnosis.name(typedTags), needed = Diagnosis.name(expectedTags)
        if yours == needed { return "Not **\(typed)** but **\(expected)**." }
        // malog and mali are both masculine: what differs is what they're for.
        if typedTags.hasPrefix("A, male"), ["masc", "masc before a noun, or plural (men or mixed)"].contains(expectedTags) {
            return "**\(typed)** is for a man or an animal as the object. Here it's **\(expected)**."
        }
        return "**\(typed)** is \(yours). You need \(needed): **\(expected)**."
    }

    /// What a form is called when Fleka talks to you.
    static func name(_ tags: String) -> String { names[tags] ?? tags }

    static let names: [String: String] = [
        "N sg": "the dictionary form", "N/A sg": "the dictionary form", "A sg": "the accusative", "A/G sg": "the form in -a",
        "DL sg": "the dative/locative (DL)", "G sg": "the genitive",
        "inf": "the dictionary form", "pres-1": "the *I* form", "pres-2": "the *you* form for a friend", "pres-3": "the *he/she* form",
        "pres-1pl": "the *we* form", "pres-2pl": "the polite *you* form", "pres-3pl": "the *they* form",
        "masc": "masculine", "fem": "feminine", "neut": "neuter", "neut, or plural (only women)": "neuter",
        "masc before a noun, or plural (men or mixed)": "the form with -i", "fem A": "the feminine accusative",
        "A, male person or animal": "the accusative for someone alive", "plural (only women)": "the form for several women",
        "fem DL": "the form with -oj", "masc or neut DL": "the form with -om", "fem G": "the form with -e",
        "fem G, or plural (only women)": "the form with -e", "neut, or fem G": "the form with -e",
        "neut, fem G, or plural (only women)": "the form with -e", "A, male person or animal, or G": "the form with -og",
        "N": "the nominative", "A": "the accusative", "DL": "the dative/locative (DL)",
        "N/A pl": "the form for several", "fem G, or fem plural": "the form with -e", "neut, fem G, or fem plural": "the form with -e",
        "fem, or neut plural": "the form with -a", "past, he": "the past of a man", "past, she": "the past of a woman",
        "past, it": "the past of *it*", "past, men or mixed": "the past of several people", "past, women": "the past of several women",
        "I sg": "the instrumental", "masc or neut DL, or fem I": "the form with -om", "fem I": "the form with -om",
        "masc or neut I": "the form with -im", "long A": "the long accusative", "long G": "the long genitive",
        "long DL": "the long dative/locative (DL)", "long I": "the instrumental",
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
    /// What to say when only the order was wrong.
    public var orderHint: String? = nil

    /// What was wrong with the forms, one line each.
    public var remarks: [String] {
        diagnoses.map(\.message) + edits.compactMap { edit in
            guard edit.isEnding, let typed = edit.typed, let expected = edit.expected else { return nil }
            return "Right word, wrong form: **\(expected)**, not **\(typed)**."
        }
    }

    /// The same for an answer you said, with the words that came out as others: you see if it was you or the microphone.
    /// If most of it is different, what was heard says enough.
    public var spokenRemarks: [String] {
        let others = edits.filter { !$0.isEnding }
        var out = remarks + [orderHint].compactMap { $0 }
        guard (1...3).contains(others.count) else { return out }
        let swapped = others.compactMap { edit in edit.typed.flatMap { typed in edit.expected.map { "**\(typed)** instead of **\($0)**" } } }
        let missing = others.filter { $0.typed == nil }.compactMap(\.expected), extra = others.filter { $0.expected == nil }.compactMap(\.typed)
        func list(_ words: [String]) -> String { words.map { "**\($0)**" }.joined(separator: ", ") }
        if !swapped.isEmpty { out.append("That's \(swapped.joined(separator: ", ")).") }
        if !missing.isEmpty { out.append("Missing: \(list(missing)).") }
        if !extra.isEmpty { out.append("Too many: \(list(extra)).") }
        return out
    }
}

/// One word that differs from the answer: swapped (both set), missing (`typed` nil) or extra (`expected` nil).
public struct WordEdit: Sendable, Equatable {
    public let typed: String?
    public let expected: String?
    public var isTypo = false
    /// The right word with an ending that doesn't fit, or doesn't exist: gladana for gladna.
    public var isEnding = false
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

        let typedWords = Normalizer.tokens(input)
        let typedShown = Normalizer.displayTokens(input)
        let typedFoldedWords = typedWords.map(Normalizer.folded)

        // 3. The same words in another order. Every accepted answer counts here: the closest one may need another word.
        let sameWords = accepted.map { (answer: $0, words: Normalizer.foldedTokens($0)) }
            .filter { $0.words.sorted() == typedFoldedWords.sorted() }
        if let hit = sameWords.first(where: { freeOrderAllowed(typed: typedFoldedWords, expected: $0.words, answer: $0.answer, lexicon: lexicon) }) {
            return CheckResult(accepted: true, closestAnswer: hit.answer, flags: [.wordOrder(expected: hit.answer)],
                               diagnoses: [], wrongWordIndices: [], wordOrderOnly: true)
        }
        func misplaced(_ words: [String]) -> [Int] { words.indices.filter { typedFoldedWords[$0] != words[$0] } }
        if let nearest = sameWords.min(by: { misplaced($0.words).count < misplaced($1.words).count }) {
            return CheckResult(accepted: false, closestAnswer: nearest.answer, flags: [], diagnoses: [],
                               wrongWordIndices: misplaced(nearest.words), wordOrderOnly: true,
                               orderHint: orderHint(typed: typedFoldedWords, answer: nearest.answer))
        }

        // 4. Word-level comparison with the closest answer. If two are as close, a word in the wrong form or with a typo
        // counts as closer than another word: torta is a slip for tortu, not for kolač.
        var best: (answer: String, ops: [EditOp], cost: Int, slips: Int) = (first, [], Int.max, 0)
        for answer in accepted {
            let words = Normalizer.tokens(answer)
            let ops = align(typedFoldedWords, words.map(Normalizer.folded))
            let cost = ops.filter { !$0.isMatch }.count
            guard cost <= best.cost else { continue }
            let slips = ops.filter { op in
                guard case let .substitute(i, j) = op else { return false }
                return diagnose(typed: typedWords[i], expected: words[j], lexicon: lexicon) != nil
                    || [isTypo, isEnding, isLongForm].contains { $0(typedWords[i], words[j], lexicon) }
            }.count
            if cost < best.cost || slips > best.slips { best = (answer, ops, cost, slips) }
        }
        let expectedWords = Normalizer.tokens(best.answer)
        let expectedShown = Normalizer.displayTokens(best.answer)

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
                if t == "sa" && e == "s" { continue }  // sa plaže is fine; s sastanka isn't
                if let d = diagnose(typed: t, expected: e, lexicon: lexicon) {
                    diagnoses.append(Diagnosis(typed: typedShown[i], typedTags: d.typedTags,
                                               expected: expectedShown[j], expectedTags: d.expectedTags, lemma: d.lemma))
                    wrong.append(i)
                } else if isLongForm(typed: t, expected: e, lexicon: lexicon) {
                    continue
                } else if isTypo(typed: t, expected: e, lexicon: lexicon) {
                    typos.append(.typo(typed: typedShown[i], expected: expectedShown[j]))
                    edits.append(WordEdit(typed: typedShown[i], expected: expectedShown[j], isTypo: true))
                } else {
                    wrong.append(i)
                    edits.append(WordEdit(typed: typedShown[i], expected: expectedShown[j],
                                          isEnding: isEnding(typed: t, expected: e, lexicon: lexicon)))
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
        let isAccepted = wrong.isEmpty && !hasStructuralError && typos.count <= 1
        return CheckResult(accepted: isAccepted, closestAnswer: best.answer, flags: isAccepted ? typos : [],
                           diagnoses: diagnoses, wrongWordIndices: wrong, wordOrderOnly: false, edits: edits)
    }

    // MARK: - Word order

    /// Words that must sit in second position (folded spelling).
    static let secondPosition: Set<String> = [
        "je", "sam", "si", "smo", "ste", "su", "se", "mi", "ti", "mu", "joj", "nam", "vam", "im", "me", "te",
        "ga", "ju", "nas", "vas", "ih", "li", "bi", "bih", "bismo", "biste", "cu", "ces", "ce", "cemo", "cete",
    ]
    /// naš is our and vaš is your: those may stand anywhere, unlike nas and vas.
    static func isLittle(_ word: String) -> Bool {
        !["naš", "vaš"].contains(word.lowercased()) && secondPosition.contains(Normalizer.folded(word))
    }
    /// Words glued to the word after them: ne, prepositions, samo (Goran voli samo nju isn't Samo Goran voli nju), and kao:
    /// Pas pjeva kao vlak isn't Vlak pjeva kao pas.
    static let gluedToNext: Set<String> = [
        "ne", "ni", "u", "na", "za", "oko", "s", "sa", "k", "ka", "kod", "iz", "od", "do", "o", "po", "pri",
        "prema", "bez", "uz", "kroz", "pod", "nad", "pred", "medu", "izmedu", "preko", "osim", "protiv", "zbog", "kao", "samo",
    ]
    /// My and this stay with their noun.
    static let owners: Set<String> = ["moj", "tvoj", "svoj", "naš", "vaš", "njegov", "njezin", "njihov", "ovaj", "taj", "onaj"]
    /// Question words stay first.
    static let questionWords: Set<String> = [
        "sto", "tko", "koga", "kome", "kamo", "kuda", "gdje", "kada", "kad", "kako", "koliko", "kakav", "kakva",
        "kakvo", "zasto", "ciji", "cija", "cije", "koji", "koja", "koje", "odakle",
    ]

    /// Number words, for 35 and the like: trideset i pet.
    static let numbers: Set<String> = [
        "jedan", "dva", "tri", "cetiri", "pet", "sest", "sedam", "osam", "devet", "deset", "sto",
        "dvadeset", "trideset", "cetrdeset", "pedeset", "sezdeset", "sedamdeset", "osamdeset", "devedeset",
    ]

    /// Words that join two sentences (folded spelling).
    static let joiners: Set<String> = ["ali", "ili", "jer", "a"]
    /// Little words follow these at once: jer sam umoran. After a, they wait for the next word.
    static let firstWords: Set<String> = ["ali", "ili", "jer"]

    /// Croatian word order is free, except for second-position words, words glued to the next one, and question words,
    /// which stay first. Numbers keep their order too, and so do two clauses: Ja čitam, Ana spava isn't Ja spava, Ana čitam.
    /// The clauses as a whole may change places, unless a word like ali or jer joins them.
    static func freeOrderAllowed(typed: [String], expected: [String], answer: String = "", lexicon: FormLexicon = FormLexicon()) -> Bool {
        // The answer as it is written, since naš and nas look the same without their marks.
        let written = Normalizer.tokens(answer).count == expected.count ? Normalizer.tokens(answer) : expected
        if let place = expected.indices.dropFirst().first(where: { joiners.contains(expected[$0]) }) {
            guard typed.count == expected.count, typed[place] == expected[place] else { return false }
            return [0..<place, (place + 1)..<expected.count].allSatisfy { part in
                let mine = Array(typed[part]), theirs = Array(expected[part])
                return mine == theirs || (mine.sorted() == theirs.sorted()
                    && freeOrderAllowed(typed: mine, expected: theirs, answer: written[part].joined(separator: " "), lexicon: lexicon))
            }
        }
        if written.contains(where: isLittle) { return false }
        if expected.contains("i"), expected.allSatisfy({ $0 == "i" || numbers.contains($0) }) { return false }
        let verbs = expected.filter { word in lexicon.analyses(typed: word).contains { $0.tags.hasPrefix("pres") } }
        if verbs.count > 1 {
            let clauses = answer.split(separator: ",").map { Normalizer.foldedTokens(String($0)) }
            return clauses.count == 2 && typed == clauses[1] + clauses[0]
        }
        if let first = expected.first, questionWords.contains(first), typed.first != first { return false }
        func isVerb(_ word: String) -> Bool { lexicon.analyses(of: word).contains { $0.tags.hasPrefix("pres") || $0.tags.hasPrefix("past") } }
        for (index, word) in expected.enumerated() where index + 1 < expected.count {
            let next = expected[index + 1]
            // Naš vlak dolazi may be Dolazi naš vlak, but not Naš dolazi vlak.
            let owns = lexicon.analyses(of: written[index]).contains { owners.contains($0.lemma) } && !isVerb(written[index + 1])
            // So is an i in front: I ja volim kavu isn't Ja volim i kavu.
            guard gluedToNext.contains(word) || owns || (index == 0 && word == "i") else { continue }
            let kept = typed.indices.contains { j in typed[j] == word && j + 1 < typed.count && typed[j + 1] == next }
            if !kept { return false }
        }
        return true
    }

    /// Why the order matters here, naming the little word in question, unless it already stands second: then ne is in the way.
    static func orderHint(typed yours: [String], answer: String) -> String {
        let words = Normalizer.displayTokens(answer)
        guard let index = words.indices.dropFirst().first(where: { isLittle(words[$0]) }) else { return "Right words, wrong order." }
        let little = words[index], front = words[..<index]
        let place = yours.firstIndex(of: Normalizer.folded(little))
        if place == 1, yours.first == "ne" {
            return "Right words, wrong order. **ne** and its verb count as one word, so **\(little)** comes after both."
        }
        if let joiner = front.last, firstWords.contains(Normalizer.folded(joiner)) {
            return "Right words, wrong order. **\(little)** comes right after **\(joiner)**."
        }
        if place == 1 { return "Right words, wrong order." }
        // "Second" means after the first group: moja sestra, svaki dan.
        return "Right words, wrong order. **\(little)** " + (index == 1 ? "goes second." : "comes right after **\(front.joined(separator: " "))**.")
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
        guard Normalizer.folded(typed) != Normalizer.folded(expected) else { return nil }
        let typedAnalyses = lexicon.analyses(typed: typed)
        let expectedAnalyses = lexicon.analyses(of: expected)
        for e in expectedAnalyses {
            if let t = typedAnalyses.first(where: { $0.lemma == e.lemma && $0.tags != e.tags }) {
                return Diagnosis(typed: typed, typedTags: t.tags, expected: expected, expectedTags: e.tags, lemma: e.lemma)
            }
        }
        return nil
    }

    /// One letter off, in the part of the word that never changes. A wrong letter in the ending is a wrong form, even if there is
    /// no such form: that's what the exercises are about. In words without other forms, only the last vowel counts as the ending.
    static func isTypo(typed: String, expected: String, lexicon: FormLexicon) -> Bool {
        let t = Array(Normalizer.folded(typed)), e = Array(Normalizer.folded(expected))
        guard expected.count >= minTypoLength, !lexicon.knows(typed), levenshtein(t, e) == 1 else { return false }
        let place = start(t, sharedWith: e).count
        if t.count > e.count, place > 0, t[place] == t[place - 1] { return true }  // a key pressed twice
        let ending = lexicon.stem(of: expected).map { max($0, e.count - 3) } ?? e.count - ("aeiou".contains(e[e.count - 1]) ? 1 : 0)
        return place < ending
    }

    /// The right word with a wrong ending: one that an exercise warns of (gladana), or any other (plaču, before the they-form is taught).
    static func isEnding(typed: String, expected: String, lexicon: FormLexicon) -> Bool {
        // A word of the course is another word, not a wrong form of this one.
        guard let stem = lexicon.stem(of: expected), !lexicon.knows(typed) || lexicon.point(warningOf: typed) != nil else { return false }
        let t = Array(Normalizer.folded(typed)), e = Array(Normalizer.folded(expected))
        let shared = start(t, sharedWith: e).count
        guard shared >= stem else { return false }
        return stem >= 3 ? abs(t.count - e.count) <= 2 : shared >= 2 && levenshtein(t, e) == 1
    }

    /// crnoga for crnog, velikome for velikom: the longer forms are just as right.
    static func isLongForm(typed: String, expected: String, lexicon: FormLexicon) -> Bool {
        let more: [String]
        switch expected.suffix(2) {
        case "og", "eg": more = ["a"]
        case "om": more = ["e", "u"]
        case "em": more = ["u"]
        default: return false
        }
        guard more.contains(where: { typed == expected + $0 }) else { return false }
        return lexicon.analyses(of: expected).contains {
            $0.tags.hasPrefix("A, male") || $0.tags.hasPrefix("masc or neut DL") || $0.lemma.hasSuffix("ki")  // na hrvatskome
        }
    }

    /// The letters two words have in common from the start.
    static func start(_ a: [Character], sharedWith b: [Character]) -> [Character] {
        zip(a, b).prefix { $0 == $1 }.map(\.0)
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
