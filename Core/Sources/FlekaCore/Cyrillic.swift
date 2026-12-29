import Foundation

/// Serbian Cyrillic, for reading practice: thirty letters, one for each letter of Croatian's Latin alphabet.
/// Words keep their Croatian spelling, so they can be written from the course's words.
public enum Cyrillic {
    public struct Letter: Sendable, Equatable, Identifiable {
        public let cyr: String
        public let latin: String
        public let note: String
        public var id: String { cyr }
        public var capital: String { cyr.uppercased() }
    }

    public struct Group: Sendable, Identifiable {
        public let id: Int
        public let title: String
        public let letters: [Letter]
    }

    private static func group(_ id: Int, _ title: String, _ letters: [(String, String, String)]) -> Group {
        Group(id: id, title: title, letters: letters.map { Letter(cyr: $0.0, latin: $0.1, note: $0.2) })
    }

    public static let groups: [Group] = [
        group(1, "Old friends", [("а", "a", "as you know it"), ("е", "e", "as you know it"), ("о", "o", "as you know it"),
                                 ("к", "k", "as you know it"), ("м", "m", "as you know it"), ("т", "t", "as you know it"),
                                 ("ј", "j", "as in ja")]),
        group(2, "False friends", [("в", "v", "looks like B"), ("н", "n", "looks like H"), ("р", "r", "looks like P"),
                                   ("с", "s", "looks like C"), ("у", "u", "looks like y"), ("х", "h", "looks like X")]),
        group(3, "New shapes", [("б", "b", "like a 6; в is v"), ("г", "g", "Greek gamma"), ("д", "d", "a house on two feet"),
                                ("з", "z", "like a 3"), ("и", "i", "a backwards N"), ("л", "l", "Greek lambda"),
                                ("п", "p", "Greek pi"), ("ф", "f", "Greek phi")]),
        group(4, "Hush and hiss", [("ж", "ž", "a beetle"), ("ц", "c", "ts, as in otac"), ("ч", "č", "hard ch"),
                                   ("ш", "š", "three prongs")]),
        group(5, "Serbia's own", [("ђ", "đ", "soft j"), ("ћ", "ć", "soft ch"), ("љ", "lj", "л and a soft sign in one"),
                                  ("њ", "nj", "н and a soft sign in one"), ("џ", "dž", "hard j")]),
    ]

    public static let letters: [Letter] = groups.flatMap(\.letters)

    private static let table = Dictionary(uniqueKeysWithValues: letters.map { ($0.latin, $0.cyr) })

    /// Words in which n and j, or d and ž, are two letters.
    private static let split = ["injek", "konjug", "konjunk", "nadživ", "nadžet", "tanjug", "vanjezič"]

    /// A Croatian text in Cyrillic; nil if it has a letter Croatian doesn't use, as in Mary.
    public static func write(_ latin: String) -> String? {
        let text = latin.precomposedStringWithCanonicalMapping
        let low = text.lowercased()
        let pairs = !split.contains { low.contains($0) }
        let characters = Array(text)
        var out = ""
        var index = 0
        while index < characters.count {
            let first = characters[index]
            var found: String?
            var step = 1
            if pairs, index + 1 < characters.count {
                let two = (String(first) + String(characters[index + 1])).lowercased()
                if two.count == 2, let cyr = table[two] { (found, step) = (cyr, 2) }
            }
            if found == nil { found = table[String(first).lowercased()] }
            if let found {
                out += first.isUppercase ? found.uppercased() : found
            } else if first.isLetter {
                return nil
            } else {
                out.append(first)
            }
            index += step
        }
        return out
    }

    /// A course word, to read or to write.
    public struct Item: Sendable, Equatable {
        public let latin: String
        public let cyr: String
        public let en: String
        public let lemma: String

        /// Whether `typed` is the word in Latin letters. Every hook counts: č is not c.
        public func isRead(as typed: String) -> Bool {
            func plain(_ text: String) -> String {
                text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().precomposedStringWithCanonicalMapping
            }
            return plain(typed) == plain(latin)
        }
    }

