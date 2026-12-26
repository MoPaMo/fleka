import Foundation

// MARK: - Player level

/// Your level and sea-faring title, from total XP.
public struct PlayerLevel: Sendable, Equatable {
    public let number: Int
    /// Croatian title, with its English meaning.
    public let title: String
    public let titleEn: String
    /// XP earned inside this level, and the XP this level spans.
    public let progress: Int
    public let span: Int

    public var fraction: Double { span == 0 ? 1 : min(1, Double(progress) / Double(span)) }
    public var toNext: Int { max(0, span - progress) }

    /// Total XP to reach a level: 0, 40, 120, 240, 400, ... (20 × n × (n − 1)). A lesson earns 10 to 20.
    public static func threshold(_ level: Int) -> Int { 20 * level * (level - 1) }

    public static func of(xp: Int) -> PlayerLevel {
        var number = 1
        while xp >= threshold(number + 1) { number += 1 }
        let start = threshold(number)
        let names = title(number)
        return PlayerLevel(number: number, title: names.hr, titleEn: names.en,
                           progress: xp - start, span: threshold(number + 1) - start)
    }

    public static func title(_ level: Int) -> (hr: String, en: String) {
        switch level {
        case ..<5: return ("Turist", "Tourist")
        case 5..<10: return ("Putnik", "Traveller")
        case 10..<15: return ("Mornar", "Sailor")
        case 15..<20: return ("Kormilar", "Helmsman")
        case 20..<30: return ("Kapetan", "Captain")
        default: return ("Admiral", "Admiral")
        }
    }
}

// MARK: - Achievements

/// A badge with three tiers (bronze, silver, gold), earned from your running totals.
public struct Achievement: Sendable, Identifiable {
    public let id: String
    public let title: String
    /// SF Symbol name.
    public let icon: String
    public let tiers: [Int]
    /// "Keep a %d-day streak"
    let template: String
    let metric: @Sendable (CourseProgress) -> Int

    public func describe(_ goal: Int) -> String { String(format: template, goal) }
}

public struct AchievementStatus: Sendable, Identifiable, Equatable {
    public let id: String
    public let title: String
    public let icon: String
    /// 0 = not yet, 1 bronze, 2 silver, 3 gold.
    public let tier: Int
    public let value: Int
    /// The next tier's target; nil once gold.
    public let goal: Int?
    /// What the next tier asks for, or what gold was for.
    public let detail: String

    public var fraction: Double {
        guard let goal, goal > 0 else { return 1 }
        return min(1, Double(value) / Double(goal))
    }
}

public struct AchievementUnlock: Sendable, Identifiable, Equatable {
    public var id: String { "\(achievementID).\(tier)" }
    public let achievementID: String
    public let title: String
    public let icon: String
    public let tier: Int
    public let detail: String

    public init(achievementID: String, title: String, icon: String, tier: Int, detail: String) {
        self.achievementID = achievementID
        self.title = title
        self.icon = icon
        self.tier = tier
        self.detail = detail
    }
}

public enum Achievements {
    public static let all: [Achievement] = [
        Achievement(id: "streak", title: "On a roll", icon: "flame.fill", tiers: [3, 7, 30],
                    template: "Keep a %d-day streak", metric: { $0.bestStreak }),
        Achievement(id: "perfect", title: "Flawless", icon: "sparkles", tiers: [1, 10, 50],
                    template: "Finish %d lessons without a mistake", metric: { $0.counter("perfect") }),
        Achievement(id: "lessons", title: "Busy bee", icon: "book.fill", tiers: [10, 50, 200],
                    template: "Finish %d lessons", metric: { $0.lessonsDone }),
        Achievement(id: "grammar", title: "Grammar nerd", icon: "text.book.closed.fill", tiers: [10, 30, 60],
                    template: "Learn %d grammar points", metric: { $0.introducedPoints.count }),
        Achievement(id: "stamps", title: "Island hopper", icon: "seal.fill", tiers: [1, 5, 15],
                    template: "Collect %d town stamps", metric: { $0.stamps.count }),
        Achievement(id: "speaker", title: "Chatterbox", icon: "mic.fill", tiers: [10, 100, 500],
                    template: "Say %d sentences out loud", metric: { $0.counter("spoken") }),
        Achievement(id: "combo", title: "Hot hand", icon: "bolt.fill", tiers: [10, 20, 40],
                    template: "Get %d right in a row", metric: { $0.counter("bestCombo") }),
        Achievement(id: "speed", title: "Brzo!", icon: "stopwatch.fill", tiers: [10, 20, 30],
                    template: "Score %d in one speed round", metric: { $0.counter("speedBest") }),
        Achievement(id: "sorter", title: "On, ona, ono", icon: "square.stack.3d.up.fill", tiers: [20, 100, 500],
                    template: "Sort %d nouns by gender", metric: { $0.counter("sorted") }),
        Achievement(id: "writer", title: "Pen pal", icon: "pencil.line", tiers: [1, 10, 50],
                    template: "Write %d answers for Fleka to check", metric: { $0.counter("written") }),
        Achievement(id: "fixer", title: "Second chance", icon: "bandage.fill", tiers: [10, 50, 200],
                    template: "Fix %d mistakes", metric: { $0.counter("fixed") }),
        Achievement(id: "memory", title: "Memory keeper", icon: "arrow.triangle.2.circlepath", tiers: [5, 25, 100],
                    template: "Finish %d reviews", metric: { $0.counter("reviews") }),
        Achievement(id: "early", title: "Early bird", icon: "sunrise.fill", tiers: [1, 10, 30],
                    template: "Finish %d lessons before 8 am", metric: { $0.counter("early") }),
        Achievement(id: "night", title: "Night owl", icon: "moon.stars.fill", tiers: [1, 10, 30],
                    template: "Finish %d lessons after 10 pm", metric: { $0.counter("late") }),
        Achievement(id: "xp", title: "Long haul", icon: "star.fill", tiers: [500, 2500, 10000],
                    template: "Earn %d XP", metric: { $0.xp }),
    ]
}

