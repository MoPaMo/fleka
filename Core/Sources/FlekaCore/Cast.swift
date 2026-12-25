import Foundation

/// What a cast member is doing: nothing much, waiting for your answer, working something out, or reacting to it.
public enum CastMood: Equatable, Sendable {
    case neutral, waiting, thinking, happy, sad
}

/// Everyone who says the lesson sentences. The raw value is their image; tools/art/draw_fleka.py draws them.
public enum Cast: String, CaseIterable, Sendable {
    case ana = "CastAna", ivan = "CastIvan", baka = "CastBaka", fleka = "Fleka"
    case goran = "CastGoran", ivana = "CastIvana", luka = "CastLuka"
    case marko = "CastMarko", petra = "CastPetra", djed = "CastDjed", maja = "CastMaja"
    case mama = "CastMama", tata = "CastTata", josip = "CastJosip", nika = "CastNika"

    /// Whoever a story line names, which is their image without "Cast": ana, goran, fleka. Nil is the narrator.
    public init?(who: String?) {
        guard let cast = Self.allCases.first(where: { $0.rawValue.replacingOccurrences(of: "Cast", with: "").lowercased() == who })
        else { return nil }
        self = cast
    }

    public var name: String {
        switch self {
        case .ana: return "Ana"
        case .ivan: return "Ivan"
        case .baka: return "Baka Mara"
        case .fleka: return "Fleka"
        case .goran: return "Goran"
        case .ivana: return "Ivana"
        case .luka: return "Luka"
        case .marko: return "Marko"
        case .petra: return "Petra"
        case .djed: return "Djed Stipe"
        case .maja: return "Maja"
        case .mama: return "Mama"
        case .tata: return "Tata"
        case .josip: return "Josip"
        case .nika: return "Nika"
        }
    }

    /// The same speaker for the same sentence, every time.
    public static func pick(_ key: String) -> Cast { pick(key, from: allCases) }

    private static func pick(_ key: String, from cast: [Cast]) -> Cast {
        var hash: UInt32 = 2_166_136_261
        for byte in key.utf8 { hash = (hash ^ UInt32(byte)) &* 16_777_619 }
        return cast[Int(hash % UInt32(cast.count))]
    }

    private static let women: Set<Cast> = [.ana, .baka, .ivana, .petra, .maja, .mama, .nika]
    private static let men: Set<Cast> = [.ivan, .goran, .luka, .marko, .djed, .tata, .josip]
    /// Maja is six. She leaves these to the others.
    static let grownUpWords: Set<String> = ["beer", "wine", "coffee", "coffees", "work", "working", "job", "student", "teacher", "car", "driving", "drive",
                                            "shave", "shaving", "wife", "husband", "girlfriend", "boyfriend"]

    /// For voices that come in two kinds. Fleka is a he.
    public var isWoman: Bool { Self.women.contains(self) }

    /// Who says a sentence: someone it suits. A woman says "Spavala sam", Goran says "Zovem se Goran", and nobody talks about
    /// themselves by name. The English tells, because it says which of them is meant.
    public static func speaker(of sentence: Sentence) -> Cast {
        let english = sentence.en
        func words(_ text: Substring) -> [String] { text.split { !$0.isLetter }.map(String.init) }
        func cast(named name: String) -> Cast? {
            switch name {
            case "Grandma": return .baka
            case "Grandpa": return .djed
            case "Mom", "mom": return .mama
            case "Dad", "dad": return .tata
            default: return allCases.first { $0.name == name }
            }
        }

        for opening in ["My name is ", "I'm ", "We're "] where english.hasPrefix(opening) {
            guard let name = words(english.dropFirst(opening.count)).first, name.first?.isUppercase == true else { continue }
            // Not everyone has a drawing: Dario, for one.
            return cast(named: name) ?? pick(sentence.id, from: allCases.filter { (name.hasSuffix("a") ? women : men).contains($0) })
        }
        let said = words(english[...])
        let mentioned = Set(said.compactMap(cast))
        var suited = allCases.filter { !mentioned.contains($0) }
        if said.contains(where: { grownUpWords.contains($0.lowercased()) }) { suited.removeAll { $0 == .maja } }
        if english.contains("(a man") { suited.removeAll { !men.contains($0) } }
        if english.contains("(a woman") || english.contains("(only women") { suited.removeAll { !women.contains($0) } }
        return pick(sentence.id, from: suited.isEmpty ? allCases : suited)
    }

