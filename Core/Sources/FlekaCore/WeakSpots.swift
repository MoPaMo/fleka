import Foundation

/// One line of the error log.
public struct ErrorEntry: Codable, Sendable, Equatable {
    public let date: Date
    public let exercise: String
    public let sentence: String
    public let mode: PracticeMode
    public let seconds: Int
    public let hint: Bool
    public let finding: Finding
}

/// Recent results for one skill, point or word.
public struct SpotRecord: Codable, Sendable, Equatable {
    public enum Result: String, Codable, Sendable { case right, wrong, gaveUp }

    public struct Outcome: Codable, Sendable, Equatable {
        public let date: Date
        public let sentence: String
        public let result: Result
        public let mode: PracticeMode
    }

    /// The last 16, oldest first.
    public var outcomes: [Outcome] = []
    /// Set while this is a weak spot.
    public var weakSince: Date?
    public var timesFixed = 0
    /// Where the errors happened, and which skill's form you used instead.
    public var errorModes: Set<PracticeMode> = []
    public var confusedWith: [String: Int] = [:]

    public init() {}

    static let window = 16

    mutating func add(_ outcome: Outcome) {
        outcomes.append(outcome)
        if outcomes.count > SpotRecord.window { outcomes.removeFirst(outcomes.count - SpotRecord.window) }
    }

    var misses: [Outcome] { outcomes.filter { $0.result != .right } }
    public var wrong: Int { outcomes.filter { $0.result == .wrong }.count }
    public var gaveUp: Int { outcomes.filter { $0.result == .gaveUp }.count }

    /// The same cause in different sentences, at least one of them a real wrong answer. A grammar rule
    /// is specific enough after two; a chapter point or a word takes three.
    func showsPattern(_ key: String) -> Bool {
        let needed = if case .skill = SpotKey(key) { WeakSpot.ruleMissesToFlag } else { WeakSpot.missesToFlag }
        return wrong > 0 && Set(misses.map(\.sentence)).count >= needed
    }

    /// The right answers since your last error that count towards fixing a weak spot.
    var rightsSinceError: [Outcome] {
        let since = outcomes.lastIndex { $0.result != .right }.map { outcomes[($0 + 1)...] } ?? outcomes[...]
        // Dictation gives the form away, so it only counts for errors made while listening.
        let onlyListening = errorModes == [.listen]
        return since.filter { $0.mode != .listen || onlyListening }
    }

    /// How many right answers would still bring a weak spot forward today: none when all it needs is another day.
    func neededToday(now: Date, calendar: Calendar) -> Int {
        let state = fix(calendar: calendar)
        let today = CourseProgress.day(now, calendar)
        let practisedToday = rightsSinceError.contains { CourseProgress.day($0.date, calendar) == today }
        return max(WeakSpot.rightsToFix - state.right, state.needsTyping ? 1 : 0,
                   state.days < WeakSpot.daysToFix && !practisedToday ? 1 : 0)
    }

    /// How far a weak spot is towards being fixed.
    func fix(calendar: Calendar) -> FixProgress {
        let rights = rightsSinceError
        let days = Set(rights.map { CourseProgress.day($0.date, calendar) })
        let needed: PracticeMode? = errorModes.contains(.type) ? .type : errorModes.contains(.build) ? .build : nil
        let hardEnough = switch needed {
        case .type?: rights.contains { $0.mode == .type }
        case .build?: rights.contains { $0.mode == .type || $0.mode == .build }
        default: true
        }
        return FixProgress(right: min(Set(rights.map(\.sentence)).count, WeakSpot.rightsToFix),
                           days: min(days.count, WeakSpot.daysToFix), needsTyping: !hardEnough)
    }
}

/// Three right answers in different sentences, on two days, at least one as hard as your errors.
public struct FixProgress: Sendable, Equatable {
    public let right: Int
    public let days: Int
    /// You got it wrong while writing, and haven't written it right since.
    public let needsTyping: Bool

    public var done: Bool { right >= WeakSpot.rightsToFix && days >= WeakSpot.daysToFix && !needsTyping }
}

public struct WeakSpot: Sendable, Equatable, Identifiable {
    public static let missesToFlag = 3
    public static let ruleMissesToFlag = 2
    public static let rightsToFix = 3
    public static let daysToFix = 2

