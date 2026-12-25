import Foundation

/// What the grader says about an answer in your own words.
public struct GradeResult: Decodable, Equatable, Sendable {
    public struct Fix: Decodable, Equatable, Hashable, Identifiable, Sendable {
        public var id: String { wrong + " → " + right }
        public let wrong: String
        public let right: String
        public let category: String
        public let explanation: String

        public init(wrong: String, right: String, category: String, explanation: String) {
            (self.wrong, self.right, self.category, self.explanation) = (wrong, right, category, explanation)
        }
    }

    /// What Grandma says back, in a chat.
    public struct Reply: Decodable, Equatable, Sendable {
        public let hr: String
        public let en: String
        /// The first words of a possible answer, for when you're stuck.
        public var start: String?

        public init(hr: String, en: String, start: String? = nil) { (self.hr, self.en, self.start) = (hr, en, start) }
    }

    public let isCorrect: Bool
    public let corrected: String
    public let errors: [Fix]
    public var reply: Reply?

    enum CodingKeys: String, CodingKey {
        case isCorrect = "is_correct", corrected, errors, reply
    }

    public init(isCorrect: Bool, corrected: String, errors: [Fix], reply: Reply? = nil) {
        (self.isCorrect, self.corrected, self.errors, self.reply) = (isCorrect, corrected, errors, reply)
    }
}

/// "Your turn" as a chat: how many answers a chapter asks for, and what Grandma does after each.
public enum Chat: Equatable, Sendable {
    /// She asks back.
    case question
    /// She says something nice, and that's it.
    case lastWord

    /// One thing you said, and what she said to it.
    public struct Exchange: Equatable, Sendable {
        public let you: String
        public let grandma: String
        public init(you: String, grandma: String) { (self.you, self.grandma) = (you, grandma) }
    }

    /// From EC 5 on you can answer whom, what and where. Until then, you say one thing.
    public static func answers(chapter: Int) -> Int { chapter < 5 ? 1 : 3 }

    /// What she does after your answer number `answer`, counted from 1. In EC 1 there are only single words to react to.
    public static func after(answer: Int, chapter: Int) -> Chat? {
        chapter < 2 ? nil : answer < answers(chapter: chapter) ? .question : .lastWord
    }
}

/// What the app and the grader (Gemini) say to each other: the prompt, the JSON it has to answer with, and how that is read.
/// Sending it is the app's part.
public enum Grading {
    /// The words you've met, as Grandma gets to see them: no names, and each word once, whatever it means.
    public static func words(_ lemmas: Set<String>, vocabulary: Vocabulary) -> [String] {
        // The helper of the past, past³, is a form of biti.
        Set(lemmas.compactMap(vocabulary.word(lemma:)).filter { !$0.isName && !$0.lemma.hasSuffix("³") }.map(\.name)).sorted()
    }

    /// The body of a request. `chat` is nil for a writing task on its own; `earlier` is the chat so far.
    public static func body(answer: String, task: String, chapter: Int, chat: Chat? = nil, earlier: [Chat.Exchange] = [],
                            words: [String] = [], thinking: Bool = true) -> [String: Any] {
        request(system: instructions(chapter: chapter, chat: chat, words: words),
                user: message(answer: answer, task: task, earlier: earlier), schema: schema(chat), thinking: thinking)
    }

    /// A question to Gemini that has to be answered in JSON.
    static func request(system: String, user: String, schema: [String: Any], thinking: Bool) -> [String: Any] {
        var generation: [String: Any] = ["temperature": 0.1, "responseMimeType": "application/json", "responseSchema": schema]
        if thinking { generation["thinkingConfig"] = ["thinkingLevel": "low"] }
        return [
            "systemInstruction": ["parts": [["text": system]]],
            "contents": [["role": "user", "parts": [["text": user]]]],
            "generationConfig": generation,
        ]
    }

