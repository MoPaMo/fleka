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

    /// The recognizer may write numbers as digits: "u 5" for "u pet". Turns them into the words the answer has.
    public static func spelled(_ transcript: String, like answers: [String]) -> String {
        let expected = Set(answers.flatMap(Normalizer.tokens))
        // 5 is pet, or 5. in petog svibnja.
        func word(_ number: Int) -> String? {
            numbers[number]?.first(where: expected.contains)
                ?? ordinals[number].flatMap { stem in endings.map { stem + $0 }.first(where: expected.contains) }
        }
        return transcript.split(separator: " ").map { part in
            guard let number = Int(part.trimmingCharacters(in: .punctuationCharacters)) else { return String(part) }
            if let match = word(number) { return match }
            if (21...99).contains(number), let tens = word(number - number % 10), let ones = word(number % 10) {
                return expected.contains("i") ? "\(tens) i \(ones)" : "\(tens) \(ones)"
            }
            return String(part)
        }.joined(separator: " ")
    }

    private static let numbers: [Int: [String]] = [
        1: ["jedan", "jedna", "jedno", "jednu", "jednog", "jednom"], 2: ["dva", "dvije"], 3: ["tri"], 4: ["četiri"], 5: ["pet"],
        6: ["šest"], 7: ["sedam"], 8: ["osam"], 9: ["devet"], 10: ["deset"], 11: ["jedanaest"], 12: ["dvanaest"], 13: ["trinaest"],
        14: ["četrnaest"], 15: ["petnaest"], 16: ["šesnaest"], 17: ["sedamnaest"], 18: ["osamnaest"], 19: ["devetnaest"],
        20: ["dvadeset"], 30: ["trideset"], 40: ["četrdeset"], 50: ["pedeset"], 60: ["šezdeset"], 70: ["sedamdeset"],
        80: ["osamdeset"], 90: ["devedeset"], 100: ["sto"],
    ]

    private static let ordinals = [1: "prv", 2: "drug", 3: "treć", 4: "četvrt", 5: "pet", 6: "šest", 7: "sedm", 8: "osm", 9: "devet", 10: "deset"]
    private static let endings = ["i", "a", "o", "e", "u", "og", "eg", "om", "em", "oj"]

    public static func best(transcript: String, answers: [String]) -> Score {
        let heard = Normalizer.foldedTokens(spelled(transcript, like: answers))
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
