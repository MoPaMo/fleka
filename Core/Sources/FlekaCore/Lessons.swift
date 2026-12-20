import Foundation

public extension Exercise {
    /// 1 = recognise (pick, chips, build), 2 = produce with help (listen, translate), 3 = speak.
    var stage: Int {
        switch type {
        case .pickForm?, .chips?, .build?: return 1
        case .speak?: return 3
        default: return 2
        }
    }
}

/// A small seeded generator, so a lesson can be rebuilt exactly in tests.
public struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64

    public init(seed: UInt64) { state = seed &+ 0x9E37_79B9_7F4A_7C15 }

    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

public enum LessonPlanner {
    public static let lessonLength = 10
    public static let reviewLength = 12
    public static let maxLevel = 3

    /// Share of each stage (1, 2, 3) in a lesson at a level.
    static func mix(level: Int) -> [Double] {
        switch level {
        case ...1: return [0.7, 0.3, 0.0]
        case 2: return [0.3, 0.6, 0.1]
        default: return [0.1, 0.6, 0.3]
        }
    }

    /// A lesson for one chapter: easier stages first, each sentence at most once,
    /// every grammar point covered when the pool allows it.
    public static func lesson(chapter: Chapter, level: Int, seed: UInt64,
                              length: Int = lessonLength, speaking: Bool = true) -> [Exercise] {
        var generator = SeededGenerator(seed: seed)
        let pool = chapter.exercises.filter { $0.type != nil && (speaking || $0.stage < 3) }.shuffled(using: &generator)
        let shares = mix(level: level)
        var targets = shares.map { Int(($0 * Double(length)).rounded()) }
        if !speaking { targets[1] += targets[2]; targets[2] = 0 }

        var picked: [Exercise] = []
        var sentences: Set<String> = []
        func take(_ exercise: Exercise) {
            picked.append(exercise)
            if let sentence = exercise.sentence { sentences.insert(sentence) }
        }
        func fresh(_ exercise: Exercise) -> Bool {
            guard let sentence = exercise.sentence else { return true }
            return !sentences.contains(sentence)
        }
        // First pass: one exercise per grammar point, at the level's main stage.
        let mainStage = (shares.firstIndex(of: shares.max() ?? 0) ?? 0) + 1
        for point in chapter.grammarPoints {
            let candidates = pool.filter { ($0.points ?? []).contains(point.id) && fresh($0) && !picked.contains($0) }
            if let best = candidates.first(where: { $0.stage == mainStage }) ?? candidates.first {
                take(best)
            }
        }
        // Then fill each stage up to its target, then anything left.
        for stage in 1...3 {
            let have = picked.filter { $0.stage == stage }.count
            for exercise in pool where picked.count < length && exercise.stage == stage && fresh(exercise) && !picked.contains(exercise) {
                if picked.filter({ $0.stage == stage }).count >= max(targets[stage - 1], have) { break }
                take(exercise)
            }
        }
        for exercise in pool where picked.count < length && fresh(exercise) && !picked.contains(exercise) {
            take(exercise)
        }
        for exercise in pool where picked.count < length && !picked.contains(exercise) {
            take(exercise)
        }
        return Array(picked.prefix(length)).sorted { $0.stage < $1.stage }
    }

    /// Grammar points whose review is due, most overdue first.
    public static func duePoints(chapters: [Chapter], memory: [String: MemoryState], now: Date) -> [String] {
        let known = Set(chapters.flatMap { $0.grammarPoints.map(\.id) })
        return memory
            .filter { known.contains($0.key) && $0.value.due <= now }
            .sorted { $0.value.due < $1.value.due }
            .map(\.key)
    }

    /// A review across chapters, drawn from the due grammar points (at most four per session).
    public static func review(chapters: [Chapter], memory: [String: MemoryState], now: Date, seed: UInt64,
                              length: Int = reviewLength, speaking: Bool = true) -> [Exercise] {
        let due = Array(duePoints(chapters: chapters, memory: memory, now: now).prefix(4))
        guard !due.isEmpty else { return [] }
        var generator = SeededGenerator(seed: seed)
        let all = chapters.flatMap(\.exercises).filter { $0.type != nil && (speaking || $0.stage < 3) }
        let perPoint = max(1, length / due.count)
        var picked: [Exercise] = []
        var sentences: Set<String> = []
        for point in due {
            let shuffled = all.filter { ($0.points ?? []).contains(point) }.shuffled(using: &generator)
            let candidates = shuffled.filter { $0.stage >= 2 } + shuffled.filter { $0.stage < 2 }
            var count = 0
            for exercise in candidates where count < perPoint {
                if let sentence = exercise.sentence, sentences.contains(sentence) { continue }
                picked.append(exercise)
                if let sentence = exercise.sentence { sentences.insert(sentence) }
                count += 1
            }
        }
        return Array(picked.shuffled(using: &generator).prefix(length)).sorted { $0.stage < $1.stage }
    }
}