    public var id: String { key }
    public let key: String
    public let wrong: Int
    public let gaveUp: Int
    /// All recent tries, right ones included.
    public let total: Int
    public let errorModes: Set<PracticeMode>
    public let confusedWith: String?
    public let since: Date
    public let fix: FixProgress
}

/// How a weak spot is shown.
public struct SpotInfo: Sendable, Equatable {
    public let title: String
    public let rule: String

    public init?(key: String, chapters: [Chapter]) {
        switch SpotKey(key) {
        case let .skill(id):
            guard let skill = Skill.with(id: id) else { return nil }
            title = skill.title
            rule = skill.rule
        case let .point(id):
            guard let point = chapters.lazy.flatMap(\.grammarPoints).first(where: { $0.id == id }) else { return nil }
            title = point.title
            rule = point.rule ?? ""
        case let .word(lemma):
            guard let word = chapters.lazy.flatMap({ $0.words ?? [] }).first(where: { $0.lemma == lemma }) else { return nil }
            title = "The word \(lemma)"
            rule = "**\(lemma)** = \(word.en)"
        }
    }
}

extension CourseProgress {
    static let errorLogLimit = 500

    /// Files first tries: errors into the log, results into the spot records, and flags or clears weak spots.
    mutating func book(attempts: [Attempt], now: Date, calendar: Calendar) {
        for attempt in attempts {
            log(attempt.findings, exercise: attempt.exercise.id, sentence: attempt.sentence, mode: attempt.exercise.mode,
                seconds: attempt.seconds, hint: attempt.hint, now: now)
            if attempt.right {
                for key in attempt.tested {
                    // Words are only followed once you've had one wrong; a word hint gives the word away.
                    if key.hasPrefix("word:") && (spots[key] == nil || attempt.hint) { continue }
                    var record = spots[key] ?? SpotRecord()
                    record.add(.init(date: now, sentence: attempt.sentence, result: .right, mode: attempt.exercise.mode))
                    if record.weakSince != nil && record.fix(calendar: calendar).done {
                        // Start afresh: only new errors can bring it back.
                        record.outcomes.removeAll { $0.result != .right }
                        record.weakSince = nil
                        record.errorModes = []
                        record.confusedWith = [:]
                        record.timesFixed += 1
                        counters["spotsFixed", default: 0] += 1
                    }
                    spots[key] = record
                }
            } else {
                miss(attempt.findings, sentence: attempt.sentence, mode: attempt.exercise.mode, now: now)
            }
        }
    }

    /// Books tries outside a lesson, e.g. for the demo.
    public mutating func bookAttempts(_ attempts: [Attempt], now: Date, calendar: Calendar = .current) {
        book(attempts: attempts, now: now, calendar: calendar)
    }

    /// Files the errors found in a writing task.
    public mutating func bookWriting(_ findings: [Finding], prompt: String, now: Date) {
        for finding in findings {
            let sentence = finding.expected ?? prompt
            log([finding], exercise: prompt, sentence: sentence, mode: .type, seconds: 0, hint: false, now: now)
            miss([finding], sentence: sentence, mode: .type, now: now)
        }
    }

    private mutating func log(_ findings: [Finding], exercise: String, sentence: String, mode: PracticeMode, seconds: Int,
                              hint: Bool, now: Date) {
        errorLog += findings.map {
            ErrorEntry(date: now, exercise: exercise, sentence: sentence, mode: mode, seconds: seconds, hint: hint, finding: $0)
        }
        if errorLog.count > CourseProgress.errorLogLimit { errorLog.removeFirst(errorLog.count - CourseProgress.errorLogLimit) }
    }

    private mutating func miss(_ findings: [Finding], sentence: String, mode: PracticeMode, now: Date) {
        for finding in findings {
            guard let key = finding.key else { continue }
            var record = spots[key] ?? SpotRecord()
            record.add(.init(date: now, sentence: sentence, result: finding.cause == .gaveUp ? .gaveUp : .wrong, mode: mode))
            record.errorModes.insert(mode)
            if let other = finding.confusedWith, other != key { record.confusedWith[other, default: 0] += 1 }
            if record.weakSince == nil && record.showsPattern(key) { record.weakSince = now }
            spots[key] = record
        }
    }

