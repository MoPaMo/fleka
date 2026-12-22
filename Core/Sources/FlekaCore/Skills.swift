import Foundation

/// One thing that can go wrong in a sentence, finer than a chapter: "people and animals as objects".
/// Errors are filed under a skill when the forms involved show which rule was missed.
public struct Skill: Sendable, Equatable, Identifiable {
    public let id: String
    public let title: String
    /// The rule in one or two lines, with **bold** endings.
    public let rule: String
    /// Grammar points that teach it, the main one first.
    public let points: [String]
    /// The skill it is usually confused with, for contrast practice.
    public let contrast: String?
    /// Points after which it counts as taught, when no point teaches it directly.
    var unlockedBy: [String] = []

    public func isTaught(_ known: Set<String>) -> Bool {
        !known.isDisjoint(with: points.isEmpty ? unlockedBy : points)
    }

    public static func with(id: String) -> Skill? { byID[id] }
    private static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    public static let all: [Skill] = [
        Skill(id: "acc-fem", title: "Objects: -a becomes -u",
              rule: "A noun in -a changes to **-u** when it's the object: kava → kav**u**.",
              points: ["ec03.a-u", "ec03.names", "ec03.no-prep"], contrast: "nom"),
        Skill(id: "acc-live", title: "People and animals as objects",
              rule: "Masculine people and animals add **-a** when they're the object: brat → brat**a**.",
              points: ["ec05.add-a", "ec05.case-base"], contrast: "acc-same"),
        Skill(id: "acc-same", title: "Objects that don't change",
              rule: "Things ending in a consonant, and nouns in -o or -e, look the same as objects: Imam stol.",
              points: ["ec05.no-change", "ec14.same"], contrast: "acc-live"),
        Skill(id: "nom", title: "The subject keeps its form",
              rule: "Whoever does it keeps the dictionary form: **Ana** čita. So does the noun after biti: Ivan je **student**.",
              points: [], contrast: "acc-fem", unlockedBy: ["ec03.a-u"]),
        Skill(id: "verb-i", title: "I do it: -m",
              rule: "For I, add **-m** to the he/she form: čita → čita**m**.",
              points: ["ec02.pres1", "ec02.irregular"], contrast: "verb-he"),
        Skill(id: "verb-he", title: "He or she does it",
              rule: "For most verbs, drop -ti: čitati → čita. Some change more: piti → pije, pisati → piše.",
              points: ["ec02.pres3", "ec02.irregular"], contrast: "verb-i"),
        Skill(id: "verb-we", title: "We do it: -mo",
              rule: "For we, add **-o** to the I form: idem → idem**o**.",
              points: ["ec06.we"], contrast: "verb-i"),
        Skill(id: "verb-you", title: "You: -š or -te",
              rule: "To one friend, **-š**: čeka**š**. To several people, or politely, **-te**: čeka**te**.",
              points: ["ec12.ti-vi", "ec12.kako"], contrast: "verb-he"),
        Skill(id: "biti", title: "To be: sam, si, je",
              rule: "ja **sam**, ti **si**, on/ona **je**, mi **smo**, vi **ste**.",
              points: ["ec13.biti", "ec08.je", "ec12.kako"], contrast: "neg"),
        Skill(id: "agree-fem", title: "Feminine adjectives: -a",
              rule: "With a feminine noun, the adjective ends in **-a**: Riba je velik**a**.",
              points: ["ec10.fem", "ec10.i-nouns", "ec11.colors", "ec11.fleeting", "ec13.agree", "ec14.moj", "ec10.before", "ec12.greet"],
              contrast: "agree-masc"),
        Skill(id: "agree-neut", title: "Neuter adjectives: -o or -e",
              rule: "With a neuter noun, the adjective ends in **-o**, or **-e** after č, ć, š, ž, đ, j: Pivo je hladn**o**.",
              points: ["ec10.neut", "ec11.colors", "ec11.how", "ec14.moj", "ec14.same", "ec10.before", "ec12.greet", "ec10.very"],
              contrast: "agree-masc"),
        Skill(id: "agree-masc", title: "Masculine adjectives: no ending",
              rule: "After je, the adjective of a masculine noun has no ending: Stol je **velik**.",
              points: ["ec10.masc", "ec11.fleeting", "ec11.colors", "ec13.agree", "ec14.moj", "ec10.before", "ec12.greet"],
              contrast: "agree-i"),
        Skill(id: "agree-i", title: "Adjectives in -i",
              rule: "Before a masculine noun, add **-i**: velik**i** stol. A group of men, or a mixed one, takes -i too: Umorn**i** smo.",
              points: ["ec10.before", "ec14.same", "ec13.agree"], contrast: "agree-masc"),
        Skill(id: "agree-women", title: "Only women: -e",
              rule: "When a group is only women, the adjective ends in **-e**: Umorn**e** smo.",
              points: ["ec13.agree"], contrast: "agree-i"),
        Skill(id: "adj-u", title: "Feminine objects: -u on the adjective",
              rule: "Before a feminine object, the adjective ends in **-u** too: Jedem crven**u** jabuku.",
              points: ["ec14.fem-u", "ec14.moj", "ec12.please"], contrast: "agree-fem"),
        Skill(id: "adj-og", title: "Male people and animals: -og",
              rule: "Before a masculine person or animal as the object, the adjective ends in **-og**, or **-eg** after č, ć, š, ž, đ, j.",
              points: ["ec14.alive", "ec14.moj"], contrast: "agree-i"),
        Skill(id: "pron", title: "Me, you, him, her as objects",
              rule: "**me, te, ga, ju, nas, vas** are the object forms of ja, ti, on, ona, mi, vi.",
              points: ["ec13.me-te", "ec13.ga-ju"], contrast: nil),
        Skill(id: "se", title: "When to use se",
              rule: "Doing it to yourself, or happening by itself, needs **se**: Brijem **se**. Juha **se** kuha.",
              points: ["ec07.se-self", "ec07.second", "ec07.shift", "ec07.itself", "ec07.igrati"], contrast: nil),
        Skill(id: "order", title: "Little words go second",
              rule: "se, je, me, ga and other little words take the second place: Ana **se** pere. Danas **se** brijem.",
              points: ["ec07.second", "ec13.me-te", "ec13.ga-ju"], contrast: nil),
        Skill(id: "neg", title: "Not: ne, nije, nemam",
              rule: "**ne** goes right before the verb. Two verbs fuse: ne + imam = **nemam**, ne + je = **nije**.",
              points: ["ec04.ne", "ec04.nemam", "ec04.nikad", "ec08.nije"], contrast: nil),
        Skill(id: "prep", title: "Small words: u, na, za",
              rule: "Going into a place or town is **u**. Islands, beaches, squares and events take **na**. A train to a town is **za**.",
              points: ["ec06.u-dest", "ec06.na-place", "ec06.na-event", "ec09.at", "ec09.days", "ec09.za"], contrast: nil),
    ]