// MARK: - Journey: each chapter is a stop on a trip around Croatia

public struct JourneyStop: Sendable, Equatable {
    public let town: String
    /// SF Symbol name.
    public let icon: String
    public let fact: String
}

public enum Journey {
    /// "Zagreb → Rab": the leg of the trip a unit covers.
    public static func route(chapters numbers: [Int]) -> String {
        guard let first = numbers.min(), let last = numbers.max() else { return "" }
        if first == last { return stop(chapter: first).town }
        return "\(stop(chapter: first).town) → \(stop(chapter: last).town)"
    }

    public static func stop(chapter number: Int) -> JourneyStop {
        if number >= 1 && number <= stops.count { return stops[number - 1] }
        return JourneyStop(town: "Stop \(number)", icon: "mappin.circle.fill", fact: "A new stop on the map.")
    }

    /// In chapter order. The trip starts in the east, so the best-known places are still ahead for anyone who joins at EC 10.
    static let stops: [JourneyStop] = [
        // EC 1–9: Slavonia and the north, on the way to the capital.
        JourneyStop(town: "Ilok", icon: "wineglass.fill", fact: "Croatia's easternmost town, known for its wine."),
        JourneyStop(town: "Vukovar", icon: "drop.fill", fact: "A town on the Danube with a famous water tower."),
        JourneyStop(town: "Vinkovci", icon: "crown.fill", fact: "Two Roman emperors, Valentinian I and Valens, were born here."),
        JourneyStop(town: "Đakovo", icon: "building.columns.fill", fact: "Known for its cathedral and Lipizzaner horses."),
        JourneyStop(town: "Osijek", icon: "building.2.fill", fact: "Its Tvrđa is an 18th-century baroque fortress town."),
        JourneyStop(town: "Požega", icon: "sun.max.fill", fact: "The Romans called its valley Vallis Aurea, the Golden Valley."),
        JourneyStop(town: "Koprivnica", icon: "fork.knife", fact: "Home of Podravka, the company behind Vegeta seasoning."),
        JourneyStop(town: "Čakovec", icon: "leaf.fill", fact: "The main town of Međimurje, between the Mura and Drava rivers."),
        JourneyStop(town: "Krapina", icon: "mountain.2.fill", fact: "Home to one of the richest Neanderthal sites in the world."),
        // EC 10–19: the capital, the lakes, Istria and the northern islands.
        JourneyStop(town: "Zagreb", icon: "tram.fill", fact: "Croatia's capital, known for its blue trams."),
        JourneyStop(town: "Plitvice", icon: "water.waves", fact: "Sixteen lakes linked by waterfalls, a national park."),
        JourneyStop(town: "Rijeka", icon: "ferry.fill", fact: "Croatia's biggest port, famous for its carnival."),
        JourneyStop(town: "Opatija", icon: "figure.walk", fact: "An old seaside resort with a 12 km promenade, the Lungomare."),
        JourneyStop(town: "Motovun", icon: "film.fill", fact: "A hilltop town known for truffles and a film festival."),
        JourneyStop(town: "Rovinj", icon: "paintpalette.fill", fact: "Pastel houses around the hilltop church of St Euphemia."),
        JourneyStop(town: "Pula", icon: "building.columns.fill", fact: "Its Roman amphitheatre is one of the best preserved anywhere."),
        JourneyStop(town: "Cres", icon: "bird.fill", fact: "Home to rare griffon vultures."),
        JourneyStop(town: "Krk", icon: "sailboat.fill", fact: "An island joined to the mainland by a bridge."),
        JourneyStop(town: "Rab", icon: "birthday.cake.fill", fact: "Known for rapska torta, an almond cake."),
        // EC 20–29: Dalmatia, from Zadar to the foot of Mount Biokovo.
        JourneyStop(town: "Zadar", icon: "music.note", fact: "Its Sea Organ plays music with the waves."),
        JourneyStop(town: "Kornati", icon: "circle.hexagongrid.fill", fact: "A maze of about 150 bare islands, islets and rocks."),
        JourneyStop(town: "Šibenik", icon: "building.columns.fill", fact: "St James's Cathedral, a UNESCO site, is built entirely of stone."),
        JourneyStop(town: "Skradin", icon: "water.waves", fact: "The gateway to the waterfalls of the river Krka."),
        JourneyStop(town: "Trogir", icon: "building.2.fill", fact: "A UNESCO old town on a tiny island."),
        JourneyStop(town: "Split", icon: "building.columns.fill", fact: "People still live inside Diocletian's Palace."),
        JourneyStop(town: "Brač", icon: "sun.max.fill", fact: "Zlatni rat beach changes shape with the wind."),
        JourneyStop(town: "Hvar", icon: "leaf.fill", fact: "Lavender fields and some of Croatia's sunniest days."),
        JourneyStop(town: "Vis", icon: "binoculars.fill", fact: "A far-out island, closed to foreign visitors until 1989."),
        JourneyStop(town: "Makarska", icon: "beach.umbrella.fill", fact: "A beach town at the foot of Mount Biokovo."),
        // EC 30–39: the south, and back up the coast by ship.
        JourneyStop(town: "Korčula", icon: "globe.europe.africa.fill", fact: "Said to be the birthplace of Marco Polo."),
        JourneyStop(town: "Lastovo", icon: "moon.stars.fill", fact: "A remote island with some of Europe's darkest skies."),
        JourneyStop(town: "Mljet", icon: "tree.fill", fact: "A green island with two saltwater lakes."),
        JourneyStop(town: "Ston", icon: "cube.fill", fact: "Long stone walls guard its old salt pans."),
        JourneyStop(town: "Dubrovnik", icon: "shield.fill", fact: "You can walk all the way round the old town on its walls."),
        JourneyStop(town: "Cavtat", icon: "ferry.fill", fact: "A harbour town near Dubrovnik, where ancient Epidaurum stood."),
        JourneyStop(town: "Pag", icon: "square.grid.3x3.fill", fact: "Known for its lace, its salt and its sheep's cheese."),
        JourneyStop(town: "Nin", icon: "crown.fill", fact: "One of Croatia's oldest royal towns."),
        JourneyStop(town: "Lošinj", icon: "fish.fill", fact: "Bottlenose dolphins live in the sea around it."),
        JourneyStop(town: "Poreč", icon: "sparkles", fact: "The Euphrasian Basilica, with its golden mosaics, is a UNESCO site."),
        // EC 40 on: inland again.
        JourneyStop(town: "Senj", icon: "shield.fill", fact: "Guarded by the Nehaj fortress."),
        JourneyStop(town: "Ogulin", icon: "book.closed.fill", fact: "The homeland of fairy tales, under Mount Klek."),
        JourneyStop(town: "Karlovac", icon: "drop.fill", fact: "The town of four rivers: Kupa, Korana, Mrežnica and Dobra."),
        JourneyStop(town: "Samobor", icon: "birthday.cake.fill", fact: "Famous for kremšnita, a vanilla cream cake."),
        JourneyStop(town: "Varaždin", icon: "music.note", fact: "A baroque town that hosts the Špancirfest street festival."),
    ]
}

