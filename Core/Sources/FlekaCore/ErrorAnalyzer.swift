import Foundation

/// How an exercise asks for the answer. A form you can pick but not type needs typing, not more picking.
public enum PracticeMode: String, Codable, Sendable, CaseIterable {
    case choose, build, listen, type, speak
}

public extension Exercise {
    var mode: PracticeMode {
        switch type {
        case .meaning?, .pickSentence?, .ask?, .picture?, .pickForm?, .chips?, .spot?, .match?: return .choose
        case .build?: return .build
        case .hear?, .heard?, .listen?: return .listen
        case .speak?, .say?: return .speak
        default: return .type
        }
    }
}

/// One cause found in a wrong answer.
public struct Finding: Codable, Sendable, Equatable {
    public enum Cause: String, Codable, Sendable {
        /// The right word in the wrong form, a little word, or the word order.
        case form, little, order
        /// A different or missing word; a wrong option; a wrong form you didn't notice; the meaning.
        case word, choice, overlooked, meaning
        /// Slips that say nothing about grammar.
        case spelling, speech
        /// "I don't know", and answers too far off to tell.
        case gaveUp, unclear
    }

    /// The `SpotKey` this counts against; nil for slips.
    public var key: String?
    public var cause: Cause
    public var typed: String?
    public var expected: String?
    /// The skill whose form you used instead.
    public var confusedWith: String?

    public init(key: String?, cause: Cause, typed: String? = nil, expected: String? = nil, confusedWith: String? = nil) {
        self.key = key
        self.cause = cause
        self.typed = typed
        self.expected = expected
        self.confusedWith = confusedWith
    }
}

/// A first try at one exercise.
public struct Attempt: Sendable, Equatable {
    public let exercise: Exercise
    public let right: Bool
    public var seconds: Int
    public var hint: Bool
    /// You opened the rule's card before you answered.
    public var openedRule = false
    public var findings: [Finding]
    /// Everything a right answer here shows you can do.
    public var tested: Set<String>

    public init(exercise: Exercise, right: Bool, seconds: Int = 0, hint: Bool = false, findings: [Finding] = [],
                tested: Set<String> = []) {
        self.exercise = exercise
        self.right = right
        self.seconds = seconds
        self.hint = hint
        self.findings = findings
        self.tested = tested
    }

    /// Sentences count once each, so repeating one doesn't look like progress.
    var sentence: String { exercise.sentence ?? exercise.id }
}

/// Works out why an answer was wrong, and what a right one proves.
public struct ErrorAnalyzer: Sendable {
    public let lexicon: FormLexicon
    let vocabulary: Vocabulary

    /// One analyzer for the whole course.
    public init(chapters: [Chapter]) {
        self.init(lexicon: FormLexicon(chapters: chapters), vocabulary: Vocabulary(chapters: chapters))
    }

    public init(lexicon: FormLexicon, vocabulary: Vocabulary) {
        self.lexicon = lexicon
        self.vocabulary = vocabulary
    }

    // MARK: - What a right answer proves

    public func tested(_ exercise: Exercise) -> Set<String> {
        // Reading aloud, the sentence is on screen; saying it, the recognizer may have smoothed over a wrong ending.
        guard exercise.mode != .speak else { return [] }
        if exercise.type == .picture { return Set([vocabulary.pictured(in: exercise).map { SpotKey.word($0.lemma).raw }].compactMap { $0 }) }
        let points = Set(exercise.points ?? [])
        var keys: Set<String> = []
        if let main = exercise.points?.first { keys.insert(SpotKey.point(main).raw) }
        switch exercise.type {
        case .match?:
            return []
        case .meaning?, .heard?, .ask?:
            keys.formUnion(vocabulary.lemmas(of: exercise).map { SpotKey.word($0).raw })
        case .pickSentence?:
            // The words themselves, and the forms that the other sentences get wrong.
            keys.formUnion(vocabulary.lemmas(of: exercise).map { SpotKey.word($0).raw })
            let right = Normalizer.displayTokens(exercise.answer ?? "")
            for option in (exercise.options ?? []).map(Normalizer.displayTokens) where option.count == right.count {
                keys.formUnion(zip(option, right).filter { $0 != $1 }.compactMap { skill(of: $0.1, points: points) })
            }
        case .pickForm?, .chips?, .fill?:
            if let answer = exercise.answer, let key = skill(of: Blank.fill(exercise.prompt ?? "", with: answer).word, points: points) {
                keys.insert(key)
            }
        case .spot?:
            if let right = spotPair(exercise)?.right, let key = skill(of: right, points: points) { keys.insert(key) }
        default:
            let words = Normalizer.displayTokens(exercise.acceptedAnswers.first ?? "")
            keys.formUnion(words.compactMap { skill(of: $0, points: points) })
            if words.count > 2, hasSecondPlaceWord(words) { keys.insert("order") }
            keys.formUnion(vocabulary.lemmas(of: exercise).map { SpotKey.word($0).raw })
        }
        return keys
    }