    /// Flags the patterns already on file, for when the rule for one gets looser.
    public mutating func flagPatterns(now: Date, calendar: Calendar = .current) {
        for (key, record) in spots where record.weakSince == nil && record.showsPattern(key) && !record.fix(calendar: calendar).done {
            spots[key]?.weakSince = now
        }
    }

    /// Your weak spots, the most often wrong first.
    public func weakSpots(calendar: Calendar = .current) -> [WeakSpot] {
        spots.compactMap { key, record -> WeakSpot? in
            guard let since = record.weakSince else { return nil }
            let confused = record.confusedWith.max { ($0.value, $1.key) < ($1.value, $0.key) }?.key
            return WeakSpot(key: key, wrong: record.wrong, gaveUp: record.gaveUp, total: record.outcomes.count,
                            errorModes: record.errorModes, confusedWith: confused, since: since, fix: record.fix(calendar: calendar))
        }
        .sorted { a, b in
            let missesA = a.wrong + a.gaveUp, missesB = b.wrong + b.gaveUp
            return missesA == missesB ? a.key < b.key : missesA > missesB
        }
    }

    /// The weak spots that practice can bring forward today, the most often wrong first.
    public func openSpots(now: Date, calendar: Calendar = .current) -> [WeakSpot] {
        weakSpots(calendar: calendar).filter { neededToday(for: $0.key, now: now, calendar: calendar) > 0 }
    }

    func neededToday(for key: String, now: Date, calendar: Calendar) -> Int {
        spots[key]?.neededToday(now: now, calendar: calendar) ?? 0
    }

    /// Your latest errors on one spot, newest first, one per sentence.
    public func errors(for key: String, limit: Int = 5) -> [ErrorEntry] {
        var seen: Set<String> = []
        let entries = errorLog.reversed().filter { $0.finding.key == key && seen.insert($0.sentence).inserted }
        return Array(entries.prefix(limit))
    }
}

extension LessonPlanner {
    public static let weakSpotLength = 12

    /// Practice for one weak spot: sentences you haven't had wrong first, from picking to typing, mixed
    /// with the form you confuse it with.
    public static func weakSpot(_ spot: WeakSpot, chapters: [Chapter], progress: CourseProgress, analyzer: ErrorAnalyzer,
                                seed: UInt64, speaking: Bool = true, listening: Bool = true) -> [Exercise] {
        var generator = SeededGenerator(seed: seed)
        let onlyListening = spot.errorModes == [.listen] && listening
        let pool = spotPool(chapters, progress, analyzer).filter { $0.exercise.mode != .listen || onlyListening }
        let ordered = spotItems(for: spot.key, in: pool, progress, using: &generator)
        guard Set(ordered.map { $0.sentence ?? $0.id }).count >= WeakSpot.rightsToFix else { return [] }

        var picker = Picker(learner: Learner(progress), vocabulary: analyzer.vocabulary)
        let shares = spot.errorModes.contains(.type) ? [0.1, 0.2, 0.2, 0.5, 0] : [0.15, 0.35, 0.25, 0.25, 0]
        var lesson = picker.pick(from: ordered, shares: shares, length: 8)

        var other = spot.confusedWith
        if other == nil, case let .skill(id) = SpotKey(spot.key) { other = Skill.with(id: id)?.contrast }
        if let other {
            let contrast = pool.filter { $0.tested.contains(other) && !$0.tested.contains(spot.key) }.map(\.exercise)
                .filter(picker.fresh).shuffled(using: &generator)
            lesson += picker.pick(from: contrast, shares: [0, 0.34, 0.33, 0.33, 0], length: 3)
        }
        lesson = lesson.shuffled(using: &generator)
        return eased(lesson, aloud: speaking, chapters, progress)
    }