// MARK: - Monthly challenge

public struct MonthlyChallenge: Sendable, Equatable {
    /// "2026-12"
    public let id: String
    /// The month in Croatian, e.g. Prosinac.
    public let name: String
    public let target: Int
    public let progress: Int

    public var done: Bool { progress >= target }
    public var fraction: Double { target == 0 ? 1 : min(1, Double(progress) / Double(target)) }
}

// MARK: - Progress: levels, achievements, stamps, activities

public enum Activity: String, Sendable {
    case speed, sort, writing, reading
}

extension CourseProgress {
    public static let monthNames = ["Siječanj", "Veljača", "Ožujak", "Travanj", "Svibanj", "Lipanj",
                                    "Srpanj", "Kolovoz", "Rujan", "Listopad", "Studeni", "Prosinac"]

    public func counter(_ key: String) -> Int { counters[key] ?? 0 }

    public var playerLevel: PlayerLevel { PlayerLevel.of(xp: xp) }

    public func achievementStatuses() -> [AchievementStatus] {
        Achievements.all.map { achievement in
            let value = achievement.metric(self)
            let tier = achievement.tiers.filter { value >= $0 }.count
            let goal = tier < achievement.tiers.count ? achievement.tiers[tier] : nil
            let detail = achievement.describe(goal ?? achievement.tiers[achievement.tiers.count - 1])
            return AchievementStatus(id: achievement.id, title: achievement.title, icon: achievement.icon,
                                     tier: tier, value: value, goal: goal, detail: detail)
        }
    }

