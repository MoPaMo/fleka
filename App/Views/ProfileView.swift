import SwiftUI
import Charts
import FlekaCore

/// Me: your level, stats, activity, passport of town stamps and achievements.
struct ProfileView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @State private var showSettings = ProcessInfo.processInfo.arguments.contains("-showSettings")
    @State private var shownAchievement: AchievementStatus?
    @State private var shownTown: Chapter?

    private var progress: CourseProgress { store.progress }

    var body: some View {
        ScrollViewReader { proxy in
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    DisplayTitle(text: "Me")
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .foregroundStyle(Theme.inkSoft)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel("Settings")
                }
                levelCard
                statsGrid
                ActivityCard(progress: progress)
                passport.id("passport")
                achievements
            }
            .padding(20)
        }
        .onAppear {
            // CI screenshots: -scrollMe shows the passport and achievements.
            if ProcessInfo.processInfo.arguments.contains("-scrollMe") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { proxy.scrollTo("passport", anchor: .top) }
            }
        }
        }
        .sandStatusBar()
        .sandBackground()
        .toolbarBackground(Theme.paper, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(item: $shownAchievement) { status in
            AchievementSheet(status: status).presentationDetents([.medium])
        }
        .sheet(item: $shownTown) { chapter in
            TownSheet(chapter: chapter, date: progress.stamps[chapter.id], replay: nil)
                .presentationDetents([.medium])
        }
    }

    // MARK: - Level

    private var levelCard: some View {
        let level = progress.playerLevel
        return HStack(spacing: 16) {
            ZStack(alignment: .bottomTrailing) {
                Mascot(mood: .happy).frame(width: 86, height: 86)
                LevelBadge(level: level, size: 40).offset(x: 6, y: 6)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("LEVEL \(level.number)").font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.sea)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(level.title).font(Theme.display(28)).foregroundStyle(Theme.ink)
                    Text(level.titleEn).font(Theme.rounded(.subheadline, .semibold)).foregroundStyle(Theme.inkSoft)
                }
                QuestBar(value: level.fraction, color: Theme.sun, height: 10)
                Text("\(level.toNext) XP to level \(level.number + 1)")
                    .font(Theme.rounded(.caption, .bold)).foregroundStyle(Theme.inkSoft)
            }
        }
        .paperCard()
        .accessibilityElement(children: .combine)
    }

    // MARK: - Stats

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            StatTile(icon: "star.fill", value: "\(progress.xp)", label: "Total XP", color: Theme.sunDark)
            StatTile(icon: "flame.fill", value: "\(max(progress.bestStreak, progress.currentStreak(now: .now)))",
                     label: "Best streak", color: Theme.terracotta)
            StatTile(icon: "book.fill", value: "\(progress.lessonsDone)", label: "Lessons", color: Theme.sea)
            StatTile(icon: "text.book.closed.fill", value: "\(progress.introducedPoints.count)", label: "Grammar points",
                     color: Theme.lavender)
            StatTile(icon: "character.bubble.fill", value: "\(progress.seenWords.count)", label: "Words met", color: Theme.olive)
            StatTile(icon: "seal.fill", value: "\(progress.stamps.count)", label: "Town stamps", color: Theme.coral)
        }
    }

    // MARK: - Passport

    private var passport: some View {
        let chapters = content.chapters
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Passport").font(Theme.display(22, relativeTo: .title2)).foregroundStyle(Theme.ink)
                Spacer()
                Text("\(progress.stamps.count) of \(chapters.count) stamps")
                    .font(Theme.rounded(.subheadline, .bold)).foregroundStyle(Theme.inkSoft)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 14) {
                ForEach(chapters) { chapter in
                    Button {
                        shownTown = chapter
                    } label: {
                        StampView(stop: Journey.stop(chapter: chapter.number), chapter: chapter.number, unit: chapter.unit,
                                  date: progress.stamps[chapter.id], collected: progress.stamps[chapter.id] != nil, size: 92)
                    }
                    .buttonStyle(PressableStyle())
                }
            }
            .padding(.vertical, 6)
        }
        .paperCard()
    }

    // MARK: - Achievements

    private var achievements: some View {
        let statuses = progress.achievementStatuses()
        let earned = statuses.reduce(0) { $0 + $1.tier }
        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Achievements").font(Theme.display(22, relativeTo: .title2)).foregroundStyle(Theme.ink)
                Spacer()
                Text("\(earned) of \(statuses.count * 3)").font(Theme.rounded(.subheadline, .bold)).foregroundStyle(Theme.inkSoft)
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 18) {
                ForEach(statuses) { status in
                    Button { shownAchievement = status } label: {
                        VStack(spacing: 6) {
                            MedalView(status: status, size: 62)
                            Text(status.title)
                                .font(Theme.rounded(.caption, .bold))
                                .foregroundStyle(status.tier > 0 ? Theme.ink : Theme.inkSoft)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                    }
                    .buttonStyle(PressableStyle())
                }
            }
            .padding(.vertical, 6)
        }
        .paperCard()
    }
}

