import Foundation

/// Text normalisation for comparing learner answers with accepted answers.
public enum Normalizer {
    /// Lowercased, punctuation removed, whitespace collapsed. Diacritics are kept.
    public static func basic(_ text: String) -> String {
        var out = ""
        out.reserveCapacity(text.count)
        for scalar in text.lowercased().unicodeScalars {
            if CharacterSet.letters.contains(scalar) || CharacterSet.decimalDigits.contains(scalar) {
                out.unicodeScalars.append(scalar)
            } else {
                out.append(" ")
            }
        }
        return out.split(separator: " ").joined(separator: " ")
    }

    /// Like `basic`, with Croatian diacritics folded: č ć → c, š → s, ž → z, đ and "dj" → d.
    public static func folded(_ text: String) -> String {
        foldLetters(basic(text).replacingOccurrences(of: "dj", with: "đ"))
    }

    /// Words of `basic(text)`.
    public static func tokens(_ text: String) -> [String] {
        basic(text).split(separator: " ").map(String.init)
    }

    /// Words as typed (case kept, punctuation removed); same count and order as `tokens`.
    public static func displayTokens(_ text: String) -> [String] {
        var out = ""
        for scalar in text.unicodeScalars {
            if CharacterSet.letters.contains(scalar) || CharacterSet.decimalDigits.contains(scalar) {
                out.unicodeScalars.append(scalar)
            } else {
                out.append(" ")
            }
        }
        return out.split(separator: " ").map(String.init)
    }

    /// Words of `folded(text)`.
    public static func foldedTokens(_ text: String) -> [String] {
        folded(text).split(separator: " ").map(String.init)
    }

    static func foldLetters(_ text: String) -> String {
        String(text.map { foldMap[$0] ?? $0 })
    }

    static let foldMap: [Character: Character] = [
        "č": "c", "ć": "c", "š": "s", "ž": "z", "đ": "d",
    ]

    static let croatianDiacritics: Set<Character> = ["č", "ć", "š", "ž", "đ"]
}
