import SwiftUI
import FlekaCore

/// Today's quests and chest, your streak, and the monthly challenge.
struct QuestsView: View {
    @EnvironmentObject var store: ProgressStore
    @State private var chestReward: ChestReward?

    private var progress: CourseProgress { store.progress }

    var body: some View {
        VStack(spacing: 0) {
        TabHeader(title: "Quests")
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                StreakCard(progress: progress)
                DailyQuestsCard(quests: progress.quests(now: .now), canOpen: progress.canOpenChest(now: .now),
                                opened: progress.chestsOpened.contains(CourseProgress.day(.now, .current))) {
                    if let reward = store.openChest() {
                        SoundFX.shared.play(.chest)
                        Haptics.success()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { chestReward = reward }
                    }
                }
                MonthlyCard(challenge: progress.monthlyChallenge(now: .now), badges: progress.monthlyBadges)
            }
            .padding(20)
        }
        }
        .sandBackground()
        .toolbarBackground(Theme.paper, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .overlay {
            if let reward = chestReward {
                ChestOverlay(reward: reward) {
                    withAnimation { chestReward = nil }
                }
                .transition(.opacity)
            }
        }
    }
}

// MARK: - Streak

struct StreakCard: View {
    let progress: CourseProgress

    var body: some View {
        let streak = progress.currentStreak(now: .now)
        let practised = progress.practisedToday(now: .now)
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 14) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 44, weight: .bold))
                    .foregroundStyle(practised ? Theme.terracotta : Theme.stoneDark)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(streak)").font(Theme.display(40, relativeTo: .largeTitle)).foregroundStyle(Theme.ink)
                    Text("day streak").font(Theme.rounded(.subheadline, .bold))
                        .foregroundStyle(Theme.inkSoft)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 6) {
                    Label("Best \(max(progress.bestStreak, streak))", systemImage: "trophy.fill")
                        .foregroundStyle(Theme.sunDark)
                    Label("\(progress.streakFreezes) of \(CourseProgress.maxFreezes)", systemImage: "snowflake")
                        .foregroundStyle(Theme.ice)
                        .accessibilityLabel("\(progress.streakFreezes) of \(CourseProgress.maxFreezes) streak freezes")
                }
                .font(Theme.rounded(.subheadline, .bold))
            }
            WeekStrip(progress: progress)
            Text(message(streak: streak, practised: practised))
                .font(Theme.rounded(.footnote, .semibold))
                .foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .paperCard()
        .accessibilityElement(children: .contain)
    }

    private func message(streak: Int, practised: Bool) -> String {
        if practised { return "Done for today. Freezes from chests cover a day you miss." }
        if streak > 0 { return "Do one lesson or game today to keep your \(streak)-day streak." }
        return "Do one lesson or game a day to build a streak."
    }
}

/// This week, Monday to Sunday: practised days, frozen days, today.
struct WeekStrip: View {
    let progress: CourseProgress

    var body: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let weekday = (calendar.component(.weekday, from: today) + 5) % 7  // Monday = 0
        let monday = calendar.date(byAdding: .day, value: -weekday, to: today) ?? today
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { offset in
                let date = calendar.date(byAdding: .day, value: offset, to: monday) ?? today
                let key = CourseProgress.day(date, calendar)
                let practised = progress.days[key].map { $0.xp > 0 || $0.lessons > 0 || $0.games > 0 } ?? false
                let frozen = progress.frozenDays.contains(key)
                let isToday = calendar.isDate(date, inSameDayAs: today)
                VStack(spacing: 6) {
                    Text(date.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.rounded(.caption, .bold))
                        .foregroundStyle(isToday ? Theme.ink : Theme.inkSoft)
                    ZStack {
                        Circle().fill(practised ? Theme.terracotta : frozen ? Theme.ice.opacity(0.25) : Theme.stone)
                        if isToday && !practised {
                            Circle().stroke(Theme.terracotta, lineWidth: 2.5)
                        }
                        if practised {
                            Image(systemName: "checkmark").font(.system(size: 13, weight: .heavy)).foregroundStyle(.white)
                        } else if frozen {
                            Image(systemName: "snowflake").font(.system(size: 13, weight: .heavy)).foregroundStyle(Theme.ice)
                        }
                    }
                    .frame(width: 30, height: 30)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(date.formatted(.dateTime.weekday(.wide))): \(practised ? "practised" : frozen ? "frozen" : "not practised")")
            }
        }
    }
}

// MARK: - Daily quests