    /// Records tiers you have newly reached and returns them, for the celebration.
    public mutating func claimAchievements() -> [AchievementUnlock] {
        var unlocked: [AchievementUnlock] = []
        for achievement in Achievements.all {
            let tier = achievement.tiers.filter { achievement.metric(self) >= $0 }.count
            guard tier > (achievements[achievement.id] ?? 0) else { continue }
            achievements[achievement.id] = tier
            unlocked.append(AchievementUnlock(achievementID: achievement.id, title: achievement.title,
                                              icon: achievement.icon, tier: tier,
                                              detail: achievement.describe(achievement.tiers[tier - 1])))
        }
        return unlocked
    }

    /// This month's challenge: earn fifteen days' worth of your daily goal.
    public func monthlyChallenge(now: Date, calendar: Calendar = .current) -> MonthlyChallenge {
        let parts = calendar.dateComponents([.year, .month], from: now)
        let id = String(format: "%04d-%02d", parts.year ?? 0, parts.month ?? 1)
        let progress = days.filter { $0.key.hasPrefix(id) }.reduce(0) { $0 + $1.value.xp }
        let name = CourseProgress.monthNames[max(0, min(11, (parts.month ?? 1) - 1))]
        return MonthlyChallenge(id: id, name: name, target: dailyGoal * 15, progress: progress)
    }

    /// Keeps this month's badge once the challenge is done; returns it the first time.
    public mutating func claimMonthlyBadge(now: Date, calendar: Calendar = .current) -> MonthlyChallenge? {
        let challenge = monthlyChallenge(now: now, calendar: calendar)
        guard challenge.done, !monthlyBadges.contains(challenge.id) else { return nil }
        monthlyBadges.insert(challenge.id)
        return challenge
    }

    /// Books a mini-game or a writing task: it counts for your streak and daily goal.
    public mutating func finishActivity(_ activity: Activity, score: Int, xp gained: Int, now: Date,
                                        calendar: Calendar = .current) {
        bookDay(now: now, calendar: calendar)
        xp += gained
        let today = CourseProgress.day(now, calendar)
        var stats = days[today] ?? DayStats()
        stats.xp += gained
        stats.games += 1
        days[today] = stats
        switch activity {
        case .speed:
            counters["speedBest"] = max(counter("speedBest"), score)
            counters["speedRounds", default: 0] += 1
        case .sort:
            counters["sorted", default: 0] += score
            counters["sortBest"] = max(counter("sortBest"), score)
        case .writing:
            counters["written", default: 0] += 1
        case .reading:
            counters["cyrillicRounds", default: 0] += 1
        }
        pruneDays(now: now, calendar: calendar)
    }

    /// For learners who already know some chapters: marks every chapter before `number` as done,
    /// its grammar as taught and its words as met, and stamps its town.
    public mutating func markDone(before number: Int, in chapters: [Chapter], now: Date, calendar: Calendar = .current) {
        for chapter in chapters where chapter.number < number { markDone(chapter, now: now, calendar: calendar) }
    }

    mutating func markDone(_ chapter: Chapter, now: Date, calendar: Calendar = .current) {
        levels[chapter.id] = max(level(chapter.id), LessonPlanner.steps(for: chapter).count)
        introducedPoints.formUnion(chapter.grammarPoints.map(\.id))
        seenWords.formUnion((chapter.words ?? []).map(\.lemma))
        if stamps[chapter.id] == nil { stamps[chapter.id] = CourseProgress.day(now, calendar) }
    }

    /// How well you remember a grammar point right now (0 to 1), or nil if you haven't practised it.
    public func strength(of pointID: String, now: Date, fsrs: FSRS = FSRS()) -> Double? {
        guard let state = memory[pointID] else { return nil }
        let elapsed = max(0, now.timeIntervalSince(state.lastReview) / 86_400)
        return fsrs.retrievability(elapsedDays: elapsed, stability: state.stability)
    }
}
