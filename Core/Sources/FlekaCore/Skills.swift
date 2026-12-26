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
    /// Other points after which it already counts as taught.
    var unlockedBy: [String] = []

    public func isTaught(_ known: Set<String>) -> Bool {
        !known.isDisjoint(with: points + unlockedBy)
    }

    public static func with(id: String) -> Skill? { byID[id] }
    private static let byID = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    public static let all: [Skill] = [
        Skill(id: "acc-fem", title: "Objects: -a becomes -u",
              rule: "A noun in -a changes to **-u** when it's the object: kava → kav**u**.",
              points: ["ec03.a-u", "ec03.have-need", "ec03.names", "ec03.no-prep"], contrast: "nom"),
        Skill(id: "acc-live", title: "People and animals as objects",
              rule: "Masculine people and animals add **-a** when they're the object: brat → brat**a**.",
              points: ["ec05.add-a", "ec05.case-base"], contrast: "acc-same"),
        Skill(id: "acc-same", title: "Objects that don't change",
              rule: "Things ending in a consonant, and nouns in -o or -e, look the same as objects: Imam stol.",
              points: ["ec05.no-change", "ec14.same"], contrast: "acc-live"),
        Skill(id: "nom", title: "The subject keeps its form",
              rule: "Whoever does it keeps the dictionary form: **Ana** čita. So does the noun after biti: Ivan je **student**.",
              points: ["ec13.biti"], contrast: "acc-fem", unlockedBy: ["ec03.a-u"]),
        Skill(id: "verb-i", title: "I do it: -m",
              rule: "For I, add **-m** to the he/she form: čita → čita**m**.",
              points: ["ec02.pres1", "ec02.irregular"], contrast: "verb-he"),
        Skill(id: "verb-he", title: "He or she does it",
              rule: "For most verbs, drop -ti: čitati → čita. Some change more: piti → pije, pisati → piše.",
              points: ["ec02.pres3", "ec02.irregular"], contrast: "verb-i"),
        Skill(id: "verb-we", title: "We do it: -mo",
              rule: "For we, add **-mo** to the he/she form: ide → ide**mo**.",
              points: ["ec06.we"], contrast: "verb-i"),
        Skill(id: "verb-you", title: "You: -š or -te",
              rule: "To one friend, **-š**: čeka**š**. To several people, or politely, **-te**: čeka**te**.",
              points: ["ec12.ti-vi", "ec12.name", "ec12.kako"], contrast: "verb-he", unlockedBy: ["ec03.sto"]),
        Skill(id: "biti", title: "To be: sam, si, je",
              rule: "ja **sam**, ti **si**, on/ona **je**, mi **smo**, vi **ste**.",
              points: ["ec13.biti", "ec08.je", "ec08.weather", "ec12.kako"], contrast: "neg"),
        Skill(id: "agree-fem", title: "Feminine adjectives: -a",
              rule: "With a feminine noun, the adjective ends in **-a**: Riba je velik**a**.",
              points: ["ec10.fem", "ec10.i-nouns", "ec11.colors", "ec11.fleeting", "ec13.agree", "ec14.moj", "ec10.before", "ec12.greet",
                       "ec18.ovaj", "ec19.your-our", "ec19.his-her", "ec19.anin", "ec31.ordinals", "ec31.last", "ec33.ski", "ec33.ni", "ec33.ji"],
              contrast: "agree-masc"),
        Skill(id: "agree-neut", title: "Neuter adjectives: -o or -e",
              rule: "With a neuter noun, the adjective ends in **-o**, or **-e** after č, ć, š, ž, đ, j: Pivo je hladn**o**.",
              points: ["ec10.neut", "ec11.colors", "ec11.how", "ec14.moj", "ec14.same", "ec10.before", "ec12.greet", "ec10.very",
                       "ec18.ovaj", "ec18.to-je", "ec19.your-our", "ec31.ordinals", "ec31.last", "ec33.ski", "ec33.ni", "ec33.ji"],
              contrast: "agree-masc"),
        Skill(id: "agree-masc", title: "Masculine adjectives: no ending",
              rule: "After je, the adjective of a masculine noun has no ending: Stol je **velik**.",
              points: ["ec10.masc", "ec11.fleeting", "ec11.colors", "ec13.agree", "ec14.moj", "ec10.before", "ec12.greet",
                       "ec18.ovaj", "ec19.your-our", "ec19.his-her", "ec19.anin"],
              contrast: "agree-i"),
        Skill(id: "agree-i", title: "Adjectives in -i",
              rule: "Before a masculine noun, add **-i**: velik**i** stol. A group of men, or a mixed one, takes -i too: Umorn**i** smo.",
              points: ["ec10.before", "ec14.same", "ec13.agree", "ec31.ordinals", "ec31.last", "ec33.ski", "ec33.ni", "ec33.ji"], contrast: "agree-masc"),
        Skill(id: "adj-u", title: "Feminine objects: -u on the adjective",
              rule: "Before a feminine object, the adjective ends in **-u** too: Jedem crven**u** jabuku.",
              points: ["ec14.fem-u", "ec14.moj", "ec12.please", "ec18.ovu", "ec18.another", "ec19.svoj", "ec19.change",
                       "ec33.ski", "ec33.ni", "ec33.ji"], contrast: "agree-fem"),
        Skill(id: "adj-og", title: "Male people and animals: -og",
              rule: "Before a masculine person or animal as the object, the adjective ends in **-og**, or **-eg** after č, ć, š, ž, đ, j.",
              points: ["ec14.alive", "ec14.moj", "ec18.ovu", "ec19.svoj", "ec19.change"], contrast: "agree-i"),
        Skill(id: "dl", title: "Where and to whom: -u or -i",
              rule: "The dative/locative (DL) is for where something is, after u and na, and for who gets something. Nouns in -a take **-i**: u škol**i**, mam**i**. Most others take **-u**: u Zagreb**u**, ps**u**.",
              points: ["ec15.where-u", "ec15.where-i", "ec15.na-where", "ec15.gdje", "ec15.go-or-be", "ec16.whom", "ec16.verbs-to",
                       "ec16.thanks", "ec16.to-people", "ec16.body", "ec17.countries", "ec17.languages", "ec23.cold", "ec23.bored",
                       "ec23.need", "ec23.miss", "ec31.floor", "ec31.month", "ec32.like-it", "ec32.like-love"], contrast: "acc-fem"),
        Skill(id: "adj-dl", title: "In a big house: -oj and -om",
              rule: "In the dative/locative (DL), the adjective ends in **-oj** with feminine nouns, and in **-om** (or **-em**) with the others: u velik**oj** kući, u star**om** hotelu.",
              points: ["ec17.oj", "ec17.om", "ec17.mom", "ec18.ovu", "ec19.change", "ec19.svoj", "ec31.floor", "ec31.month", "ec31.last",
                       "ec33.ski", "ec33.ni", "ec33.ji"], contrast: "adj-u"),
        Skill(id: "gen", title: "Of, at, because of: -e or -a",
              rule: "The genitive is for *of*, and for what follows kod, zbog and bojati se. Nouns in -a take **-e**: šalica kav**e**, kod bak**e**. Most others take **-a**: čaša vin**a**, kod brat**a**.",
              points: ["ec20.of", "ec20.kod", "ec20.because", "ec20.whose", "ec20.adj-g", "ec21.iz", "ec21.s", "ec21.od", "ec21.od-do",
                       "ec21.before-after", "ec22.evo", "ec22.nema", "ec23.enough", "ec31.date", "ec35.without"], contrast: "dl"),
        Skill(id: "from", title: "From: iz, s, od",
              rule: "u – **iz**, na – **s**, kod – **od**: iz škole, s posla, od bake. **do** is until, or as far as. All take the genitive.",
              points: ["ec21.iz", "ec21.s", "ec21.od", "ec21.od-do", "ec21.before-after"], contrast: "prep"),
        Skill(id: "pron", title: "Me, you, him, her as objects",
              rule: "**me, te, ga, ju, nas, vas** are the accusative of ja, ti, on, ona, mi, vi.",
              points: ["ec13.me-te", "ec13.ga-ju", "ec22.to-him", "ec22.evo", "ec22.nema", "ec22.understand", "ec32.interest"], contrast: "pron-dl"),
        Skill(id: "pron-dl", title: "To me, to you, to him",
              rule: "Giving, writing and helping go *to* someone, so they take the dative/locative (DL): **mi, ti, mu, joj, nam, vam, im**. So do feelings: Hladno **mi** je.",
              points: ["ec22.to-me", "ec22.to-him", "ec22.two", "ec23.cold", "ec23.bored", "ec23.need", "ec23.miss",
                       "ec32.like-it", "ec32.like-many", "ec32.like-love"], contrast: "pron"),
        Skill(id: "pron-long", title: "The long forms: mene, tebi",
              rule: "After **za**, **kod**, **i** and **samo**, and to point at someone, the little words grow: za **mene**, kod **nje**, i **tebi**.",
              points: ["ec34.mene", "ec34.za-mene", "ec34.meni", "ec34.i-meni", "ec34.sebe"], contrast: "pron"),
        Skill(id: "with", title: "With and by: -om or -em",
              rule: "The instrumental is for tools, transport and company: olovk**om**, vlak**om**, nož**em**. Company takes **s** too: s An**om**, s moj**im** brat**om**, **sa mnom**.",
              points: ["ec35.tools", "ec35.by", "ec35.with", "ec35.with-me", "ec35.adj-i"], contrast: "gen"),
        Skill(id: "past", title: "The past: -o, -la, -li",
              rule: "The verb copies whoever did it: Ivan je spava**o**, Ana je spava**la**, Plesa**li** smo. Without anyone, it's **-lo**: Bi**lo** je hladno.",
              points: ["ec24.she-he", "ec24.i-did", "ec24.irregular", "ec24.not", "ec24.order", "ec24.it-was", "ec25.past-pl", "ec32.like-many"], contrast: nil),
        Skill(id: "verb-they", title: "They do it: -aju, -e, -u",
              rule: "For they, -a becomes **-aju**, -i becomes **-e**, and -e becomes **-u**: pjeva**ju**, rad**e**, pij**u**.",
              points: ["ec25.they", "ec25.past-pl", "ec32.like-many", "ec32.interest"], contrast: "verb-he"),
        Skill(id: "plural", title: "Several things: -e or -a",
              rule: "Several feminine things and their adjectives take **-e**, neuter ones **-a**: crven**e** jabuk**e**, dubok**a** jezer**a**.",
              points: ["ec25.pl", "ec25.adj-pl", "ec25.only-pl", "ec25.past-pl"], contrast: "agree-fem"),
        Skill(id: "li", title: "Yes or no: li",
              rule: "The verb goes first, **li** second: Voliš **li** kavu? The short forms grow in front: **jesi li, jeste li, jesu li**.",
              points: ["ec26.li", "ec26.jesi-li", "ec26.past-li"], contrast: nil),
        Skill(id: "ask", title: "Who, whom, to whom",
              rule: "The question has the form of the answer: **Koga** čekaš? Anu. **Kome** pišeš? Ani. **Čega** se bojiš? Psa.",
              points: ["ec28.whom", "ec28.of-what", "ec28.should", "ec05.koga-sto"], contrast: nil),
        Skill(id: "plural-m", title: "Several masculine things: -i and -e",
              rule: "They do it: **-i**, prijatelj**i** čekaju. As the object: **-e**, čekam prijatelj**e**. Short words add -ov-: grad**ovi**.",
              points: ["ec29.i-e", "ec29.ovi", "ec29.change", "ec29.adj-m", "ec29.people", "ec33.za-use"], contrast: "plural"),
        Skill(id: "count", title: "Two: dva or dvije",
              rule: "**dvije** goes with feminine nouns, **dva** with the others: dvije kav**e**, dva piv**a**.",
              points: ["ec30.two-f", "ec30.two-m", "ec30.adj-num", "ec30.they-num", "ec30.more"], contrast: nil),
        Skill(id: "se", title: "When to use se",
              rule: "Doing it to yourself, or happening by itself, needs **se**: Brijem **se**. Juha **se** kuha.",
              points: ["ec07.se-self", "ec07.second", "ec07.shift", "ec07.itself", "ec07.igrati", "ec23.feel"], contrast: nil),
        Skill(id: "order", title: "Little words go second",
              rule: "se, je, me, ga and other little words take the second place: Ana **se** pere. Danas **se** brijem.",
              points: ["ec07.second", "ec13.me-te", "ec13.ga-ju", "ec22.two", "ec24.order"], contrast: nil),
        Skill(id: "neg", title: "Not: ne, nije, nemam",
              rule: "**ne** goes right before the verb. Two verbs fuse: ne + imam = **nemam**, ne + je = **nije**.",
              points: ["ec04.ne", "ec04.nemam", "ec04.nikad", "ec04.jos-vise", "ec08.nije", "ec13.nisam", "ec22.nema", "ec24.not"], contrast: nil),
        Skill(id: "prep", title: "Small words: u, na, za",
              rule: "Going into a place or town is **u**. Islands, beaches, squares and events take **na**. A train to a town is **za**.",
              points: ["ec06.u-dest", "ec06.go-verbs", "ec06.na-place", "ec06.na-event", "ec09.at", "ec09.about", "ec09.days", "ec09.za"],
              contrast: nil),
    ]

    /// The skill behind an inflected form's tags. Some endings do two jobs (psa is the object, and *of the dog*):
    /// then the exercise's own points decide.
    static func id(tags: String, lemma: String, points: Set<String> = []) -> String? {
        let candidates = ids(tags: tags, lemma: lemma)
        return candidates.first { !points.isDisjoint(with: Skill.with(id: $0)?.points ?? []) } ?? candidates.first
    }

    private static func ids(tags: String, lemma: String) -> [String] {
        if tags.hasPrefix("past") { return ["past"] }
        if lemma == "biti" { return tags == "inf" ? [] : ["biti"] }
        switch tags {
        case "A sg": return ["acc-fem"]
        case "A/G sg": return ["acc-live", "gen"]
        case "N/A sg": return ["acc-same"]
        case "N sg": return ["nom"]
        case "DL sg": return ["dl"]
        case "G sg": return ["gen"]
        case "pres-1": return ["verb-i"]
        case "pres-3": return ["verb-he"]
        case "pres-1pl": return ["verb-we"]
        case "pres-3pl": return ["verb-they"]
        case "N/A pl": return ["plural"]
        case "the form for several", "the form for several, as the object": return ["plural-m"]
        case "the form for feminine nouns": return ["count"]
        case "DL": return ["pron-dl"]
        case "pres-2", "pres-2pl": return ["verb-you"]
        case "fem": return ["agree-fem"]
        case "neut", "neut, or plural (only women)": return ["agree-neut"]
        case "neut, or fem G", "neut, fem G, or plural (only women)": return ["agree-neut", "gen"]
        case "masc": return [lemma.hasSuffix("i") ? "agree-i" : "agree-masc"]  // prvi and školski always end in -i
        case "masc before a noun, or plural (men or mixed)": return ["agree-i"]
        case "fem A": return ["adj-u"]
        case "fem DL", "masc or neut DL": return ["adj-dl"]
        case "fem G", "fem G, or plural (only women)": return ["gen"]
        case "fem G, or fem plural": return ["gen", "plural"]
        case "neut, fem G, or fem plural": return ["agree-neut", "gen", "plural"]
        case "fem, or neut plural": return ["agree-fem", "plural"]
        case "A, male person or animal": return ["adj-og"]
        case "A, male person or animal, or G": return ["adj-og", "gen"]
        case "A": return ["pron"]
        case "I sg", "long I", "fem I", "masc or neut I": return ["with"]
        case "masc or neut DL, or fem I": return ["adj-dl", "with"]
        case "long A", "long G": return ["pron-long"]
        case "long DL": return ["pron-long", "with"]  // s nama
        default: return []
        }
    }

    /// Tags no skill covers: dictionary forms, subject pronouns, and the only-women plural, which has few sentences.
    static let uncoveredTags: Set<String> = ["inf", "N", "plural (only women)", "the form for masculine and neuter nouns"]

    /// The skill of a little word, by its folded spelling. s is from or with: the rule at hand tells which.
    static func id(littleWord folded: String, points: Set<String> = []) -> String? {
        switch folded {
        case "s", "sa": return Skill.with(id: "with")?.points.contains(where: points.contains) == true ? "with" : "from"
        case "se": return "se"
        case "ne", "nije", "nisam", "nisi", "nismo", "niste", "nisu", "nema", "nemam", "nemas", "nemamo", "nemate": return "neg"
        case "sam", "si", "je", "smo", "ste", "su": return "biti"
        case "me", "te", "ga", "ju", "nas", "vas", "ih": return "pron"
        case "mu", "joj", "nam", "vam", "im": return "pron-dl"
        case "iz", "od", "do", "prije", "poslije": return "from"
        case "li", "jesam", "jesi", "jesmo", "jeste", "jesu": return "li"
        case "koga", "kome", "cega": return "ask"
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