struct DailyQuestsCard: View {
    let quests: [Quest]
    let canOpen: Bool
    let opened: Bool
    let open: () -> Void
    @State private var wiggle = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Daily quests").font(Theme.display(22, relativeTo: .title2)).foregroundStyle(Theme.ink)
                    Text(timeLeft).font(Theme.rounded(.caption, .semibold)).foregroundStyle(Theme.inkSoft)
                }
                Spacer()
                Button(action: open) {
                    Image(systemName: opened ? "gift" : "gift.fill")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(canOpen ? .white : opened ? Theme.lavender : Theme.stoneDark)
                        .frame(width: 60, height: 60)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(canOpen ? Theme.lavenderFill : Theme.stone)
                                .shadow(color: canOpen ? Theme.lavenderFillEdge : .clear, radius: 0, y: 4)
                        )
                        .rotationEffect(.degrees(canOpen && wiggle ? 8 : 0))
                }
                .disabled(!canOpen)
                .accessibilityLabel(canOpen ? "Open today's chest" : opened ? "Chest opened" : "Chest, finish the quests to open")
            }
            ForEach(quests) { quest in
                HStack(spacing: 12) {
                    Image(systemName: quest.done ? "checkmark.circle.fill" : questIcon(quest.id))
                        .font(.title3.weight(.bold))
                        .foregroundStyle(quest.done ? Theme.olive : Theme.sunDark)
                        .frame(width: 28)
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(quest.title).font(Theme.rounded(.subheadline, .bold)).foregroundStyle(Theme.ink)
                            Spacer()
                            Text("\(min(quest.progress, quest.target))/\(quest.target)")
                                .font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.inkSoft)
                        }
                        QuestBar(value: quest.fraction, color: quest.done ? Theme.olive : Theme.sun)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(quest.title): \(min(quest.progress, quest.target)) of \(quest.target)")
            }
            if canOpen {
                Label("All done! Open the chest.", systemImage: "sparkles")
                    .font(Theme.rounded(.footnote, .bold)).foregroundStyle(Theme.lavender)
            } else if opened {
                Label("Chest opened. Come back tomorrow for new quests.", systemImage: "checkmark.seal.fill")
                    .font(Theme.rounded(.footnote, .bold)).foregroundStyle(Theme.olive)
            } else {
                Text("Finish all three to open the chest: XP and a chance of a streak freeze.")
                    .font(Theme.rounded(.footnote, .medium)).foregroundStyle(Theme.inkSoft)
            }
        }
        .paperCard()
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.25).repeatForever(autoreverses: true)) { wiggle = true }
        }
    }

    private var timeLeft: String {
        let calendar = Calendar.current
        guard let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: .now)) else { return "" }
        let hours = Int(midnight.timeIntervalSinceNow / 3600)
        return hours >= 1 ? "\(hours) h left" : "Less than an hour left"
    }

    private func questIcon(_ id: String) -> String {
        switch id {
        case "goal": return "target"
        case "combo8": return "bolt.fill"
        case "speak": return "mic.fill"
        case "review": return "arrow.triangle.2.circlepath"
        case "game": return "gamecontroller.fill"
        case "good": return "sparkles"
        case "new": return "text.book.closed.fill"
        case "lessons2", "lessons3": return "book.fill"
        default: return "circle.dashed"
        }
    }
}

// MARK: - Monthly challenge

struct MonthlyCard: View {
    let challenge: MonthlyChallenge
    let badges: Set<String>

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                MonthBadge(id: challenge.id, earned: challenge.done, size: 64)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(challenge.name) challenge").font(Theme.display(22, relativeTo: .title2)).foregroundStyle(Theme.ink)
                    Text(challenge.done ? "Done! The \(challenge.name) badge is yours."
                         : "Earn \(challenge.target) XP this month to keep the \(challenge.name) badge.")
                        .font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                QuestBar(value: challenge.fraction, color: Theme.lavender, height: 14)
                Text("\(min(challenge.progress, challenge.target)) / \(challenge.target) XP")
                    .font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.inkSoft)
            }
            if !badges.isEmpty {
                Text("Your badges").font(Theme.rounded(.subheadline, .bold)).foregroundStyle(Theme.ink)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(badges.sorted().reversed(), id: \.self) { id in
                            VStack(spacing: 4) {
                                MonthBadge(id: id, earned: true, size: 46)
                                Text(MonthBadge.label(id)).font(Theme.rounded(.caption2, .bold)).foregroundStyle(Theme.inkSoft)
                            }
                        }
                    }
                }
            }
        }
        .paperCard()
    }
}

/// A round badge with the month's initial, like a fridge magnet.
struct MonthBadge: View {
    let id: String
    let earned: Bool
    var size: CGFloat = 56

    static func month(_ id: String) -> Int { Int(id.suffix(2)) ?? 1 }

    static func label(_ id: String) -> String {
        let name = CourseProgress.monthNames[max(0, min(11, month(id) - 1))]
        return "\(name.prefix(3)) \(id.prefix(4))"
    }

    var body: some View {
        let name = CourseProgress.monthNames[max(0, min(11, Self.month(id) - 1))]
        ZStack {
            Circle().fill(earned ? Theme.lavenderFill : Theme.stone)
            Circle().strokeBorder(.white.opacity(earned ? 0.6 : 0.3), lineWidth: 3).padding(4)
            Text(String(name.prefix(1)))
                .font(Theme.display(size * 0.45, relativeTo: .title))
                .foregroundStyle(earned ? .white : Theme.stoneDark)
        }
        .frame(width: size, height: size)
        .accessibilityLabel("\(name) badge\(earned ? "" : ", not earned yet")")
    }
}

// MARK: - Chest

struct ChestOverlay: View {
    let reward: ChestReward
    let done: () -> Void
    @State private var pop = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 18) {
                Mascot(mood: .cheer).frame(height: 150)
                Image(systemName: "gift.fill").font(.system(size: 64)).foregroundStyle(Theme.lavender)
                    .scaleEffect(pop ? 1.15 : 0.6)
                Text("+\(reward.xp) XP").font(Theme.display(40, relativeTo: .largeTitle)).foregroundStyle(Theme.sunDark)
                if reward.freeze {
                    Label("+1 streak freeze", systemImage: "snowflake").font(Theme.rounded(.title3)).foregroundStyle(Theme.ice)
                }
                Button("Continue", action: done)
                    .buttonStyle(ChunkyButtonStyle())
                    .frame(maxWidth: 260)
            }
            .padding(28)
            .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Theme.paper))
            .padding(30)
            ConfettiView()
        }
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.5)) { pop = true }
            AccessibilityNotification.Announcement("Chest opened: \(reward.xp) XP\(reward.freeze ? " and a streak freeze" : "")").post()
        }
    }
}
