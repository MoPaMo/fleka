import Foundation

/// First-try results for one grammar point in one lesson.
public struct PointResult: Codable, Sendable, Equatable {
    public var correct: Int
    public var total: Int

    public init(correct: Int = 0, total: Int = 0) {
        self.correct = correct
        self.total = total
    }

    public var accuracy: Double { total == 0 ? 0 : Double(correct) / Double(total) }
}

/// What one finished lesson adds to your progress.
public struct LessonSummary: Sendable, Equatable {
    public var chapterID: String?
    public var step: Int?
    public var xp: Int
    public var results: [String: PointResult]
    public var seen: Set<String>
    public var introduced: Set<String>
    public var bestCombo: Int
    public var accuracy: Double
    public var isReview: Bool
    public var spoken: Int
    /// Exercise ids missed on the first try, and ids answered right on the first try.
    public var missed: Set<String>
    public var correct: Set<String>
    /// No mistakes at all.
    public var perfect: Bool
    /// How many steps the chapter has, so finishing the last one can stamp the town.
    public var chapterSteps: Int?
    /// Every first try, with what went wrong, for the error log and weak spots.
    public var attempts: [Attempt] = []
    /// Sentences practised, so the next lesson can choose others.
    public var sentences: Set<String> = []
    /// Words you tapped to see what they mean, and the sentence each was in.
    public var lookups: [String: String] = [:]
    /// The review of the rules that are due, or a look back on the path. A workout isn't one.
    public var repeatsDue = false
    /// Answers of your own, from "Your turn".
    public var written = 0

    public init(chapterID: String? = nil, step: Int? = nil, xp: Int = 0, results: [String: PointResult] = [:],
                seen: Set<String> = [], introduced: Set<String> = [], bestCombo: Int = 0, accuracy: Double = 1,
                isReview: Bool = false, spoken: Int = 0, missed: Set<String> = [], correct: Set<String> = [],
                perfect: Bool = false, chapterSteps: Int? = nil) {
        self.chapterID = chapterID
        self.step = step
        self.xp = xp
        self.results = results
        self.seen = seen
        self.introduced = introduced
        self.bestCombo = bestCombo
        self.accuracy = accuracy
        self.isReview = isReview
        self.spoken = spoken
        self.missed = missed
        self.correct = correct
        self.perfect = perfect
        self.chapterSteps = chapterSteps
    }
}

/// A rule you met again a day or more later, and whether you still knew it: the first question on it, without its card.
public struct Recall: Codable, Sendable, Equatable {
    public let day: String
    public let point: String
    /// Days since you had last met it.
    public let gap: Int
    public let knew: Bool
    /// How it was asked: picking a form leaves room for a lucky guess, typing doesn't.
    public let mode: PracticeMode
    /// How long the memory should have lasted, in days: with enough of these, the intervals can be checked against your own memory.
    public let stability: Double?

    public init(day: String, point: String, gap: Int, knew: Bool, mode: PracticeMode, stability: Double? = nil) {
        self.day = day
        self.point = point
        self.gap = gap
        self.knew = knew
        self.mode = mode
        self.stability = stability.map { ($0 * 10).rounded() / 10 }
    }

    // Short names: there will be thousands of these in the file.
    enum CodingKeys: String, CodingKey { case day = "d", point = "p", gap = "g", knew = "k", mode = "m", stability = "s" }
}

/// One day's activity, for the daily goal and quests.
public struct DayStats: Codable, Sendable, Equatable {
    public var xp = 0
    public var lessons = 0
    public var bestCombo = 0
    public var goodLessons = 0
    public var reviews = 0
    public var newPoints = 0
    public var spoken = 0
    /// Mini-games.
    public var games = 0

    public init() {}

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        xp = try c.decodeIfPresent(Int.self, forKey: .xp) ?? 0
        lessons = try c.decodeIfPresent(Int.self, forKey: .lessons) ?? 0
        bestCombo = try c.decodeIfPresent(Int.self, forKey: .bestCombo) ?? 0
        goodLessons = try c.decodeIfPresent(Int.self, forKey: .goodLessons) ?? 0
        reviews = try c.decodeIfPresent(Int.self, forKey: .reviews) ?? 0
        newPoints = try c.decodeIfPresent(Int.self, forKey: .newPoints) ?? 0
        spoken = try c.decodeIfPresent(Int.self, forKey: .spoken) ?? 0
        games = try c.decodeIfPresent(Int.self, forKey: .games) ?? 0
    }
}

