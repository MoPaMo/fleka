import Foundation
import FlekaCore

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
/// What is asked and how the answer is read: `Grading` in FlekaCore.
enum GeminiGrader {
    static let model = "gemini-3.1-flash-lite"
    static let keyAccount = "gemini-api-key"

    static var hasKey: Bool { !(Keychain.read(account: keyAccount) ?? "").isEmpty }

    static func grade(_ text: String, task: String, chapter: Int, chat: Chat? = nil, earlier: [Chat.Exchange] = [],
                      words: [String] = []) async throws -> GradeResult {
        guard let key = Keychain.read(account: keyAccount), !key.isEmpty else { throw GraderError.noKey }
        func body(thinking: Bool) -> [String: Any] {
            Grading.body(answer: text, task: task, chapter: chapter, chat: chat, earlier: earlier, words: words, thinking: thinking)
        }
        do {
            return try await send(body(thinking: true), answer: text, key: key)
        } catch GraderError.server(let detail) where detail.lowercased().contains("thinking") {
            return try await send(body(thinking: false), answer: text, key: key)
        }
    }

    private static func send(_ body: [String: Any], answer: String, key: String) async throws -> GradeResult {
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
            case 429: throw GraderError.quota
            case 400 where detail.contains("API_KEY_INVALID"), 401, 403: throw GraderError.badKey
            default: throw GraderError.server(String(detail.prefix(240)))
            }
        }
        guard let result = Grading.result(from: data, answer: answer) else { throw GraderError.unreadable }
        return result
    }
}
