import SwiftUI
import FlekaCore

/// Your streak, and today's quests and chest.
struct QuestsView: View {
    @EnvironmentObject var store: ProgressStore
    @State private var chestReward: ChestReward?

    private var progress: CourseProgress { store.progress }

    var body: some View {
        VStack(spacing: 0) {
            TabHeader(title: "Quests")
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    StreakCard(progress: progress)
                    DailyQuests(quests: progress.quests(now: .now), canOpen: progress.canOpenChest(now: .now),
                                opened: progress.chestsOpened.contains(CourseProgress.day(.now, .current))) {
                        if let reward = store.openChest() {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { chestReward = reward }
                        }
                    }
                }
                .padding(20)
            }
            .scrollIndicators(.hidden)
        }
        .background(Theme.bg.ignoresSafeArea())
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
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("\(streak)").font(Theme.heading(44, relativeTo: .largeTitle)).foregroundStyle(practised ? Theme.orangeText : Theme.ink)
                    Text("day streak").font(Theme.font(17, .heavy, relativeTo: .headline)).foregroundStyle(Theme.inkSoft)
                }
                Spacer()
                FlameView(lit: practised).frame(width: 72, height: 72)
            }
            WeekStrip(progress: progress)
            HStack(spacing: 18) {
                Label("Best \(max(progress.bestStreak, streak))", systemImage: "trophy.fill")
                    .foregroundStyle(Theme.goldText)
                Label("\(progress.streakFreezes) of \(CourseProgress.maxFreezes) freezes", systemImage: "snowflake")
                    .foregroundStyle(Theme.ice)
            }
            .font(Theme.font(15, .heavy, relativeTo: .subheadline))
            Text(message(streak: streak, practised: practised))
                .font(Theme.font(15, .medium, relativeTo: .footnote))
                .foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .card(padding: 18)
        .accessibilityElement(children: .contain)
    }

    private func message(streak: Int, practised: Bool) -> String {
        if practised { return "Done for today. A freeze from a chest covers a day you miss." }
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
                        .font(Theme.font(14, .heavy, relativeTo: .caption))
                        .foregroundStyle(isToday ? Theme.ink : Theme.muted)
                    ZStack {
                        Circle().fill(practised ? Theme.orange : frozen ? Theme.ice.opacity(0.3) : Theme.stone)
                        if isToday && !practised {
                            Circle().strokeBorder(Theme.orange, lineWidth: 3)
                        }
                        if practised {
                            Image(systemName: "checkmark").font(.system(size: 14, weight: .black)).foregroundStyle(.white)
                        } else if frozen {
                            Image(systemName: "snowflake").font(.system(size: 14, weight: .heavy)).foregroundStyle(Theme.ice)
                        }
                    }
                    .frame(width: 32, height: 32)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(date.formatted(.dateTime.weekday(.wide))): \(practised ? "practised" : frozen ? "frozen" : "not practised")")
            }
        }
    }
}

// MARK: - Daily quests

struct DailyQuests: View {
    let quests: [Quest]
    let canOpen: Bool
    let opened: Bool
    let open: () -> Void
    @State private var wiggle = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                SectionTitle(text: "Daily quests")
                Label(timeLeft, systemImage: "clock.fill").capsLabel(Theme.goldText, size: 13)
                    .fixedSize()
            }
            VStack(spacing: 0) {
                ForEach(Array(quests.enumerated()), id: \.element.id) { index, quest in
                    QuestRow(quest: quest)
                    if index < quests.count - 1 { Divider().overlay(Theme.line) }
                }
            }
            .card(padding: 4)
            Button(action: open) {
                HStack(spacing: 16) {
                    ChestImage(open: opened)
                        .frame(width: 70, height: 70)
                        .rotationEffect(.degrees(canOpen && wiggle ? 6 : 0))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(opened ? "Chest opened" : canOpen ? "Open your chest!" : "Daily chest")
                            .font(Theme.font(19, .heavy, relativeTo: .headline))
                            .foregroundStyle(canOpen ? Theme.purpleText : Theme.ink)
                        Text(opened ? "New quests tomorrow." : canOpen ? "XP and a chance of a streak freeze." :
                                "Finish all three quests to open it.")
                            .font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    }
                    Spacer(minLength: 0)
                    if canOpen {
                        Image(systemName: "chevron.right").font(.system(size: 16, weight: .heavy)).foregroundStyle(Theme.purpleText)
                    }
                }
                .card(border: canOpen ? Theme.purple : Theme.line)
            }
            .buttonStyle(PressableStyle())
            .disabled(!canOpen)
            .accessibilityLabel(canOpen ? "Open today's chest" : opened ? "Chest opened" : "Daily chest, finish the quests to open it")
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.25).repeatForever(autoreverses: true)) { wiggle = true }
        }
    }

    private var timeLeft: String {
        let calendar = Calendar.current
        guard let midnight = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: .now)) else { return "" }
        let hours = Int(midnight.timeIntervalSinceNow / 3600)
        return hours >= 1 ? "\(hours) hours" : "< 1 hour"
    }
}

// MARK: - Chest

/// The chest rattles, the lid lifts, and it bursts open.
struct ChestOverlay: View {
    let reward: ChestReward
    let done: () -> Void
    @State private var rattle = false
    @State private var ajar = false
    @State private var open = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            Color.black.opacity(0.6).ignoresSafeArea()
            VStack(spacing: 18) {
                ChestImage(open: open, ajar: ajar).frame(width: 150, height: 150)
                    .rotationEffect(.degrees(rattle ? 4 : 0), anchor: .bottom)
                    .scaleEffect(open ? 1.08 : 0.92, anchor: .bottom)
                Group {
                    Text("+\(reward.xp) XP").font(Theme.heading(44, relativeTo: .largeTitle)).foregroundStyle(Theme.goldText)
                    if reward.freeze {
                        HStack(spacing: 8) {
                            Image("Freeze").resizable().scaledToFit().frame(width: 26, height: 26)
                            Text("+1 streak freeze").font(Theme.font(19, .heavy, relativeTo: .title3)).foregroundStyle(Theme.ice)
                        }
                    }
                }
                .opacity(open ? 1 : 0)
                Button("Continue", action: done)
                    .buttonStyle(ChunkyButtonStyle())
                    .frame(maxWidth: 280)
                    .opacity(open ? 1 : 0)
            }
            .padding(28)
            .background(RoundedRectangle(cornerRadius: 24, style: .continuous).fill(Theme.bg))
            .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous).strokeBorder(Theme.line, lineWidth: 2))
            .padding(30)
            if open { ConfettiView() }
        }
        .onAppear {
            if reduceMotion { burst() } else {
                withAnimation(.easeInOut(duration: 0.08).repeatCount(5, autoreverses: true)) { rattle = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    rattle = false
                    ajar = true
                    Haptics.tap()
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) { burst() }
            }
            AccessibilityNotification.Announcement("Chest opened: \(reward.xp) XP\(reward.freeze ? " and a streak freeze" : "")").post()
        }
    }

    private func burst() {
        SoundFX.shared.play(.chest)
        Haptics.success()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.5)) { open = true }
    }
}