    /// What the service wrote; nil if it wrote nothing. What the model thought along the way is left out.
    static func text(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = (json["candidates"] as? [[String: Any]])?.first?["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]] else { return nil }
        return parts.filter { ($0["thought"] as? Bool) != true }.compactMap { $0["text"] as? String }.joined()
    }

    static func message(answer: String, task: String, earlier: [Chat.Exchange]) -> String {
        let chat = earlier.map { "Learner: \($0.you)\nBaka Mara: \($0.grandma)\n" }.joined()
        return "Task: \(task)\n" + (chat.isEmpty ? "" : "The chat so far, already corrected:\n\(chat)") + "Learner's answer: \(answer)"
    }

    static func instructions(chapter: Int, chat: Chat?, words: [String]) -> String {
        """
        You are a meticulous, friendly Croatian teacher checking a short answer (one to three sentences) \
        written by an adult learner. The learner follows the free course Easy Croatian (EC) and has finished \
        EC chapters 1 to \(chapter). The task they were given is included; use it to understand what they meant.

        Rules:
        1. Correct only real errors in standard Croatian (ijekavian). Do not rewrite for style, and do not judge \
        what they chose to write about. If the answer is grammatical and natural, return is_correct = true, \
        corrected = the input unchanged, and an empty errors list.
        2. Accept colloquial and regional forms that EC teaches, such as "doma" for "kući".
        3. Missing diacritics (c for č or ć, z for ž, s for š, dj for đ) are errors with category "spelling". \
        Confusing č and ć is also "spelling".
        4. For each error give the exact wrong words copied from the input, their replacement, one category, and an \
        explanation in English of at most 20 words that names the rule in EC terms. Name cases as the course does: \
        nominative, accusative, genitive, DL, instrumental, vocative. Example: "volim takes the accusative: kava -> kavu". Give ec_chapter only if you know which EC chapter teaches the rule.
        5. corrected = the full corrected answer, changing as little as possible.
        6. The answer may have been dictated: ignore punctuation and capital letters.\(chat.map { "\n" + reply($0, chapter: chapter, words: words) } ?? "")

        Return only JSON that matches the response schema.
        """
    }

    /// Rule 7: the learner talks to Grandma, who has to stay within what they know.
    static func reply(_ chat: Chat, chapter: Int, words: [String]) -> String {
        let react = "React to what they said in this answer. If they asked you something, answer it."
        let ask = switch chat {
        case .question: """
            \(react) Then ask exactly one short question that follows from it, that they can answer with what they have learned, \
            and that they haven't answered yet, here or before. start = the first two or three words of a possible answer to your question.
            """
        case .lastWord: "\(react) One short, friendly sentence, and don't ask anything."
        }
        let known = words.isEmpty ? "very common ones" : "from the list below, in any form, or words the learner used"
        return """
        7. reply: you are also Baka Mara, a warm Croatian grandma chatting with the learner. \(ask) \
        hr = your words in Croatian, at most 12 of them, \(known), \
        \(chapter < 24 ? "in the present tense only" : "in the present or past tense"); en = the same in English. \
        Say ti to the learner, but leave the word itself out, as Croatian does: Voliš li kavu? Unless their answer shows it, avoid forms that depend on whether they are a man or a woman.\
        \(words.isEmpty ? "" : "\nWords the learner knows: \(words.joined(separator: ", ")).")
        """
    }

    static func schema(_ chat: Chat?) -> [String: Any] {
        func object(_ properties: [String: Any], _ required: [String]) -> [String: Any] {
            ["type": "OBJECT", "properties": properties, "required": required]
        }
        let text = ["type": "STRING"]
        var properties: [String: Any] = [
            "is_correct": ["type": "BOOLEAN"],
            "corrected": text,
            "errors": ["type": "ARRAY", "items": object([
                "wrong": text,
                "right": text,
                "category": ["type": "STRING", "enum": ["case", "agreement", "verb_form", "aspect", "clitic_order",
                                                         "preposition", "negation", "spelling", "word_choice", "other"]],
                "explanation": text,
                "ec_chapter": ["type": "INTEGER", "nullable": true],
            ], ["wrong", "right", "category", "explanation"])],
        ]
        var required = ["is_correct", "corrected", "errors"]
        if let chat {
            properties["reply"] = chat == .question ? object(["hr": text, "en": text, "start": text], ["hr", "en", "start"])
                : object(["hr": text, "en": text], ["hr", "en"])
            required.append("reply")
        }
        return object(properties, required)
    }

    /// The grade in the service's answer; nil if there is none.
    /// The verdict always fits the list below it: with an error it's wrong, and without one, if nothing changed, it's right.
    public static func result(from data: Data, answer: String) -> GradeResult? {
        guard let text = text(from: data), let read = try? JSONDecoder().decode(GradeResult.self, from: Data(text.utf8)) else { return nil }
        var seen: Set<String> = []
        let errors = read.errors.filter { $0.wrong != $0.right && seen.insert($0.id).inserted }
        let same = Normalizer.tokens(read.corrected) == Normalizer.tokens(answer)
        // An empty reply is none.
        let reply = read.reply.flatMap { $0.hr.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : $0 }
        return GradeResult(isCorrect: errors.isEmpty && (read.isCorrect || same), corrected: read.corrected, errors: errors, reply: reply)
    }
}
