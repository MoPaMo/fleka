import SwiftUI
import FlekaCore

/// An end-of-lesson stat: a coloured card with its label on top and the value in a dark panel.
struct BigStat: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    var text: Color? = nil

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .font(Theme.font(13, .heavy, relativeTo: .caption))
                .textCase(.uppercase)
                .tracking(0.6)
                .foregroundStyle(Theme.onLight)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.vertical, 6)
                .padding(.horizontal, 4)
            HStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 18, weight: .heavy))
                Text(value).font(Theme.heading(22, relativeTo: .title3)).lineLimit(1).minimumScaleFactor(0.6)
            }
            .foregroundStyle(text ?? color)
            .frame(maxWidth: .infinity, minHeight: 62)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.bg))
            .padding([.horizontal, .bottom], 3)
        }
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(color))
        .accessibilityElement(children: .combine)
    }
}

/// A big flame and the streak, with this week underneath.
struct StreakPage: View {
    let streak: Int
    let progress: CourseProgress
    @State private var pop = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 18) {
            Spacer(minLength: 20)
            Image("Flame")
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 160)
                .scaleEffect(pop ? 1 : 0.6)
                .accessibilityHidden(true)
            Text("\(streak)").font(Theme.heading(72, relativeTo: .largeTitle)).foregroundStyle(Theme.orangeText)
            Text("day streak!").font(Theme.heading(28, relativeTo: .title)).foregroundStyle(Theme.ink)
            WeekStrip(progress: progress)
                .card()
            Text("Practise every day to keep it growing. A streak freeze from a chest covers a missed day.")
                .font(Theme.font(17, .medium, relativeTo: .body))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
            Spacer(minLength: 10)
        }
        .onAppear {
            if reduceMotion { pop = true } else {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.5)) { pop = true }
            }
            Haptics.success()
        }
        .accessibilityElement(children: .combine)
    }
}

/// The town stamp slamming onto the passport page.
struct StampReveal: View {
    let chapter: Chapter
    @State private var landed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let stop = Journey.stop(chapter: chapter.number)
        VStack(spacing: 16) {
            Spacer(minLength: 20)
            Text("New stamp").capsLabel(Theme.unitText(chapter.unit), size: 16)
            StampView(stop: stop, chapter: chapter.number, unit: chapter.unit, date: CourseProgress.day(.now, .current),
                      collected: true, size: 190)
                .scaleEffect(landed ? 1 : 2.2)
                .opacity(landed ? 1 : 0)
                .rotationEffect(.degrees(landed ? 0 : -18))
            Text("You've finished \(stop.town)!").font(Theme.heading(28, relativeTo: .title)).foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            Text(stop.fact).font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
            Spacer(minLength: 10)
        }
        .frame(maxWidth: .infinity)
        .onAppear {
            if reduceMotion {
                landed = true
            } else {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.55).delay(0.4)) { landed = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
                    Haptics.heavy()
                    SoundFX.shared.play(.chest)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// A new level, big.
struct LevelUpPage: View {
    let level: PlayerLevel

    var body: some View {
        VStack(spacing: 18) {
            Spacer(minLength: 20)
            LevelBadge(level: level, size: 150)
            Text("Level up!").font(Theme.heading(32, relativeTo: .largeTitle)).foregroundStyle(Theme.goldText)
            Text("Level \(level.number) · \(level.title)").font(Theme.heading(24, relativeTo: .title2)).foregroundStyle(Theme.ink)
            Text(level.titleEn).font(Theme.font(19, .medium, relativeTo: .title3)).foregroundStyle(Theme.inkSoft)
            Spacer(minLength: 10)
        }
        .onAppear { Haptics.celebrate() }
        .accessibilityElement(children: .combine)
    }
}

/// Newly earned achievement tiers.
struct UnlocksPage: View {
    let unlocks: [AchievementUnlock]

    var body: some View {
        VStack(spacing: 18) {
            Spacer(minLength: 20)
            Text(unlocks.count == 1 ? "Achievement unlocked!" : "Achievements unlocked!")
                .font(Theme.heading(30, relativeTo: .title)).foregroundStyle(Theme.purpleText)
                .multilineTextAlignment(.center)
            UnlockList(unlocks: unlocks)
            Spacer(minLength: 10)
        }
        .onAppear { Haptics.success() }
    }
}

/// The quests that moved in this lesson, as thick purple bars.
struct QuestProgressPage: View {
    let quests: [Quest]
    let before: [Quest]
    let chestReady: Bool
    let monthly: MonthlyChallenge?

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Spacer(minLength: 10)
            Text(title).font(Theme.heading(30, relativeTo: .title)).foregroundStyle(Theme.purpleText)
                .frame(maxWidth: .infinity)
            VStack(spacing: 0) {
                ForEach(Array(quests.enumerated()), id: \.element.id) { index, quest in
                    QuestRow(quest: quest, highlight: moved(quest))
                    if index < quests.count - 1 { Divider().overlay(Theme.line) }
                }
            }
            .card(padding: 4)
            if chestReady {
                HStack(spacing: 14) {
                    ChestImage().frame(width: 64, height: 64)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your chest is ready").font(Theme.font(19, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
                        Text("Open it in Quests for XP and maybe a streak freeze.")
                            .font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    }
                }
                .card(border: Theme.purple.opacity(0.7))
            }
            if let monthly { MonthlyBadgeCard(challenge: monthly) }
            Spacer(minLength: 10)
        }
    }

    private var title: String {
        let finished = zip(quests, before).filter { $0.done && !$1.done }.count
        if finished > 1 { return "\(finished) quests done!" }
        return finished == 1 ? "Quest complete!" : "Quest progress"
    }

    private func moved(_ quest: Quest) -> Bool {
        guard let old = before.first(where: { $0.id == quest.id }) else { return false }
        return old.progress != quest.progress
    }
}