public struct Quest: Sendable, Equatable, Identifiable {
    public let id: String
    public let title: String
    public let target: Int
    public let progress: Int

    public var done: Bool { progress >= target }
    public var fraction: Double { target == 0 ? 1 : min(1, Double(progress) / Double(target)) }

    public init(id: String, title: String, target: Int, progress: Int) {
        self.id = id
        self.title = title
        self.target = target
        self.progress = progress
    }
}

public struct ChestReward: Sendable, Equatable {
    public let xp: Int
    public let freeze: Bool
}

/// Everything Fleka remembers about you; saved as one JSON file on the phone.
public struct CourseProgress: Codable, Sendable, Equatable {
    /// 5 = a phrase step in EC 12, 13 and 15; 4 = a review step in every other chapter; 3 = more, smaller grammar points and a story per chapter;
    /// 2 = steps per grammar point; 1 = the first three-level builds.
    public static let currentVersion = 5
    public static let maxFreezes = 2

    public var version = CourseProgress.currentVersion
    public var xp = 0
    public var streak = 0
    public var lastPracticeDay: String?
    /// Completed steps per chapter id.
    public var levels: [String: Int] = [:]
    /// FSRS memory per grammar point id.
    public var memory: [String: MemoryState] = [:]
    public var lessonsDone = 0
    /// Lemmas you have met in an exercise.
    public var seenWords: Set<String> = []
    /// Sentences you have practised.
    public var seenSentences: Set<String> = []
    /// Grammar points whose teaching cards you have been through.
    public var introducedPoints: Set<String> = []
    public var days: [String: DayStats] = [:]
    /// XP per day; a lesson earns roughly 10 to 20.
    public var dailyGoal = 20
    public var streakFreezes = 0
    public var chestsOpened: Set<String> = []
    /// Exercise id -> when you last got it wrong. Cleared when you get it right.
    public var mistakes: [String: Date] = [:]
    public var bestStreak = 0
    /// Running totals for achievements: perfect, spoken, reviews, fixed, early, late, bestCombo,
    /// speedBest, speedRounds, sorted, sortBest, pairsRounds, earRounds, sprintRounds, written; and the stars won in games, per place.
    public var counters: [String: Int] = [:]
    /// Achievement id -> highest tier reached (1 bronze, 2 silver, 3 gold).
    public var achievements: [String: Int] = [:]
    /// Chapter id -> the day its town was stamped in your passport.
    public var stamps: [String: String] = [:]
    /// Days a streak freeze covered.
    public var frozenDays: Set<String> = []
    /// Months whose challenge you finished, as "2026-12". There is no such challenge any more; the badges stay on file.
    public var monthlyBadges: Set<String> = []
    /// Your wrong answers with their causes, oldest first.
    public var errorLog: [ErrorEntry] = []
    /// Recent results per skill, grammar point or word (see `SpotKey`), for finding weak spots.
    public var spots: [String: SpotRecord] = [:]
    /// Words you looked up, by lemma, until you know them.
    public var lookups: [String: WordLookup] = [:]
    /// Items you flagged as wrong; they stay out of practice until an update fixes them.
    public var flags: [ItemFlag] = []
    /// The day of your last review of what was due.
    public var lastReviewDay: String?
    /// Every rule you met again, oldest first: what the schedule can be checked against.
    public var recalls: [Recall] = []