    /// The image for a frame: CastAna, CastAnaBlink, CastAnaHappy2.
    public func image(_ frame: String) -> String {
        rawValue + (self == .fleka && frame == "Sad" ? "Oops" : frame)
    }

    // MARK: - How they move

    private typealias Frame = SpriteLoop.Frame

    private static let blinks = [Frame("", 3.4), Frame("Blink", 0.13), Frame("", 4.3), Frame("Blink", 0.11), Frame("", 0.16), Frame("Blink", 0.11)]

    /// Still, apart from a blink now and then.
    public static let rest = SpriteLoop(cycle: blinks)
    /// The mouth while the voice reads: uneven, like syllables.
    public static let talk = SpriteLoop(cycle: [Frame("Talk", 0.18), Frame("", 0.13), Frame("Oh", 0.18), Frame("Talk", 0.2), Frame("", 0.16),
                                                Frame("Talk", 0.17), Frame("Oh", 0.2), Frame("", 0.22)])

    /// Their own small habit: Ana waves, Ivan's fish wriggles, Goran nods off, Petra tests her knee,
    /// Josip looks out for Fleka.
    private var habit: [Frame] {
        func again(_ count: Int, _ idle: Double, _ rest: Double) -> [Frame] {
            SpriteLoop.times(count, [Frame("Idle", idle), Frame("", rest)])
        }
        switch self {
        case .ana: return again(3, 0.3, 0.24)
        case .ivan: return again(4, 0.12, 0.12)
        case .baka: return again(3, 0.22, 0.2)
        case .fleka: return again(1, 1.6, 0.4)
        case .goran: return again(1, 2.6, 0.4)
        case .ivana: return again(4, 0.45, 0.45)
        case .luka: return again(4, 0.34, 0.34)
        case .marko: return again(4, 0.34, 0.3)
        case .petra: return again(2, 0.34, 0.7)
        case .djed: return again(3, 0.32, 0.38)
        case .maja: return again(3, 0.5, 0.36)
        case .mama: return again(3, 0.5, 0.4)
        case .tata: return again(4, 0.3, 0.3)
        case .josip: return again(2, 0.9, 0.5)
        case .nika: return again(4, 0.32, 0.28)
        }
    }

    /// `fidgets` adds the habit every ten seconds or so, for the path, where nothing else is going on.
    public func loop(_ mood: CastMood, talking: Bool = false, fidgets: Bool = false) -> SpriteLoop {
        switch mood {
        case .happy: return SpriteLoop(once: SpriteLoop.times(3, [Frame("Happy", 0.28), Frame("Happy2", 0.22)]), cycle: [Frame("Happy", 1)])
        case .sad: return SpriteLoop(cycle: [Frame("Sad", 1)])
        case .thinking: return SpriteLoop(cycle: [Frame("Think", 1)])
        case .neutral, .waiting:
            if talking { return Self.talk }
            // If you take your time over a question, they think along.
            if mood == .waiting { return SpriteLoop(once: Self.blinks + Self.blinks, cycle: [Frame("Think", 4)] + Self.blinks) }
            return fidgets ? SpriteLoop(cycle: Self.blinks + [Frame("", 1.4)] + habit) : Self.rest
        }
    }
}

/// Big Fleka, after a lesson and on the home screens: he hops for joy a few times, then sits and wags his tail.
public enum MascotMood: String, CaseIterable, Sendable {
    case neutral = "", happy = "Happy", oops = "Oops", cheer = "Cheer", love = "Love"

    public func image(_ frame: String) -> String { "Fleka" + frame }

    public var loop: SpriteLoop {
        typealias Frame = SpriteLoop.Frame
        let wag = SpriteLoop.times(3, [Frame("Happy", 0.26), Frame("Happy2", 0.22)]) + [Frame("Happy", 3.2)]
        switch self {
        case .neutral: return Cast.rest
        case .happy: return SpriteLoop(cycle: wag)
        case .oops: return SpriteLoop(cycle: [Frame("Oops", 1)])
        case .cheer: return SpriteLoop(once: SpriteLoop.times(5, [Frame("Cheer", 0.36), Frame("Cheer2", 0.3)]), cycle: wag)
        case .love: return SpriteLoop(cycle: [Frame("Love", 0.7), Frame("Love2", 0.6)])
        }
    }
}
