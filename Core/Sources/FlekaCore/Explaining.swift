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

    /// Nil where there is nothing to explain: pairs and pictures are about knowing a word, and what the microphone heard
    /// may not be what you said.
    public init?(exercise: Exercise, sentence: Sentence?, answer: String?, point: GrammarPoint?, notes: [String], chapter: Int) {
        let prompt = exercise.prompt
        var shown = prompt, right = exercise.acceptedAnswers, answer = answer
        switch exercise.type {
        case .translate?: task = "Translate into Croatian."; shown = nil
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
        // What it means is the question there, or the answer.
        let asksMeaning = [.meaning, .heard].contains(exercise.type)
        english = asksMeaning ? nil : exercise.en ?? sentence?.en
        let rule = point.map { point in [point.title, point.rule].compactMap { $0 }.joined(separator: ". ") }
        self.rule = rule
        self.notes = notes.filter { note in !(rule?.contains(note) ?? false) }
        self.chapter = chapter
    }
}

/// What Gemini says about a mistake.
public struct Explanation: Decodable, Equatable, Sendable {
    /// Your answer is right as well; Fleka only didn't have it on its list.
    public let alsoRight: Bool
    /// In English, with the Croatian words in **bold**.
    public let why: String

    enum CodingKeys: String, CodingKey { case verdict, why }

    public init(alsoRight: Bool, why: String) { (self.alsoRight, self.why) = (alsoRight, why) }

    public init(from decoder: Decoder) throws {
        let box = try decoder.container(keyedBy: CodingKeys.self)
        alsoRight = try box.decode(String.self, forKey: .verdict) == "also_right"
        why = try box.decode(String.self, forKey: .why).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

/// "Explain my mistake": what Gemini is asked, and how its answer is read. It explains in English and quotes Croatian that is
/// already there. New Croatian to learn from comes from the course.
public enum Explaining {
    public static func body(_ mistake: Mistake, german: Bool = false, thinking: Bool = true) -> [String: Any] {
        Grading.request(system: instructions(chapter: mistake.chapter, german: german), user: message(mistake), schema: [
            "type": "OBJECT",
            "properties": ["verdict": ["type": "STRING", "enum": ["wrong", "also_right"]], "why": ["type": "STRING"]],
            "required": ["verdict", "why"],
        ], thinking: thinking)
    }

    static func message(_ mistake: Mistake) -> String {
        var lines = ["Question: \(mistake.task)"]
        if let shown = mistake.shown { lines.append("Shown: \(shown)") }
        if let english = mistake.english { lines.append("English: \(english)") }
        lines.append(mistake.answer.map { "Learner's answer: \($0)" } ?? "The learner didn't know.")
        lines.append("Right: \(mistake.right[0])")
        if mistake.right.count > 1 { lines.append("Also accepted: \(mistake.right.dropFirst().joined(separator: " | "))") }
        if let rule = mistake.rule { lines.append("Rule practised: \(rule)") }
        if !mistake.notes.isEmpty { lines.append("The app has said: \(mistake.notes.joined(separator: " "))") }
        return lines.joined(separator: "\n")
    }

    static func instructions(chapter: Int, german: Bool) -> String {
        """
        You are a meticulous teacher of Croatian. An adult learner got a question wrong in an app that follows the free course \
        Easy Croatian (EC), and asks why. They have finished EC chapters 1 to \(chapter).

        1. First decide whether their answer is wrong at all. The app only knows the answers on its list. If theirs is correct, \
        natural standard Croatian and says the same as the English, verdict = "also_right", and why says what makes it right in one \
        sentence. Punctuation and capital letters don't matter. In doubt, verdict = "wrong".
        2. Otherwise verdict = "wrong", and why explains it in at most 45 words of plain English: what their answer says, or what \
        doesn't work in it, then how the right one differs and how to tell next time. Explain the mistake they made, even if it isn't \
        about the rule practised. With several, take the one that matters most.
        3. The right answer and the rule are correct. Never contradict them, and don't repeat what the app has said.
        4. Put Croatian words in **bold**. Only quote Croatian from the question and the answers, or forms you are certain of.
        5. Say it in everyday words: object, ending, feminine, *where* or *where to*. No case names. No praise, no apology.\
        \(german ? "\n6. The learner speaks German. Compare with German if that makes it clearer, and only then." : "")

        Return only JSON that matches the response schema.
        """
    }

    /// The explanation in the service's answer; nil if there is none.
    public static func result(from data: Data) -> Explanation? {
        guard let text = Grading.text(from: data), let read = try? JSONDecoder().decode(Explanation.self, from: Data(text.utf8)),
              !read.why.isEmpty else { return nil }
        return read
    }
}