    public init() {}

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        version = try c.decodeIfPresent(Int.self, forKey: .version) ?? 1
        xp = try c.decodeIfPresent(Int.self, forKey: .xp) ?? 0
        streak = try c.decodeIfPresent(Int.self, forKey: .streak) ?? 0
        lastPracticeDay = try c.decodeIfPresent(String.self, forKey: .lastPracticeDay)
        levels = try c.decodeIfPresent([String: Int].self, forKey: .levels) ?? [:]
        // One entry this build can't read costs that entry, not everything.
        memory = (try c.decodeIfPresent([String: Attempted<MemoryState>].self, forKey: .memory) ?? [:]).compactMapValues(\.value)
        lessonsDone = try c.decodeIfPresent(Int.self, forKey: .lessonsDone) ?? 0
        seenWords = try c.decodeIfPresent(Set<String>.self, forKey: .seenWords) ?? []
        seenSentences = try c.decodeIfPresent(Set<String>.self, forKey: .seenSentences) ?? []
        introducedPoints = try c.decodeIfPresent(Set<String>.self, forKey: .introducedPoints) ?? []
        days = try c.decodeIfPresent([String: DayStats].self, forKey: .days) ?? [:]
        dailyGoal = try c.decodeIfPresent(Int.self, forKey: .dailyGoal) ?? 20
        streakFreezes = try c.decodeIfPresent(Int.self, forKey: .streakFreezes) ?? 0
        chestsOpened = try c.decodeIfPresent(Set<String>.self, forKey: .chestsOpened) ?? []
        mistakes = try c.decodeIfPresent([String: Date].self, forKey: .mistakes) ?? [:]
        bestStreak = max(try c.decodeIfPresent(Int.self, forKey: .bestStreak) ?? 0, streak)
        counters = try c.decodeIfPresent([String: Int].self, forKey: .counters) ?? [:]
        achievements = try c.decodeIfPresent([String: Int].self, forKey: .achievements) ?? [:]
        stamps = try c.decodeIfPresent([String: String].self, forKey: .stamps) ?? [:]
        frozenDays = try c.decodeIfPresent(Set<String>.self, forKey: .frozenDays) ?? []
        monthlyBadges = try c.decodeIfPresent(Set<String>.self, forKey: .monthlyBadges) ?? []
        errorLog = (try? c.decodeIfPresent([ErrorEntry].self, forKey: .errorLog)) ?? []
        flags = (try? c.decodeIfPresent([ItemFlag].self, forKey: .flags)) ?? []
        spots = (try? c.decodeIfPresent([String: SpotRecord].self, forKey: .spots)) ?? [:]
        lookups = (try? c.decodeIfPresent([String: WordLookup].self, forKey: .lookups)) ?? [:]
        lastReviewDay = try? c.decodeIfPresent(String.self, forKey: .lastReviewDay)
        recalls = (try? c.decodeIfPresent([Recall].self, forKey: .recalls)) ?? []
        if version < 2 {
            // Old levels counted three rounds per chapter; steps now go per grammar point.
            levels = [:]
            version = 2
        }
    }

    // MARK: - Path

    public func level(_ chapterID: String) -> Int { levels[chapterID] ?? 0 }

    /// The first chapter is open, and so is one you have begun. Any other opens once the one before it is practised.
    public func isUnlocked(_ chapter: Chapter, in chapters: [Chapter]) -> Bool {
        guard let index = chapters.firstIndex(where: { $0.id == chapter.id }), index > 0 else { return true }
        return level(chapter.id) > 0 || isPractised(chapters[index - 1])
    }

    public func isDone(_ chapter: Chapter) -> Bool {
        level(chapter.id) >= LessonPlanner.steps(for: chapter).count
    }

    /// Everything but the story and your turn is done.
    public func isPractised(_ chapter: Chapter) -> Bool {
        level(chapter.id) >= LessonPlanner.steps(for: chapter).filter { !$0.isOptional }.count
    }

    // MARK: - Jumping ahead

    /// The grammar you would skip by jumping to a step: what a test to get there has to cover.
    public func skipped(to chapter: Chapter, step: Int, in chapters: [Chapter]) -> [GrammarPoint] {
        var points: [GrammarPoint] = []
        var reviews: [ClosedRange<Int>] = []
        for other in chapters where other.number <= chapter.number {
            let isTarget = other.id == chapter.id
            if !isTarget && isPractised(other) { continue }
            let steps = LessonPlanner.steps(for: other)
            var learned: [GrammarPoint] = []
            var practice = false
            for missed in steps.prefix(isTarget ? step : steps.count).dropFirst(level(other.id)) {
                switch missed {
                case let .learn(point): learned.append(point)
                case .practice: practice = true
                case let .review(range): reviews.append(range)
                case .phrases, .story, .yourTurn: break
                }
            }
            // A practice round goes over the whole chapter, so skipping one takes all of it.
            points += practice ? other.grammarPoints : learned
        }
        if points.isEmpty { points = chapters.filter { chapter in reviews.contains { $0.contains(chapter.number) } }.flatMap(\.grammarPoints) }
        return points
    }

    /// A passed test: everything before the step counts as known.
    public mutating func jump(to chapter: Chapter, step: Int, in chapters: [Chapter], now: Date, calendar: Calendar = .current) {
        markDone(before: chapter.number, in: chapters, now: now, calendar: calendar)
        for case let .learn(point) in LessonPlanner.steps(for: chapter).prefix(step) { introducedPoints.insert(point.id) }
        levels[chapter.id] = max(level(chapter.id), step)
        counters["jumps", default: 0] += 1
    }

    /// The chapter and step to do next. A story or your turn, if you left it out, doesn't call you back once a later town is
    /// under way.
    public func next(in chapters: [Chapter]) -> (chapter: Chapter, step: Int)? {
        let open = chapters.indices.filter { isUnlocked(chapters[$0], in: chapters) && !isDone(chapters[$0]) }
        let furthest = chapters.lastIndex { level($0.id) > 0 } ?? 0
        guard let index = open.first(where: { !(isPractised(chapters[$0]) && $0 < furthest) }) ?? open.first else { return nil }
        return (chapters[index], level(chapters[index].id))
    }

    /// Whether a review comes before the next step: once enough rules are due to fill one, or when a rule has waited for a week.
    /// Once every chapter is practised, any rule will do. Once a day at most, so there is always time for something new, and never
    /// right before the path looks back anyway.
    public func reviewIsNext(in chapters: [Chapter], now: Date, calendar: Calendar = .current) -> Bool {
        guard lastReviewDay != CourseProgress.day(now, calendar) else { return false }
        if let next = next(in: chapters), case .review? = LessonPlanner.steps(for: next.chapter).dropFirst(next.step).first { return false }
        let due = LessonPlanner.duePoints(chapters: chapters, memory: memory, now: now)
        guard let oldest = due.first.flatMap({ memory[$0]?.due }) else { return false }
        return due.count >= LessonPlanner.reviewRules || now.timeIntervalSince(oldest) >= 7 * 86_400 || chapters.allSatisfy(isPractised)
    }

    // MARK: - Updates to the course

    /// The grammar points version 2 taught, chapter by chapter, each followed by two practice steps.
    static let version2Points: [String: [String]] = [
        "ec01": ["cc", "hooks"], "ec02": ["pres3", "pres1", "irregular", "jos-vec"], "ec03": ["a-u", "no-prep", "names", "sto"],
        "ec04": ["ne", "nemam", "nikad", "jos-vise", "adverbs"], "ec05": ["no-change", "add-a", "case-base", "koga-sto"],
        "ec06": ["u-dest", "na-place", "na-event", "we", "kamo"], "ec07": ["se-self", "second", "shift", "itself", "igrati"],
        "ec08": ["je", "very", "nije", "rain", "where"], "ec09": ["numbers", "tens", "at", "time", "days", "za"],
        "ec10": ["fem", "neut", "masc", "i-nouns", "before", "very"], "ec11": ["colors", "shades", "fleeting", "how", "kao"],
        "ec12": ["greet", "ti-vi", "kako", "please"], "ec13": ["me-te", "ga-ju", "biti", "agree"],
        "ec14": ["fem-u", "alive", "same", "moj"],
    ]
    /// Points that version 3 added with something new in them; their cards still show when they first come up.
    static let newInVersion3: Set<String> = ["ec12.name", "ec12.wishes", "ec13.nisam"]

    /// Fits saved steps to the course as it is now.
    public mutating func upgrade(for chapters: [Chapter], now: Date = Date()) {
        guard version < CourseProgress.currentVersion, !chapters.isEmpty else { return }
        if version < 3 { fitToSmallerPoints(chapters) }
        // Whoever is past the place of a new review step has it behind them.
        if version < 4 {
            for chapter in chapters where LessonPlanner.reviewRange(in: chapter) != nil {
                let done = level(chapter.id)
                if done > LessonPlanner.reviewPosition(in: chapter) { levels[chapter.id] = done + 1 }
            }
        }
        // The same for a phrase step. Whoever has only practised the chapter gets it next.
        for chapter in chapters {
            let done = level(chapter.id)
            let place = LessonPlanner.steps(for: chapter).firstIndex { if case .phrases = $0 { return true } else { return false } }
            if let place, done > place { levels[chapter.id] = done + 1 }
        }
        // Chapters you had jumped over, before that took a test, count as known.
        if version < 4, let home = chapters.lastIndex(where: { chapter in chapter.grammarPoints.filter { memory[$0.id] != nil }.count >= 3 }) {
            for chapter in chapters[..<home] where !isPractised(chapter) { markDone(chapter, now: now) }
        }
        version = CourseProgress.currentVersion
    }

    /// Version 3: what you had finished stays finished, with the new story open, and a chapter you were in the middle
    /// of continues after the last point you had learned.
    private mutating func fitToSmallerPoints(_ chapters: [Chapter]) {
        for chapter in chapters {
            guard let old = CourseProgress.version2Points[chapter.id], let level = levels[chapter.id], level > 0 else { continue }
            let points = chapter.grammarPoints.map(\.id)
            let new: Int
            if level >= old.count {
                new = points.count + min(level - old.count, LessonPlanner.practiceRounds)
            } else {
                let learned = Set(old.prefix(level).map { "\(chapter.id).\($0)" })
                new = (points.lastIndex { learned.contains($0) } ?? -1) + 1
            }
            levels[chapter.id] = new
            // Points split off from ones you know hold nothing new.
            introducedPoints.formUnion(points.prefix(new).filter { !CourseProgress.newInVersion3.contains($0) })
        }
    }

    // MARK: - Streak

    /// The streak as it stands today. Missed days are covered by streak freezes, if you have enough.
    public func currentStreak(now: Date, calendar: Calendar = .current) -> Int {
        guard let gap = CourseProgress.daysSince(lastPracticeDay, now: now, calendar: calendar) else { return 0 }
        if gap <= 1 { return streak }
        return gap - 1 <= streakFreezes ? streak : 0
    }

    public func practisedToday(now: Date, calendar: Calendar = .current) -> Bool {
        lastPracticeDay == CourseProgress.day(now, calendar)
    }

    // MARK: - Lessons

    static let recallLimit = 3000
    /// From this many days on, a rule you still know earns extra XP and is worth a word at the end of the lesson.
    public static let longGap = 7

    /// Two XP for each rule you still knew after a week or more, up to ten.
    public static func bonus(for kept: [Recall]) -> Int { min(10, 2 * kept.count) }

    /// Books a finished lesson: XP, streak, step, words, intros, mistakes, day stats and FSRS memory.
    /// Returns the rules you still knew after a week or more.
    @discardableResult
    public mutating func finish(_ summary: LessonSummary, now: Date, calendar: Calendar = .current, fsrs: FSRS = FSRS()) -> [Recall] {
        bookDay(now: now, calendar: calendar)
        lessonsDone += 1
        seenWords.formUnion(summary.seen)
        seenSentences.formUnion(summary.sentences)
        let newPoints = summary.introduced.subtracting(introducedPoints).count
        introducedPoints.formUnion(summary.introduced)
        if let chapterID = summary.chapterID, let step = summary.step {
            levels[chapterID] = max(level(chapterID), step + 1)
        }
        let today = CourseProgress.day(now, calendar)
        if let chapterID = summary.chapterID, let steps = summary.chapterSteps, steps > 0,
           level(chapterID) >= steps, stamps[chapterID] == nil {
            stamps[chapterID] = today
        }
        counters["fixed", default: 0] += summary.correct.filter { mistakes[$0] != nil }.count
        if summary.perfect { counters["perfect", default: 0] += 1 }
        counters["spoken", default: 0] += summary.spoken
        if summary.written > 0 { counters["written", default: 0] += summary.written }
        counters["bestCombo"] = max(counter("bestCombo"), summary.bestCombo)
        if summary.isReview { counters["reviews", default: 0] += 1 }
        let hour = calendar.component(.hour, from: now)
        if hour < 8 { counters["early", default: 0] += 1 } else if hour >= 22 { counters["late", default: 0] += 1 }
        var results = summary.results
        if !summary.attempts.isEmpty {
            // An error on an older rule counts against the point that teaches it, not against this lesson's.
            for (skill, moved) in Blame.movedResults(summary.attempts) {
                guard let point = Skill.with(id: skill)?.points.first(where: { memory[$0] != nil }) else { continue }
                var result = results[point] ?? PointResult()
                result.correct += moved.correct
                result.total += moved.total
                results[point] = result
            }
            book(attempts: summary.attempts, now: now, calendar: calendar)
        }
        bookWords(summary, today: today)
        if summary.repeatsDue { lastReviewDay = today }
        let firstTries = Blame.firstTries(summary.attempts)
        let helped = Blame.helped(summary.attempts)
        var kept: [Recall] = []
        for (point, result) in results.sorted(by: { $0.key < $1.key }) where result.total > 0 {
            var rating = Rating(accuracy: result.accuracy)
            // With its card open, you didn't recall the rule on your own.
            if helped.contains(point), rating == .good || rating == .easy { rating = .hard }
            if let state = memory[point] {
                let last = CourseProgress.day(state.lastReview, calendar)
                if let first = firstTries[point], let gap = CourseProgress.daysSince(last, now: now, calendar: calendar), gap >= 1 {
                    let recall = Recall(day: today, point: point, gap: gap, knew: first.knew, mode: first.mode, stability: state.stability)
                    recalls.append(recall)
                    if recall.knew, gap >= CourseProgress.longGap { kept.append(recall) }
                }
                memory[point] = fsrs.next(state, rating, now: now)
            } else {
                memory[point] = fsrs.first(rating, now: now)
            }
        }
        if recalls.count > CourseProgress.recallLimit { recalls.removeFirst(recalls.count - CourseProgress.recallLimit) }
        let gained = summary.xp + CourseProgress.bonus(for: kept)
        xp += gained
        for id in summary.correct { mistakes.removeValue(forKey: id) }
        for id in summary.missed { mistakes[id] = now }
        if mistakes.count > 60 {
            for (id, _) in mistakes.sorted(by: { $0.value < $1.value }).prefix(mistakes.count - 60) {
                mistakes.removeValue(forKey: id)
            }
        }
        var stats = days[today] ?? DayStats()
        stats.xp += gained
        stats.lessons += 1
        stats.bestCombo = max(stats.bestCombo, summary.bestCombo)
        // Your own sentences aren't scored.
        if summary.accuracy >= 0.9, summary.written == 0 { stats.goodLessons += 1 }
        if summary.isReview { stats.reviews += 1 }
        stats.newPoints += newPoints
        stats.spoken += summary.spoken
        days[today] = stats
        pruneDays(now: now, calendar: calendar)
        return kept
    }

    /// Of the rules you met again after a week or more in the last two months, how many you still knew.
    public func lasting(now: Date, calendar: Calendar = .current) -> (knew: Int, of: Int) {
        let first = calendar.date(byAdding: .day, value: -60, to: now).map { CourseProgress.day($0, calendar) } ?? ""
        let long = recalls.filter { $0.gap >= CourseProgress.longGap && $0.day >= first }
        return (long.filter(\.knew).count, long.count)
    }

    /// How many lessons a saved copy holds; nil if it isn't one.
    public static func lessons(in copy: Data) -> Int? {
        struct Count: Decodable { let lessonsDone: Int }
        return (try? JSONDecoder().decode(Count.self, from: copy))?.lessonsDone
    }

    /// Kept for callers and tests that book a lesson field by field.
    public mutating func finishLesson(chapterID: String?, step: Int?, xp gained: Int, results: [String: PointResult],
                                      seen: Set<String> = [], introduced: Set<String> = [],
                                      now: Date, calendar: Calendar = .current, fsrs: FSRS = FSRS()) {
        finish(LessonSummary(chapterID: chapterID, step: step, xp: gained, results: results, seen: seen, introduced: introduced),
               now: now, calendar: calendar, fsrs: fsrs)
    }

    mutating func bookDay(now: Date, calendar: Calendar) {
        let today = CourseProgress.day(now, calendar)
        guard lastPracticeDay != today else { return }
        let gap = CourseProgress.daysSince(lastPracticeDay, now: now, calendar: calendar)
        if gap == -1 { return }  // flown west: this day is already booked as tomorrow
        if let gap, gap >= 1 {
            let missed = gap - 1
            if missed == 0 {
                streak += 1
            } else if missed <= streakFreezes {
                streakFreezes -= missed
                streak += 1
                if let last = lastPracticeDay.flatMap({ CourseProgress.date($0, calendar) }) {
                    for k in 1...missed {
                        if let frozen = calendar.date(byAdding: .day, value: k, to: last) {
                            frozenDays.insert(CourseProgress.day(frozen, calendar))
                        }
                    }
                }
            } else {
                streak = 1
            }
        } else {
            streak = 1
        }
        lastPracticeDay = today
        bestStreak = max(bestStreak, streak)
    }

    /// Keeps about a year of days for the streak and the activity chart.
    mutating func pruneDays(now: Date, calendar: Calendar) {
        if days.count > 400 {
            for key in days.keys.sorted().prefix(days.count - 370) { days.removeValue(forKey: key) }
        }
        if frozenDays.count > 120 {
            for key in frozenDays.sorted().prefix(frozenDays.count - 100) { frozenDays.remove(key) }
        }
    }

    // MARK: - Daily goal and quests

    public func today(now: Date, calendar: Calendar = .current) -> DayStats {
        days[CourseProgress.day(now, calendar)] ?? DayStats()
    }

    /// Three quests a day: the daily goal, plus two that change from day to day.
    public func quests(now: Date, calendar: Calendar = .current) -> [Quest] {
        let stats = today(now: now, calendar: calendar)
        let pool: [Quest] = [
            Quest(id: "lessons2", title: "Finish 2 lessons", target: 2, progress: stats.lessons),
            Quest(id: "combo8", title: "Get 8 right in a row", target: 8, progress: stats.bestCombo),
            Quest(id: "good", title: "Score 90% or more in a lesson", target: 1, progress: stats.goodLessons),
            Quest(id: "review", title: "Do a review", target: 1, progress: stats.reviews),
            Quest(id: "speak", title: "Say 3 sentences out loud", target: 3, progress: stats.spoken),
            Quest(id: "new", title: "Learn a new grammar point", target: 1, progress: stats.newPoints),
            Quest(id: "lessons3", title: "Finish 3 lessons", target: 3, progress: stats.lessons),
            Quest(id: "game", title: "Play a mini-game", target: 1, progress: stats.games),
        ]
        let seed = CourseProgress.stableHash(CourseProgress.day(now, calendar))
        let first = pool[seed % pool.count]
        var second = pool[(seed / 7) % pool.count]
        if second.id == first.id || (first.id.hasPrefix("lessons") && second.id.hasPrefix("lessons")) {
            second = pool[(seed % pool.count + 3) % pool.count]
        }
        let goal = Quest(id: "goal", title: "Earn \(dailyGoal) XP", target: dailyGoal, progress: stats.xp)
        return [goal, first, second]
    }

    public func canOpenChest(now: Date, calendar: Calendar = .current) -> Bool {
        !chestsOpened.contains(CourseProgress.day(now, calendar)) && quests(now: now, calendar: calendar).allSatisfy(\.done)
    }

    /// Opens today's chest: bonus XP, and a streak freeze while you hold fewer than two.
    @discardableResult
    public mutating func openChest(now: Date, calendar: Calendar = .current) -> ChestReward? {
        guard canOpenChest(now: now, calendar: calendar) else { return nil }
        let today = CourseProgress.day(now, calendar)
        chestsOpened.insert(today)
        let bonus = 5 + CourseProgress.stableHash(today + "chest") % 11
        xp += bonus
        var stats = days[today] ?? DayStats()
        stats.xp += bonus
        days[today] = stats
        let freeze = streakFreezes < CourseProgress.maxFreezes
        if freeze { streakFreezes += 1 }
        return ChestReward(xp: bonus, freeze: freeze)
    }

    // MARK: - Days

    public static func day(_ date: Date, _ calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// The start of a saved day string ("2026-12-21") in the calendar's time zone.
    public static func date(_ day: String, _ calendar: Calendar) -> Date? {
        let parts = day.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3 else { return nil }
        return calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
    }

    /// Whole days from a saved day string to now, in the calendar's time zone.
    static func daysSince(_ day: String?, now: Date, calendar: Calendar) -> Int? {
        guard let day, let then = date(day, calendar) else { return nil }
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: then), to: calendar.startOfDay(for: now)).day
    }

    /// A hash that stays the same across launches (String.hashValue does not).
    static func stableHash(_ text: String) -> Int {
        var hash: UInt64 = 1_469_598_103_934_665_603
        for byte in text.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 1_099_511_628_211
        }
        return Int(hash % 1_000_003)
    }
}

/// Decodes to nil instead of failing, so one bad entry doesn't take the whole file with it.
struct Attempted<Value: Decodable>: Decodable {
    let value: Value?
    init(from decoder: Decoder) throws { value = try? Value(from: decoder) }
}