    /// The one skill a word form shows; nil if it could be several.
    func skill(of word: String, points: Set<String> = []) -> String? {
        let folded = Normalizer.folded(word)
        // mi and ti are we and you, or to me and to you: the rule at hand tells which.
        if ["mi", "ti"].contains(folded), Skill.with(id: "pron-dl")?.points.contains(where: points.contains) == true { return "pron-dl" }
        if let little = Skill.id(littleWord: folded, points: points) { return little }
        let ids = Set(lexicon.analyses(of: word).map { Skill.id(tags: $0.tags, lemma: $0.lemma, points: points) })
        if ids.count == 1 { return ids.first ?? nil }
        // jabuke is apples, or of an apple: again the rule at hand decides.
        let own = ids.compactMap { $0 }.filter { Skill.with(id: $0)?.points.contains(where: points.contains) == true }
        return own.count == 1 ? own[0] : nil
    }

    /// The wrong word shown in a find-the-mistake item and what it should be.
    func spotPair(_ exercise: Exercise) -> (wrong: String, right: String)? {
        let shown = exercise.tiles ?? []
        let right = Normalizer.displayTokens(exercise.acceptedAnswers.first ?? "")
        guard let answer = exercise.answer, shown.count == right.count,
              let index = shown.firstIndex(where: { Normalizer.folded($0) == Normalizer.folded(answer) }) else { return nil }
        return (shown[index], right[index])
    }

    private func hasSecondPlaceWord(_ words: [String]) -> Bool {
        words.contains { AnswerChecker.secondPosition.contains(Normalizer.folded($0)) }
    }

    // MARK: - Why a wrong answer was wrong

    /// `known` are the grammar points taught so far: an error on a rule you haven't had yet counts
    /// for the exercise's own point instead.
    public func findings(for exercise: Exercise, typed: String?, result: CheckResult?, gaveUp: Bool = false,
                         known: Set<String>) -> [Finding] {
        let taught = known.union(exercise.points ?? [])
        let point = exercise.points?.first.map { SpotKey.point($0).raw }
        func usable(_ id: String?) -> String? {
            guard let id, Skill.with(id: id)?.isTaught(taught) == true else { return nil }
            return id
        }
        let answer = exercise.acceptedAnswers.first
        let points = Set(exercise.points ?? [])
        /// A made-up form (pasa for psa) still shows which form was needed.
        func missed(_ right: String, about point: String?) -> String? {
            guard let point, taught.contains(point) else { return nil }
            let needed = skill(of: right, points: points)
            return needed.flatMap { Skill.with(id: $0) }?.points.contains(point) == true ? needed : SpotKey.point(point).raw
        }

        if exercise.type == .picture {
            let lemma = vocabulary.pictured(in: exercise)?.lemma
            return [Finding(key: lemma.map { SpotKey.word($0).raw }, cause: gaveUp ? .gaveUp : .word, expected: lemma)]
        }
        if gaveUp {
            var key = point
            if exercise.type == .pickForm || exercise.type == .chips || exercise.type == .fill, let option = exercise.answer {
                key = usable(skill(of: Blank.fill(exercise.prompt ?? "", with: option).word, points: points)) ?? point
            }
            return [Finding(key: key, cause: .gaveUp, expected: answer)]
        }
        switch exercise.type {
        case .speak?, .say?:
            return [Finding(key: nil, cause: .speech, typed: typed, expected: answer)]
        case .meaning?, .heard?:
            return [Finding(key: point, cause: .meaning, typed: typed, expected: exercise.answer)]
        case .ask?:
            // "Who is she waiting for?" Goran. or Gorana.: one word in two forms shows the rule you missed.
            let found = classify(typed: typed, expected: exercise.answer, points: points)
            return [Finding(key: usable(found?.key) ?? point, cause: .choice, typed: typed, expected: exercise.answer,
                            confusedWith: found?.confusedWith)]
        case .spot?:
            // Without a pair, nothing was wrong, and you thought there was.
            guard let pair = spotPair(exercise) else { return [Finding(key: point, cause: .unclear)] }
            // You found it, but your correction was wrong too.
            if let result { return sentenceFindings(exercise, typed: typed, result: result, point: point, usable: usable, missed: missed) }
            let found = classify(typed: pair.wrong, expected: pair.right, points: points)
            return [Finding(key: usable(found?.key) ?? point, cause: .overlooked, typed: pair.wrong, expected: pair.right,
                            confusedWith: found?.confusedWith)]
        case .pickForm?, .chips?:
            guard let typed, let option = exercise.answer else { return [Finding(key: point, cause: .unclear)] }
            let prompt = exercise.prompt ?? ""
            let wrong = Blank.fill(prompt, with: typed).word, right = Blank.fill(prompt, with: option).word
            let found = classify(typed: wrong, expected: right, points: points)
            var key = usable(found?.key)
            if key == nil, lexicon.analyses(of: wrong).isEmpty { key = missed(right, about: exercise.points?.first) }
            return [Finding(key: key ?? point, cause: .choice, typed: wrong, expected: right, confusedWith: found?.confusedWith)]
        default:
            guard let result else { return [Finding(key: point, cause: .unclear, typed: typed, expected: answer)] }
            return sentenceFindings(exercise, typed: typed, result: result, point: point, usable: usable, missed: missed)
        }
    }