// MARK: - Activity: XP over the last two weeks and a five-week calendar

struct ActivityCard: View {
    let progress: CourseProgress

    private struct DayXP: Identifiable {
        let id: String
        let date: Date
        let xp: Int
    }

    private var lastTwoWeeks: [DayXP] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return (0..<14).reversed().compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let key = CourseProgress.day(date, calendar)
            return DayXP(id: key, date: date, xp: progress.days[key]?.xp ?? 0)
        }
    }

    var body: some View {
        let days = lastTwoWeeks
        let total = days.reduce(0) { $0 + $1.xp }
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Activity").font(Theme.display(22, relativeTo: .title2)).foregroundStyle(Theme.ink)
                Spacer()
                Text("\(total) XP in 14 days").font(Theme.rounded(.subheadline, .bold)).foregroundStyle(Theme.inkSoft)
            }
            Chart {
                ForEach(days) { day in
                    BarMark(x: .value("Day", day.date, unit: .day), y: .value("XP", day.xp))
                        .foregroundStyle(day.xp >= progress.dailyGoal ? Theme.terracotta : Theme.sun)
                        .cornerRadius(4)
                }
                RuleMark(y: .value("Goal", progress.dailyGoal))
                    .foregroundStyle(Theme.inkSoft.opacity(0.5))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [3, 4]))
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 2)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow))
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine().foregroundStyle(Theme.line)
                    AxisValueLabel()
                }
            }
            .frame(height: 150)
            .accessibilityLabel("XP per day for the last 14 days, \(total) in total")
            CalendarGrid(progress: progress)
        }
        .paperCard()
    }
}

/// Five weeks of days: practised (terracotta), frozen (ice), missed (stone).
struct CalendarGrid: View {
    let progress: CourseProgress

    var body: some View {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let weekday = (calendar.component(.weekday, from: today) + 5) % 7
        let start = calendar.date(byAdding: .day, value: -(weekday + 28), to: today) ?? today
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                ForEach(0..<7, id: \.self) { column in
                    let date = calendar.date(byAdding: .day, value: column, to: start) ?? today
                    Text(date.formatted(.dateTime.weekday(.narrow)))
                        .font(Theme.rounded(.caption2, .bold)).foregroundStyle(Theme.inkSoft)
                        .frame(maxWidth: .infinity)
                }
            }
            ForEach(0..<5, id: \.self) { week in
                HStack(spacing: 5) {
                    ForEach(0..<7, id: \.self) { column in
                        let date = calendar.date(byAdding: .day, value: week * 7 + column, to: start) ?? today
                        let key = CourseProgress.day(date, calendar)
                        let xp = progress.days[key]?.xp ?? 0
                        let games = progress.days[key]?.games ?? 0
                        let frozen = progress.frozenDays.contains(key)
                        let future = date > today
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(cellColor(xp: xp, games: games, frozen: frozen, future: future))
                            .overlay {
                                if calendar.isDate(date, inSameDayAs: today) {
                                    RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(Theme.ink, lineWidth: 1.5)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
            HStack(spacing: 14) {
                legend(Theme.terracotta, "Goal met")
                legend(Theme.terracotta.opacity(0.55), "Practised")
                legend(Theme.ice.opacity(0.5), "Frozen")
            }
            .padding(.top, 4)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Calendar of the last five weeks")
    }

    private func cellColor(xp: Int, games: Int, frozen: Bool, future: Bool) -> Color {
        if future { return .clear }
        if xp >= progress.dailyGoal { return Theme.terracotta }
        if xp > 0 || games > 0 { return Theme.terracotta.opacity(0.55) }
        if frozen { return Theme.ice.opacity(0.5) }
        return Theme.stone
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 12, height: 12)
            Text(text).font(Theme.rounded(.caption2, .semibold)).foregroundStyle(Theme.inkSoft)
        }
    }
}

// MARK: - Achievement detail

struct AchievementSheet: View {
    let status: AchievementStatus
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 14) {
            MedalView(status: status, size: 110).padding(.top, 28)
            Text(status.title).font(Theme.display(30)).foregroundStyle(Theme.ink)
            Text(["Not earned yet", "Bronze", "Silver", "Gold"][min(max(status.tier, 0), 3)])
                .font(Theme.rounded(.subheadline, .heavy))
                .foregroundStyle(status.tier > 0 ? Theme.tierColor(status.tier) : Theme.inkSoft)
            Text(status.goal == nil ? "You've earned gold: \(status.detail.lowercased())." : "Next: \(status.detail.lowercased()).")
                .font(Theme.rounded(.body, .medium))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            if let goal = status.goal {
                VStack(spacing: 6) {
                    QuestBar(value: status.fraction, color: Theme.tierColor(status.tier + 1), height: 12)
                    Text("\(min(status.value, goal)) / \(goal)").font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.inkSoft)
                }
                .padding(.horizontal, 40)
            }
            Spacer(minLength: 0)
            Button("Close") { dismiss() }
                .buttonStyle(ChunkyButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity)
        .background(Theme.sand.ignoresSafeArea())
    }
}