    /// Every single word of the course that Cyrillic can write, each once. Names get their capital back.
    public static func items(_ words: [Word]) -> [Item] {
        var seen: Set<String> = []
        return words.compactMap { word in
            var latin = word.form.lowercased()
            guard latin.count > 1, !latin.contains(" "), seen.insert(latin).inserted else { return nil }
            if word.isName { latin = latin.prefix(1).uppercased() + latin.dropFirst() }
            guard let cyr = write(latin) else { return nil }
            return Item(latin: latin, cyr: cyr, en: word.en, lemma: word.lemma)
        }
    }

    public enum Step: Equatable, Sendable {
        /// Which Latin letter is this?
        case letter(Letter, options: [String])
        /// Type the word in Latin letters.
        case read(Item)
        /// Build the word from Cyrillic tiles.
        case write(Item, tiles: [String])
    }

    /// Letters that are easy to take for one another, by look or by sound.
    private static let confusable: [String: [String]] = [
        "в": ["б"], "б": ["в"], "н": ["и", "п"], "и": ["н"], "п": ["л", "н"], "л": ["п", "љ"], "р": ["п"], "с": ["з"], "з": ["с"],
        "ж": ["ш", "з"], "ш": ["ж", "ч"], "ч": ["ћ", "ц"], "ћ": ["ч", "ђ"], "ђ": ["џ", "ћ"], "џ": ["ђ", "ч"], "ц": ["ч"],
        "љ": ["л", "њ"], "њ": ["н", "љ"], "у": ["ч"],
    ]

    /// What a false friend looks like, offered as a wrong answer.
    private static let looks = ["в": "b", "н": "h", "р": "p", "с": "c", "у": "y", "х": "x"]

    /// One round. With a group: its letters one by one, then words to read and write that use only the letters so far.
    /// Without one: words from the whole alphabet. Words with a lemma in `seen` come first.
    public static func round(group: Int?, words: [Word], seen: Set<String>,
                             using random: inout some RandomNumberGenerator) -> [Step] {
        let last = group ?? groups.count
        let learned = groups.filter { $0.id <= last }.flatMap(\.letters)
        let allowed = Set(learned.flatMap { Array($0.cyr) })
        let fresh = groups.first { $0.id == group }?.letters ?? []

        var steps: [Step] = []
        for letter in fresh.shuffled(using: &random) {
            var wrong: [String] = []
            if let look = looks[letter.cyr] { wrong.append(look) }
            let others = learned.filter { $0 != letter }.map(\.latin).shuffled(using: &random)
            for other in others where wrong.count < 3 && !wrong.contains(other) { wrong.append(other) }
            steps.append(.letter(letter, options: (wrong + [letter.latin]).shuffled(using: &random)))
        }

        let usable = items(words).filter { $0.cyr.lowercased().allSatisfy(allowed.contains) }.shuffled(using: &random)
        let ordered = usable.filter { seen.contains($0.lemma) } + usable.filter { !seen.contains($0.lemma) }
        let reading = group == nil ? 10 : 8, writing = group == nil ? 5 : 4

        // First a word for each new letter, as far as the course has one, then whatever has any of them.
        var picked: [Item] = []
        var missing = Set(fresh.flatMap { Array($0.cyr) })
        for item in ordered where picked.count < reading + writing && !missing.isDisjoint(with: item.cyr.lowercased()) {
            picked.append(item)
            missing.subtract(item.cyr.lowercased())
        }
        let new = Set(fresh.flatMap { Array($0.cyr) })
        let withNew = ordered.filter { !new.isDisjoint(with: $0.cyr.lowercased()) }
        for item in withNew + ordered where picked.count < reading + writing && !picked.contains(item) { picked.append(item) }
        picked.shuffle(using: &random)

        steps += picked.prefix(reading).map { .read($0) }
        for item in picked.dropFirst(reading) {
            let tiles = item.cyr.lowercased().map(String.init)
            var extra: [String] = []
            let near = tiles.flatMap { confusable[$0] ?? [] }.shuffled(using: &random)
            let any = learned.map(\.cyr).shuffled(using: &random)
            for letter in near + any
            where extra.count < 3 && !tiles.contains(letter) && !extra.contains(letter) && letter.allSatisfy(allowed.contains) {
                extra.append(letter)
            }
            steps.append(.write(item, tiles: (tiles + extra).shuffled(using: &random)))
        }
        return steps
    }
}
