import Foundation

/// What the grader says about a written answer.
struct GradeResult: Decodable, Equatable {
    struct Fix: Decodable, Equatable, Hashable, Identifiable {
        var id: String { wrong + " → " + right }
        let wrong: String
        let right: String
        let category: String
        let explanation: String
    }

    struct Reply: Decodable, Equatable {
        let hr: String
        let en: String
    }

    let isCorrect: Bool
    let corrected: String
    let errors: [Fix]
    /// What Grandma says back, in a chat.
    var reply: Reply? = nil

    enum CodingKeys: String, CodingKey {
        case isCorrect = "is_correct", corrected, errors, reply
    }
}

enum GraderError: LocalizedError, Equatable {
    case noKey, offline, quota, badKey, server(String), unreadable

    var errorDescription: String? {
        switch self {
        case .noKey: return "Add your Gemini API key in Settings to get feedback on your writing."
        case .offline: return "Couldn't reach Gemini. Check your connection and try again."
        case .quota: return "Gemini's free daily limit is used up. Try again later, or compare with the example."
        case .badKey: return "Gemini didn't accept the API key. Check it in Settings."
        case let .server(detail): return "Gemini had a problem: \(detail)"
        case .unreadable: return "Gemini's answer couldn't be read. Try again."
        }
    }
}

/// Checks free writing with Gemini 3.1 Flash-Lite, which won the grading bake-off (30 of 30 exact fixes,
/// no false alarms). The key stays in the Keychain on this phone; the text you write is sent to Google.
enum GeminiGrader {
    static let model = "gemini-3.1-flash-lite"
    static let keyAccount = "gemini-api-key"

    /// In "Your turn", Grandma answers: with a question, or with a last word. A writing task on its own gets no reply.
    enum Chat { case question, lastWord }

    static var hasKey: Bool { !(Keychain.read(account: keyAccount) ?? "").isEmpty }

    static func grade(_ text: String, task: String, chapter: Int, chat: Chat? = nil) async throws -> GradeResult {
        guard let key = Keychain.read(account: keyAccount), !key.isEmpty else { throw GraderError.noKey }
        do {
            return try await send(text, task: task, chapter: chapter, chat: chat, key: key, thinking: true)
        } catch GraderError.server(let detail) where detail.lowercased().contains("thinking") {
            return try await send(text, task: task, chapter: chapter, chat: chat, key: key, thinking: false)
        }
    }

    private static func send(_ text: String, task: String, chapter: Int, chat: Chat?, key: String, thinking: Bool) async throws -> GradeResult {
        var generation: [String: Any] = [
            "temperature": 0.1,
            "responseMimeType": "application/json",
            "responseSchema": schema(chat),
        ]
        if thinking { generation["thinkingConfig"] = ["thinkingLevel": "low"] }
        let body: [String: Any] = [
            "systemInstruction": ["parts": [["text": instructions(chapter: chapter, chat: chat)]]],
            "contents": [["role": "user", "parts": [["text": "Task: \(task)\nLearner's answer: \(text)"]]]],
            "generationConfig": generation,
        ]
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent") else {
            throw GraderError.unreadable
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 30
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(key, forHTTPHeaderField: "x-goog-api-key")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let reply: (Data, URLResponse)
        do {
            reply = try await URLSession.shared.data(for: request)
        } catch {
            throw GraderError.offline
        }
        let (data, response) = reply
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status == 200 else {
            let detail = String(data: data, encoding: .utf8) ?? ""
            switch status {
            case 429: throw GraderError.quota
            case 400 where detail.contains("API_KEY_INVALID"), 401, 403: throw GraderError.badKey
            default: throw GraderError.server(String(detail.prefix(240)))
            }
        }
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = json["candidates"] as? [[String: Any]],
              let content = candidates.first?["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]] else { throw GraderError.unreadable }
        let text = parts.filter { ($0["thought"] as? Bool) != true }.compactMap { $0["text"] as? String }.joined()
        guard let payload = text.data(using: .utf8),
              let result = try? JSONDecoder().decode(GradeResult.self, from: payload) else { throw GraderError.unreadable }
        return result
    }

    private static func instructions(chapter: Int, chat: Chat?) -> String {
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
        explanation in English of at most 20 words that names the rule in EC terms. EC case names: N, A, G, DL, I, V. \
        Example: "volim takes A: kava -> kavu". Give ec_chapter only if you know which EC chapter teaches the rule.
        5. corrected = the full corrected answer, changing as little as possible.
        6. The answer may have been dictated: ignore punctuation and capital letters.\(chat.map { "\n" + reply($0, chapter: chapter) } ?? "")

        Return only JSON that matches the response schema.
        """
    }

    /// Rule 7: the learner talks to Grandma, who has to stay within what they know.
    private static func reply(_ chat: Chat, chapter: Int) -> String {
        let ask = switch chat {
        case .question: "React to what they said, then ask one short question about it that they can answer at their level."
        case .lastWord: "React to what they said in one short, friendly sentence, and don't ask anything."
        }
        return """
        7. reply: you are also Baka Mara, a warm Croatian grandma chatting with the learner. \(ask) \
        hr = her words in Croatian, at most 12 of them, very common ones, \
        \(chapter < 24 ? "in the present tense only" : "in the present or past tense"); en = the English. \
        She says ti to the learner. Unless their answer shows it, avoid forms that depend on whether they are a man or a woman.
        """
    }

    private static func schema(_ chat: Chat?) -> [String: Any] {
        guard chat != nil, var properties = schema["properties"] as? [String: Any], let required = schema["required"] as? [String] else { return schema }
        properties["reply"] = ["type": "OBJECT", "properties": ["hr": ["type": "STRING"], "en": ["type": "STRING"]], "required": ["hr", "en"]]
        return ["type": "OBJECT", "properties": properties, "required": required + ["reply"]]
    }

    private static let schema: [String: Any] = [
        "type": "OBJECT",
        "properties": [
            "is_correct": ["type": "BOOLEAN"],
            "corrected": ["type": "STRING"],
            "errors": [
                "type": "ARRAY",
                "items": [
                    "type": "OBJECT",
                    "properties": [
                        "wrong": ["type": "STRING"],
                        "right": ["type": "STRING"],
                        "category": ["type": "STRING", "enum": ["case", "agreement", "verb_form", "aspect", "clitic_order",
                                                                 "preposition", "negation", "spelling", "word_choice", "other"]],
                        "explanation": ["type": "STRING"],
                        "ec_chapter": ["type": "INTEGER", "nullable": true],
                    ],
                    "required": ["wrong", "right", "category", "explanation"],
                ],
            ],
        ],
        "required": ["is_correct", "corrected", "errors"],
    ]
}