    /// One session for all your weak spots: an item on each that can move forward today, the worst first, then more rounds
    /// until it's full. The items come mixed, so you have to work out which rule each one needs.
    public static func weakSpots(chapters: [Chapter], progress: CourseProgress, analyzer: ErrorAnalyzer, now: Date, seed: UInt64,
                                 speaking: Bool = true, listening: Bool = true, calendar: Calendar = .current) -> [Exercise] {
        var generator = SeededGenerator(seed: seed)
        let pool = spotPool(chapters, progress, analyzer)
        let open = progress.openSpots(now: now, calendar: calendar).map { spot in
            let onlyListening = spot.errorModes == [.listen] && listening
            let own = pool.filter { $0.exercise.mode != .listen || onlyListening }
            return (kinds: spotKinds(spot), needed: progress.neededToday(for: spot.key, now: now, calendar: calendar),
                    items: spotItems(for: spot.key, in: own, progress, using: &generator))
        }
        var picker = Picker(learner: Learner(progress), vocabulary: analyzer.vocabulary)
        var lesson: [Exercise] = []
        var given = open.map { _ in 0 }
        // First what each spot still needs today, then extra rounds if there's room.
        for extra in [false, true] {
            var added = true
            while added && lesson.count < weakSpotLength {
                added = false
                for (index, spot) in open.enumerated() where lesson.count < weakSpotLength && (extra || given[index] < spot.needed) {
                    let kind = spot.kinds[given[index] % spot.kinds.count]
                    let left = spot.items.filter(picker.fresh)
                    let next = picker.pick(from: left.filter { $0.bucket == kind } + left.filter { $0.bucket != kind }, shares: [], length: 1)
                    guard !next.isEmpty else { continue }
                    lesson += next
                    given[index] += 1
                    added = true
                }
            }
        }
        return eased(lesson.shuffled(using: &generator), aloud: speaking, chapters, progress)
    }

    /// The kinds of item a spot gets, round by round. If you still have to write it right yourself, that comes first.
    private static func spotKinds(_ spot: WeakSpot) -> [Int] {
        let typing = spot.errorModes.contains(.type)
        if spot.fix.needsTyping { return typing ? [3, 1, 2] : [2, 1, 3] }
        return typing ? [2, 3, 1] : [1, 2, 3]
    }

    /// Everything you've been taught that can test a weak spot, with what it tests.
    private static func spotPool(_ chapters: [Chapter], _ progress: CourseProgress,
                                 _ analyzer: ErrorAnalyzer) -> [(exercise: Exercise, tested: Set<String>)] {
        taught(started(chapters, progress).flatMap(\.exercises), progress)
            .filter { $0.type != nil && $0.mode != .speak }
            .map { (exercise: $0, tested: analyzer.tested($0)) }
    }

    /// A spot's items in a new order: sentences you haven't had first, then ones you've had wrong. Those you've got right
    /// since your last error come last, because a sentence counts only once.
    private static func spotItems(for key: String, in pool: [(exercise: Exercise, tested: Set<String>)], _ progress: CourseProgress,
                                  using generator: inout SeededGenerator) -> [Exercise] {
        let record = progress.spots[key]
        let missed = Set((record?.misses ?? []).map(\.sentence)).union(progress.errors(for: key, limit: 40).map(\.sentence))
        let practised = Set((record?.outcomes ?? []).map(\.sentence))
        let counted = Set((record?.rightsSinceError ?? []).map(\.sentence))
        func rank(_ exercise: Exercise) -> Int {
            let sentence = exercise.sentence ?? exercise.id
            return counted.contains(sentence) ? 3 : missed.contains(sentence) ? 2 : practised.contains(sentence) ? 1 : 0
        }
        let items = pool.filter { $0.tested.contains(key) }.map(\.exercise).shuffled(using: &generator)
        return (0...3).flatMap { level in items.filter { rank($0) == level } }
    }

    /// Easiest kinds first, and one of the sentences said aloud at the end.
    private static func eased(_ lesson: [Exercise], aloud: Bool, _ chapters: [Chapter], _ progress: CourseProgress) -> [Exercise] {
        let sorted = lesson.enumerated().sorted { ($0.element.rank, $0.offset) < ($1.element.rank, $1.offset) }.map(\.element)
        guard aloud else { return sorted }
        let said = Set(sorted.compactMap(\.sentence))
        let last = started(chapters, progress).flatMap(\.exercises)
            .first { $0.type == .speak && $0.sentence.map(said.contains) ?? false }
        return sorted + (last.map { [$0] } ?? [])
    }
}