    /// The skill behind an inflected form's tags; nil for forms the course hasn't taught yet.
    static func id(tags: String, lemma: String) -> String? {
        if lemma == "biti" { return tags == "inf" ? nil : "biti" }
        switch tags {
        case "A sg": return "acc-fem"
        case "A/G sg": return "acc-live"
        case "N/A sg": return "acc-same"
        case "N sg": return "nom"
        case "pres-1": return "verb-i"
        case "pres-3": return "verb-he"
        case "pres-1pl": return "verb-we"
        case "pres-2", "pres-2pl": return "verb-you"
        case "fem": return "agree-fem"
        case "neut", "neut, or plural (only women)": return "agree-neut"
        case "masc": return "agree-masc"
        case "masc before a noun, or plural (men or mixed)": return "agree-i"
        case "plural (only women)": return "agree-women"
        case "fem A": return "adj-u"
        case "A, male person or animal": return "adj-og"
        case "A": return "pron"
        default: return nil
        }
    }

    /// Tags no skill covers: cases that later chapters teach, dictionary forms and subject pronouns.
    static let uncoveredTags: Set<String> = ["G sg", "DL sg", "inf", "N"]

    /// The skill of a little word, by its folded spelling.
    static func id(littleWord folded: String) -> String? {
        switch folded {
        case "se": return "se"
        case "ne", "nije", "nisam", "nisi", "nismo", "niste", "nisu", "nema", "nemam", "nemas", "nemamo", "nemate": return "neg"
        case "sam", "si", "je", "smo", "ste", "su": return "biti"
        case "me", "te", "ga", "ju", "nas", "vas", "ih": return "pron"
        case "u", "na", "za": return "prep"
        default: return nil
        }
    }
}

/// What a weak spot is about: a skill, or, when no form shows the cause, a grammar point or a word.
public enum SpotKey: Sendable, Equatable, Hashable {
    case skill(String), point(String), word(String)

    public init(_ raw: String) {
        if raw.hasPrefix("point:") {
            self = .point(String(raw.dropFirst(6)))
        } else if raw.hasPrefix("word:") {
            self = .word(String(raw.dropFirst(5)))
        } else {
            self = .skill(raw)
        }
    }

    public var raw: String {
        switch self {
        case let .skill(id): return id
        case let .point(id): return "point:" + id
        case let .word(lemma): return "word:" + lemma
        }
    }
}