/// One quest: title, a thick bar with "1 / 2" in it, and a tick when done.
struct QuestRow: View {
    let quest: Quest
    var highlight = false

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                Text(quest.title)
                    .font(Theme.font(18, .heavy, relativeTo: .headline))
                    .foregroundStyle(quest.done ? Theme.goldText : Theme.ink)
                QuestBar(value: quest.fraction, color: Theme.purple, height: 20,
                         label: "\(min(quest.progress, quest.target)) / \(quest.target)")
            }
            Image(systemName: quest.done ? "checkmark.circle.fill" : "circle")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(quest.done ? Theme.greenText : Theme.stone)
        }
        .padding(14)
        .background(highlight ? Theme.purple.opacity(0.08) : Color.clear)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(quest.title): \(min(quest.progress, quest.target)) of \(quest.target)\(quest.done ? ", done" : "")")
    }
}

/// "Level 9 · Mornar", for the games' result screen.
struct LevelUpCard: View {
    let level: PlayerLevel

    var body: some View {
        HStack(spacing: 14) {
            LevelBadge(level: level, size: 58)
            VStack(alignment: .leading, spacing: 2) {
                Text("Level up!").capsLabel(Theme.goldText)
                Text("Level \(level.number) · \(level.title)").font(Theme.heading(21, relativeTo: .title3)).foregroundStyle(Theme.ink)
                Text(level.titleEn).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
            }
            Spacer(minLength: 0)
        }
        .card(border: Theme.gold)
        .accessibilityElement(children: .combine)
    }
}

/// Newly earned achievement tiers, as rows.
struct UnlockList: View {
    let unlocks: [AchievementUnlock]

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(unlocks.enumerated()), id: \.element.id) { index, unlock in
                HStack(spacing: 14) {
                    ZStack {
                        Circle().fill(Theme.tierColor(unlock.tier)).shadow(color: .black.opacity(0.25), radius: 0, y: 3)
                        Image(systemName: unlock.icon).font(.title2.weight(.bold)).foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.3), radius: 0, x: 0, y: 1.5)
                    }
                    .frame(width: 56, height: 56)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(unlock.title) · \(["", "Bronze", "Silver", "Gold"][min(max(unlock.tier, 0), 3)])")
                            .font(Theme.font(18, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
                        Text(unlock.detail).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    }
                    Spacer(minLength: 0)
                }
                .padding(12)
                .accessibilityElement(children: .combine)
                if index < unlocks.count - 1 { Divider().overlay(Theme.line) }
            }
        }
        .card(padding: 4)
    }
}

/// The month's badge, the first time you complete the monthly challenge.
struct MonthlyBadgeCard: View {
    let challenge: MonthlyChallenge

    var body: some View {
        HStack(spacing: 14) {
            MonthBadge(id: challenge.id, earned: true, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text("Monthly challenge done").capsLabel(Theme.purpleText)
                Text("The \(challenge.name) badge is yours").font(Theme.font(18, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
            }
            Spacer(minLength: 0)
        }
        .card(border: Theme.purple.opacity(0.7))
        .accessibilityElement(children: .combine)
    }
}

/// What you got wrong, with the right answers, for the games' result screen.
struct MissedList: View {
    let items: [LessonModel.MissedItem]
    @State private var open = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { open.toggle() }
            } label: {
                HStack {
                    Text("Review \(items.count) mistake\(items.count == 1 ? "" : "s")").capsLabel(Theme.redText, size: 15)
                    Spacer()
                    Image(systemName: open ? "chevron.up" : "chevron.down").foregroundStyle(Theme.inkSoft)
                }
            }
            .buttonStyle(.plain)
            if open {
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: 3) {
                        if !item.question.isEmpty {
                            Text(item.question).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                        }
                        Text(item.answer).font(Theme.font(17, .bold, relativeTo: .body)).foregroundStyle(Theme.ink)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    if item.id != items.last?.id { Divider().overlay(Theme.line) }
                }
            }
        }
        .card()
    }
}
