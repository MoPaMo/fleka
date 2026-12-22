import SwiftUI
import FlekaCore

/// "Level 9 · Mornar" after a lesson or game pushed you over a threshold.
struct LevelUpCard: View {
    let level: PlayerLevel

    var body: some View {
        HStack(spacing: 14) {
            LevelBadge(level: level, size: 58)
            VStack(alignment: .leading, spacing: 2) {
                Text("LEVEL UP!").font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.sunDark)
                Text("Level \(level.number) · \(level.title)").font(Theme.display(22, relativeTo: .title2)).foregroundStyle(Theme.ink)
                Text(level.titleEn).font(Theme.rounded(.subheadline, .semibold)).foregroundStyle(Theme.inkSoft)
            }
            Spacer(minLength: 0)
        }
        .paperCard()
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Theme.sun, lineWidth: 2.5))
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
        VStack(spacing: 10) {
            Text("NEW STAMP").font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.regionColor(chapter.unit))
            StampView(stop: stop, chapter: chapter.number, unit: chapter.unit, date: CourseProgress.day(.now, .current),
                      collected: true, size: 128)
                .scaleEffect(landed ? 1 : 2.2)
                .opacity(landed ? 1 : 0)
                .rotationEffect(.degrees(landed ? 0 : -18))
            Text("You've finished \(stop.town)!").font(Theme.display(24, relativeTo: .title2)).foregroundStyle(Theme.ink)
            Text(stop.fact).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .paperCard(padding: 20)
        .onAppear {
            if reduceMotion {
                landed = true
            } else {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.55).delay(0.5)) { landed = true }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                    Haptics.heavy()
                    SoundFX.shared.play(.chest)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Newly earned achievement tiers.
struct UnlockList: View {
    let unlocks: [AchievementUnlock]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(unlocks.count == 1 ? "Achievement unlocked" : "Achievements unlocked")
                .font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.lavender)
            ForEach(unlocks) { unlock in
                HStack(spacing: 14) {
                    ZStack {
                        Circle().fill(Theme.tierColor(unlock.tier))
                        Image(systemName: unlock.icon).font(.title3.weight(.bold)).foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.3), radius: 0, x: 0, y: 1.5)
                    }
                    .frame(width: 48, height: 48)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(unlock.title) · \(["", "Bronze", "Silver", "Gold"][min(max(unlock.tier, 0), 3)])")
                            .font(Theme.rounded(.headline)).foregroundStyle(Theme.ink)
                        Text(unlock.detail).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                    }
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .paperCard()
    }
}

/// The month's badge, the first time you complete the monthly challenge.
struct MonthlyBadgeCard: View {
    let challenge: MonthlyChallenge

    var body: some View {
        HStack(spacing: 14) {
            MonthBadge(id: challenge.id, earned: true, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text("MONTHLY CHALLENGE DONE").font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.lavender)
                Text("The \(challenge.name) badge is yours").font(Theme.rounded(.headline)).foregroundStyle(Theme.ink)
            }
            Spacer(minLength: 0)
        }
        .paperCard()
        .accessibilityElement(children: .combine)
    }
}

/// What you got wrong, with the right answers, to read through once more.
struct MissedList: View {
    let items: [LessonModel.MissedItem]
    @State private var open = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { open.toggle() }
            } label: {
                HStack {
                    Label("Review \(items.count) mistake\(items.count == 1 ? "" : "s")", systemImage: "bandage.fill")
                        .font(Theme.rounded(.headline)).foregroundStyle(Theme.coral)
                    Spacer()
                    Image(systemName: open ? "chevron.up" : "chevron.down").foregroundStyle(Theme.inkSoft)
                }
            }
            .buttonStyle(.plain)
            if open {
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: 3) {
                        if !item.question.isEmpty {
                            Text(item.question).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                        }
                        Text(item.answer).font(Theme.rounded(.body, .bold)).foregroundStyle(Theme.ink)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    if item.id != items.last?.id { Divider().overlay(Theme.line) }
                }
                Text("They come back in Practice → Mistakes.")
                    .font(Theme.rounded(.footnote, .medium)).foregroundStyle(Theme.inkSoft)
            }
        }
        .paperCard()
    }
}

/// A big number with a label, for finish screens.
struct BigStat: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Text(title).font(Theme.rounded(.caption, .heavy)).foregroundStyle(.white)
            Text(value).font(Theme.display(26, relativeTo: .title2)).foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(RoundedRectangle(cornerRadius: 11, style: .continuous).fill(Theme.paper))
                .padding(3)
        }
        .padding(.top, 6)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(color))
        .accessibilityElement(children: .combine)
    }
}
