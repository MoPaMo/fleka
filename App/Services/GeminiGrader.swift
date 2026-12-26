import Foundation
import FlekaCore

enum GraderError: LocalizedError, Equatable {
    case noKey, offline, quota, badKey, gone, server(String), unreadable

    var errorDescription: String? {
        switch self {
        case .noKey: return "Add your Gemini API key in Settings first."
        case .offline: return "Couldn't reach Gemini. Check your connection and try again."
        case .quota: return "Gemini's free daily limit is used up. Try again tomorrow."
        case .badKey: return "Gemini didn't accept the API key. Check it in Settings."
        case .gone: return "Google has switched off the Gemini model Fleka uses. Fleka needs an update."
        case let .server(detail): return "Gemini had a problem: \(detail)"
        case .unreadable: return "Gemini's answer couldn't be read. Try again."
        }
    }
}

/// Asks Gemini to check what you write, to speak for Grandma, and to explain your mistakes. The key stays in the Keychain on
/// this phone; your answers are sent to Google. What is asked and how the answers are read: `Grading` and `Explaining` in FlekaCore.
enum GeminiGrader {
    /// The first one won the grading bake-off (30 of 30 exact fixes, no false alarms). Google retires models after a year or so;
    /// then the next one takes over.
    static let models = ["gemini-3.1-flash-lite", "gemini-3.5-flash-lite"]
    static let keyAccount = "gemini-api-key"

    static var hasKey: Bool { !(Keychain.read(account: keyAccount) ?? "").isEmpty }

    static func grade(_ text: String, task: String, chapter: Int, chat: Chat? = nil, earlier: [Chat.Exchange] = [],
                      words: [String] = []) async throws -> GradeResult {
        let data = try await ask { thinking in
            Grading.body(answer: text, task: task, chapter: chapter, chat: chat, earlier: earlier, words: words, thinking: thinking)
        }
        guard let result = Grading.result(from: data, answer: text) else { throw GraderError.unreadable }
        return result
    }

    static func explain(_ mistake: Mistake) async throws -> Explanation {
        async let isRight = isRight(mistake)
        async let explained = ask { Explaining.body(mistake, thinking: $0) }
        if await isRight { return Explanation(alsoRight: true, why: "") }
        guard let why = Explaining.why(from: try await explained, for: mistake) else { throw GraderError.unreadable }
        return Explanation(why: why)
    }

    /// Whether your answer would have been right too. No answer from Gemini is no.
    private static func isRight(_ mistake: Mistake) async -> Bool {
        guard mistake.couldBeRight, let data = try? await ask({ Explaining.judgeBody(mistake, thinking: $0) }) else { return false }
        return Explaining.isRight(mistake, from: data)
    }

    /// The answer of the first model there is. `body` makes the request, with or without thinking.
    private static func ask(_ body: (_ thinking: Bool) -> [String: Any]) async throws -> Data {
        guard let key = Keychain.read(account: keyAccount), !key.isEmpty else { throw GraderError.noKey }
        for model in models {
            do {
                do {
                    return try await send(body(true), to: model, key: key)
                } catch GraderError.server(let detail) where detail.lowercased().contains("thinking") {
                    return try await send(body(false), to: model, key: key)
                }
            } catch GraderError.gone {
                continue
            }
        }
        throw GraderError.gone
    }

    private static func send(_ body: [String: Any], to model: String, key: String) async throws -> Data {
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent") else {
            throw GraderError.unreadable
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 30
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(key, forHTTPHeaderField: "x-goog-api-key")
        // Sorted, so the same question always looks the same: first the correction, last Grandma's reply.
        request.httpBody = try JSONSerialization.data(withJSONObject: body, options: .sortedKeys)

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
            case 404: throw GraderError.gone
            case 429: throw GraderError.quota
            case 400 where detail.contains("API_KEY_INVALID"), 401, 403: throw GraderError.badKey
            default: throw GraderError.server(String(detail.prefix(240)))
            }
        }
        return data
    }
}
