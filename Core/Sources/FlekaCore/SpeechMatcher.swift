import Foundation

/// Scores a speech-recognition transcript against the sentence the learner was asked to say.
public enum SpeechMatcher {
    public struct Score: Sendable, Equatable {
        public let answer: String
        /// Share of the answer's words heard, in order (0...1).
        public let value: Double
        /// Answer words that were not heard.
        public let missing: [String]

        public var verdict: Verdict {
            if value >= 0.9 { return .pass }
            if value >= 0.7 { return .almost }
            return .retry
        }
    }

    public enum Verdict: Sendable, Equatable { case pass, almost, retry }

    public static func best(transcript: String, answers: [String]) -> Score {
        let heard = Normalizer.foldedTokens(transcript)
        var best = Score(answer: answers.first ?? "", value: 0, missing: Normalizer.displayTokens(answers.first ?? ""))
        for answer in answers {
            let target = Normalizer.foldedTokens(answer)
            guard !target.isEmpty else { continue }
            let common = lcsIndices(target, heard)
            let shown = Normalizer.displayTokens(answer)
            let missing = target.indices.filter { !common.contains($0) }.map { shown[$0] }
            let score = Score(answer: answer, value: Double(common.count) / Double(target.count), missing: missing)
            if score.value > best.value { best = score }
        }
        return best
    }

    /// Indices in `a` of a longest common subsequence with `b`.
    static func lcsIndices(_ a: [String], _ b: [String]) -> Set<Int> {
        let n = a.count, m = b.count
        guard n > 0, m > 0 else { return [] }
        var d = Array(repeating: Array(repeating: 0, count: m + 1), count: n + 1)
        for i in 1...n {
            for j in 1...m {
                if a[i - 1] == b[j - 1] {
                    d[i][j] = d[i - 1][j - 1] + 1
                } else {
                    d[i][j] = max(d[i - 1][j], d[i][j - 1])
                }
            }
        }
        var result = Set<Int>()
        var i = n, j = m
        while i > 0, j > 0 {
            if a[i - 1] == b[j - 1] {
                result.insert(i - 1)
                i -= 1; j -= 1
            } else if d[i - 1][j] >= d[i][j - 1] {
                i -= 1
            } else {
                j -= 1
            }
        }
        return result
    }
}