    /// Slips in an answer that still counted: they go in the log and nowhere else.
    public func slips(in result: CheckResult?) -> [Finding] {
        (result?.flags ?? []).compactMap { flag in
            switch flag {
            case let .missingDiacritics(typed, expected), let .cSwap(typed, expected), let .typo(typed, expected):
                return Finding(key: nil, cause: .spelling, typed: typed, expected: expected)
            case .wordOrder:
                return nil
            }
        }
    }

    private func sentenceFindings(_ exercise: Exercise, typed: String?, result: CheckResult, point: String?,
                                  usable: (String?) -> String?, missed: (String, String?) -> String?) -> [Finding] {
        let words = Normalizer.displayTokens(result.closestAnswer)
        let points = Set(exercise.points ?? [])
        if result.wordOrderOnly {
            let key = hasSecondPlaceWord(words) ? usable("order") : nil
            return [Finding(key: key ?? point, cause: .order, typed: typed, expected: result.closestAnswer)]
        }
        let real = result.edits.filter { !$0.isTypo }
        // Mostly something else: no single cause to name.
        if result.diagnoses.count + real.count > max(2, words.count / 2) {
            return [Finding(key: point, cause: .unclear, typed: typed, expected: result.closestAnswer)]
        }
        // Points like greetings or numbers are about the words themselves.
        let mainPoint = exercise.points?.first
        let isLexical = mainPoint.map { id in !Skill.all.contains { $0.points.contains(id) } } ?? false
        var out: [Finding] = []
        func add(_ finding: Finding) {
            if finding.key == nil || !out.contains(where: { $0.key == finding.key }) { out.append(finding) }
        }
        for d in result.diagnoses {
            add(Finding(key: usable(Skill.id(tags: d.expectedTags, lemma: d.lemma, points: points)) ?? point, cause: .form, typed: d.typed,
                        expected: d.expected, confusedWith: Skill.id(tags: d.typedTags, lemma: d.lemma)))
        }
        for edit in result.edits {
            if edit.isTypo {
                add(Finding(key: nil, cause: .spelling, typed: edit.typed, expected: edit.expected))
            } else if let found = classify(typed: edit.typed, expected: edit.expected, points: points), let key = usable(found.key) {
                add(Finding(key: key, cause: .little, typed: edit.typed, expected: edit.expected))
            } else if let typed = edit.typed, let expected = edit.expected, let lesson = lexicon.point(warningOf: typed),
                      AnswerChecker.levenshtein(Array(Normalizer.folded(typed)), Array(Normalizer.folded(expected))) <= 2 {
                add(Finding(key: missed(expected, lesson) ?? point, cause: .form, typed: typed, expected: expected))
            } else if edit.isEnding, let expected = edit.expected {
                add(Finding(key: usable(skill(of: expected, points: points)) ?? point, cause: .form, typed: edit.typed, expected: expected))
            } else if let expected = edit.expected {
                let lemma = vocabulary.entry(expected)?.lemma
                let key = isLexical ? point : lemma.map { SpotKey.word($0).raw } ?? point
                add(Finding(key: key, cause: .word, typed: edit.typed, expected: expected))
            } else {
                add(Finding(key: nil, cause: .word, typed: edit.typed))
            }
        }
        if out.isEmpty || out.allSatisfy({ $0.key == nil && $0.cause == .word }) {
            return [Finding(key: point, cause: .unclear, typed: typed, expected: result.closestAnswer)]
        }
        return out
    }

