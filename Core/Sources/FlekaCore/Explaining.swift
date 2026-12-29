import Foundation

/// A wrong answer and everything Fleka knows about it, for "Explain my mistake".
public struct Mistake: Equatable, Hashable, Identifiable, Sendable {
    public var id: Self { self }
    /// What the question asked for: "Translate into Croatian."
    public let task: String
    /// What stood there to work with: a sentence with a gap or a mistake, or one to understand.
    public let shown: String?
    public let english: String?
    /// Your answer as a whole sentence, or nil if you said you didn't know.
    public let answer: String?
    /// The first one is the one Fleka shows.
    public let right: [String]
    public let rule: String?
    /// What Fleka has already said about it.
    public let notes: [String]
    public let chapter: Int
    /// You put the Croatian together yourself, so there may be more right answers than Fleka knows.
    public let couldBeRight: Bool
    /// The question was what a Croatian sentence means.
    let isAboutMeaning: Bool

    /// Nil where there is nothing to explain: pairs and pictures are about knowing a word, and what the microphone heard
    /// may not be what you said.
    public init?(exercise: Exercise, sentence: Sentence?, answer: String?, point: GrammarPoint?, notes: [String], chapter: Int) {
        let prompt = exercise.prompt
        var shown = prompt, right = exercise.acceptedAnswers, answer = answer
        switch exercise.type {
        case .translate?: task = "Translate into Croatian."; shown = nil
        case .pickSentence?: task = "Pick the Croatian sentence that says what the English says."; shown = nil
        case .build?: task = "Put the English into Croatian with word tiles."; shown = nil
        case .fill?: task = "Type the missing word."
        case .pickForm?, .chips?:
            task = "Pick the form that fits the gap."
            answer = answer.map { Blank.fill(prompt ?? "", with: $0).sentence }
            right = exercise.answer.map { [Blank.fill(prompt ?? "", with: $0).sentence] } ?? []
        case .spot?: task = "Find the word that's wrong, if there is one, and correct it."
        case .listen?: task = "Write down the Croatian sentence you hear."; shown = nil
        case .hear?: task = "Put together the Croatian sentence you hear."; shown = nil
        case .meaning?, .heard?:
            task = exercise.type == .heard ? "Listen, and pick what it means." : "Pick what it means."
            shown = sentence?.hr ?? prompt
            right = exercise.answer.map { [$0] } ?? []
        case .ask?:
            task = "Answer the question about the sentence: \(prompt ?? "")"
            shown = sentence?.hr
            right = exercise.answer.map { [$0] } ?? []
        default: return nil
        }
        guard !right.isEmpty else { return nil }
        self.shown = shown
        self.answer = answer?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.right = Array(right.prefix(6))
        couldBeRight = answer != nil && [.translate, .build, .fill].contains(exercise.type)
        isAboutMeaning = [.meaning, .heard, .ask].contains(exercise.type)
        // What it means is the question there, or the answer.
        english = [.meaning, .heard].contains(exercise.type) ? nil : exercise.en ?? sentence?.en
        // "Who or what? Ask koga for people", but "Your own: svoj. If it belongs to".
        let rule = point.map { point in
            [point.title, point.rule].compactMap { $0 }.joined(separator: point.title.last?.isPunctuation == true ? " " : ". ")
        }
        self.rule = rule
        self.notes = notes.filter { note in !(rule?.contains(note) ?? false) }
        self.chapter = chapter
    }
}

/// What Gemini says about a mistake.
public struct Explanation: Equatable, Sendable {
    /// Gemini finds nothing wrong with your answer: Fleka only didn't have it on its list.
    public let alsoRight: Bool
    /// What's wrong with it, in English, with the Croatian words in **bold**.
    public let why: String

    public init(alsoRight: Bool = false, why: String) { (self.alsoRight, self.why) = (alsoRight, why) }
}

/// "Explain my mistake": what Gemini is asked, and how its answers are read. It explains in English and quotes Croatian that is
/// already there. Rules, new Croatian to learn from and comparisons with German come from the course: in a test in December 2026,
/// what Gemini said about the sentence itself held up, but not its rules of thumb and its German.
public enum Explaining {
    /// Asks what's wrong with an answer.
    public static func body(_ mistake: Mistake, thinking: Bool = true) -> [String: Any] {
        Grading.request(system: instructions(mistake), user: message(mistake), schema: [
            "type": "OBJECT", "properties": ["why": ["type": "STRING"]], "required": ["why"],
        ], thinking: thinking)
    }

    /// Asks if an answer is right after all, without a word about Fleka's own. Told that an answer is wrong, Gemini finds a
    /// reason even where there is none: in the test, it let only 8 of 27 right answers count.
    public static func judgeBody(_ mistake: Mistake, thinking: Bool = true) -> [String: Any] {
        Grading.request(system: judge, user: "English: \(mistake.english ?? "")\nCroatian: \(mistake.answer ?? "")", schema: [
            "type": "OBJECT", "properties": ["corrected": ["type": "STRING"], "right": ["type": "BOOLEAN"]], "required": ["corrected", "right"],
        ], thinking: thinking)
    }