    /// The skill two words differ in: a form of the same word, or a little word that is wrong, missing or extra.
    func classify(typed: String?, expected: String?, points: Set<String> = []) -> (key: String, confusedWith: String?)? {
        if let typed, let expected, let d = AnswerChecker.diagnose(typed: Normalizer.basic(typed), expected: Normalizer.basic(expected),
                                                                  lexicon: lexicon),
           let key = Skill.id(tags: d.expectedTags, lemma: d.lemma, points: points) {
            return (key, Skill.id(tags: d.typedTags, lemma: d.lemma))
        }
        let t = typed.flatMap { Skill.id(littleWord: Normalizer.folded($0), points: points) }
        let e = expected.flatMap { Skill.id(littleWord: Normalizer.folded($0), points: points) }
        if e == "neg" || t == "neg" { return ("neg", nil) }
        if let e { return (e, nil) }
        if expected == nil, let t { return (t, nil) }
        return nil
    }

    /// Errors Gemini found in a writing task, filed like typed answers.
    public func writingFinding(wrong: String, right: String, category: String, known: Set<String>) -> Finding {
        if category == "spelling" { return Finding(key: nil, cause: .spelling, typed: wrong, expected: right) }
        let task = Exercise(id: "writing", kind: ExerciseKind.write.rawValue, answers: [right])
        let result = AnswerChecker.check(wrong, accepted: [right], lexicon: lexicon)
        let found = result.accepted ? [] : findings(for: task, typed: wrong, result: result, known: known)
        if let hit = found.first(where: { $0.key != nil }) {
            return Finding(key: hit.key, cause: hit.cause, typed: wrong, expected: right, confusedWith: hit.confusedWith)
        }
        let guess = ["clitic_order": "order", "preposition": "prep", "negation": "neg"][category]
        let key = guess.flatMap { Skill.with(id: $0)?.isTaught(known) == true ? $0 : nil }
        return Finding(key: key, cause: key == nil ? .unclear : .little, typed: wrong, expected: right)
    }
}

/// Decides which grammar point a wrong answer counts against.
public enum Blame {
    /// First-try results for the points of these exercises. Slips, vocabulary and reading aloud leave
    /// them alone; an error on another rule does too (see `movedResults`).
    public static func results(_ attempts: [Attempt]) -> [String: PointResult] {
        var out: [String: PointResult] = [:]
        for attempt in attempts where attempt.exercise.mode != .speak && attempt.exercise.type != .picture {
            let points = attempt.exercise.points ?? []
            if attempt.right {
                for point in points {
                    out[point, default: PointResult()].correct += 1
                    out[point, default: PointResult()].total += 1
                }
            } else {
                for point in blamed(attempt) { out[point, default: PointResult()].total += 1 }
            }
        }
        return out
    }

    /// The first question on each rule, which shows what you remembered; from then on, the lesson helps. `knew` is false if you
    /// had to open the rule's card. Rules an error had nothing to do with are left out.
    static func firstTries(_ attempts: [Attempt]) -> [String: (knew: Bool, mode: PracticeMode)] {
        var out: [String: (knew: Bool, mode: PracticeMode)] = [:]
        for attempt in attempts where attempt.exercise.mode != .speak && attempt.exercise.type != .picture {
            let points = attempt.exercise.points ?? []
            for point in attempt.right ? points : Array(blamed(attempt)) where out[point] == nil {
                out[point] = (attempt.right && !(attempt.openedRule && point == points.first), attempt.exercise.mode)
            }
        }
        return out
    }

    /// Rules you got right with their card open.
    static func helped(_ attempts: [Attempt]) -> Set<String> {
        Set(attempts.filter { $0.openedRule && $0.right }.compactMap { $0.exercise.points?.first })
    }

    static func blamed(_ attempt: Attempt) -> Set<String> {
        let points = Set(attempt.exercise.points ?? [])
        var out: Set<String> = []
        for key in attempt.findings.compactMap(\.key) {
            switch SpotKey(key) {
            case let .point(id): out.insert(id)
            case let .skill(id): out.formUnion(points.intersection(Skill.with(id: id)?.points ?? []))
            case .word: break
            }
        }
        return out
    }

    /// Results for skills missed in exercises about something else, with the times you got them right here.
    static func movedResults(_ attempts: [Attempt]) -> [String: PointResult] {
        var out: [String: PointResult] = [:]
        for attempt in attempts where !attempt.right {
            let points = Set(attempt.exercise.points ?? [])
            for key in attempt.findings.compactMap(\.key) {
                guard case let .skill(id) = SpotKey(key), let skill = Skill.with(id: id),
                      points.isDisjoint(with: skill.points) else { continue }
                out[id, default: PointResult()].total += 1
            }
        }
        for id in out.keys {
            let right = attempts.filter { $0.right && $0.tested.contains(id) }.count
            out[id]?.correct += right
            out[id]?.total += right
        }
        return out
    }
}