    static func message(_ mistake: Mistake) -> String {
        var lines = ["Question: \(mistake.task)"]
        if let shown = mistake.shown { lines.append("Shown: \(shown)") }
        if let english = mistake.english { lines.append("English: \(english)") }
        lines.append(mistake.answer.map { "Learner's answer: \($0)" } ?? "The learner didn't know.")
        lines.append("Right: \(mistake.right[0])")
        if mistake.right.count > 1 { lines.append("Also accepted: \(mistake.right.dropFirst().joined(separator: " | "))") }
        if let word = swapped(mistake) { lines.append("Only one word differs: theirs is \(word.theirs), Right has \(word.right).") }
        if let rule = mistake.rule { lines.append("Rule practised: \(rule)") }
        if !mistake.notes.isEmpty { lines.append("The app has said: \(mistake.notes.joined(separator: " "))") }
        return lines.joined(separator: "\n")
    }

    /// The word of yours and the one in Fleka's answer, where the two differ in that word only. Named for Gemini, which once
    /// read a smeđog as the smeđeg it expected.
    static func swapped(_ mistake: Mistake) -> (theirs: String, right: String)? {
        guard !mistake.isAboutMeaning, let answer = mistake.answer else { return nil }
        let theirs = Normalizer.displayTokens(answer), right = Normalizer.displayTokens(mistake.right[0])
        guard theirs.count == right.count else { return nil }
        let apart = theirs.indices.filter { theirs[$0].lowercased() != right[$0].lowercased() }
        return apart.count == 1 ? (theirs[apart[0]], right[apart[0]]) : nil
    }

    static func instructions(_ mistake: Mistake) -> String {
        let answered = mistake.answer != nil
        let task = !answered ? "how the right answer is put together."
            : mistake.isAboutMeaning ? "what in the Croatian gives the right answer away, and why it isn't theirs."
            : "what doesn't work in their answer or what it says instead, and how the right one differs."
        return """
        You are a meticulous teacher of Croatian. An adult learner \(answered ? "answered" : "couldn't answer") a question in an app that \
        follows the free course Easy Croatian (EC)\(answered ? ", the app marked it wrong, and they ask why" : " and wants it explained"). \
        They have finished EC chapters 1 to \(mistake.chapter).

        why = at most 40 words of plain English: \(task)
        - Explain the mistake they made, even if it isn't about the rule. With several, take the one that matters most.
        - Their answer and the right one may differ by a single letter. Read theirs letter by letter, and quote it exactly as written.
        - Stay with this sentence. The app shows the rule next to your explanation, so give no rule or tip of your own (*always*, \
        *all nouns*, *use it for ...*) and no other examples.
        - The right answer and the rule are correct: never contradict them, and don't repeat what the app has said.
        - Claim only what you are certain of. Never say that something can't be said if a Croatian might say it.
        - Put Croatian words in **bold**. Only quote Croatian from the question and the answers, or forms you are certain of.
        - Everyday words: object, ending, feminine, *where*, *to whom*, *of*. Name a case as the course does (nominative, accusative, \
        genitive, DL, instrumental, vocative) and say what it does here. Compare with no other language. No praise, no apology.

        Return only JSON that matches the response schema.
        """
    }

    static let judge = """
    You are a native speaker of Croatian and read what learners write. You get what they want to say, in English, and their sentence.

    1. corrected = their sentence, changed only as far as it has to be. Copy it unchanged if a Croatian could say it like that and \
    means what the English means.
    2. right = true if you left it unchanged.
    - These are fine: everyday speech, another word or phrase for the same thing, another word order that Croatians use, a long pronoun \
    for emphasis, a question asked by tone of voice, *je* left out after *me*, *te* or *se*. Don't improve the style.
    - These are not: a wrong ending or gender, a missing word, a wrong preposition, a little word such as *se*, *sam*, *me* or *li* in the \
    wrong place.
    - It has to fit the English, and what stands there in brackets: who speaks, who is spoken to, what *it* is.
    - Ignore punctuation, capital letters and missing hooks (c for č or ć).

    Return only JSON that matches the response schema.
    """

    private struct Why: Decodable { let why: String }
    private struct Verdict: Decodable { let corrected: String, right: Bool }

    /// The explanation in the service's answer; nil if there is none, or if it calls an answer right that can't be: a form
    /// you picked is one of Fleka's own wrong ones.
    public static func why(from data: Data, for mistake: Mistake) -> String? {
        let why = read(Why.self, from: data)?.why.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if why.isEmpty || (!mistake.couldBeRight && mistake.answer != nil && callsItRight(why)) { return nil }
        return why
    }

    private static func callsItRight(_ why: String) -> Bool {
        [#"\b(your|their) answer (\*\*[^*]+\*\* )?(is|was) (actually |indeed |also |in fact )*(correct|right)\b(?!,? but)"#,
         #"technical error"#]
            .contains { why.range(of: $0, options: [.regularExpression, .caseInsensitive]) != nil }
    }

    /// Right only if it also left your answer as it was.
    public static func isRight(_ mistake: Mistake, from data: Data) -> Bool {
        guard mistake.couldBeRight, let answer = mistake.answer, let verdict = read(Verdict.self, from: data) else { return false }
        return verdict.right && Normalizer.folded(verdict.corrected) == Normalizer.folded(answer)
    }

    private static func read<Answer: Decodable>(_ type: Answer.Type, from data: Data) -> Answer? {
        Grading.text(from: data).flatMap { try? JSONDecoder().decode(type, from: Data($0.utf8)) }
    }
}
