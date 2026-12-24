import SwiftUI
import Charts
import FlekaCore

/// Me: your level, statistics, activity, passport of town stamps and achievements.
struct ProfileView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @State private var showSettings = ProcessInfo.processInfo.arguments.contains("-showSettings")
    @State private var shownAchievement: AchievementStatus?
    @State private var shownTown: Chapter?
    @State private var showAllAchievements = false

    private var progress: CourseProgress { store.progress }

    var body: some View {
        VStack(spacing: 0) {
            TabHeader(title: "Me") {
                Button { showSettings = true } label: {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Theme.inkSoft)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Settings")
            }
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 26) {
                        header
                        if !store.isDemo && (Backup.problem != nil || (Backup.folder == nil && progress.lessonsDone >= 10)) {
                            BackupCard(problem: Backup.problem) { showSettings = true }
                        }
                        MemoryCard(progress: progress)
                        VStack(alignment: .leading, spacing: 14) {
                            SectionTitle(text: "Statistics")
                            statsGrid
                        }
                        ActivityCard(progress: progress)
                        passport.id("passport")
                        achievements
                    }
                    .padding(20)
                }
                .scrollIndicators(.hidden)
                .onAppear {
                    // CI screenshots: -scrollMe shows the passport and achievements.
                    if ProcessInfo.processInfo.arguments.contains("-scrollMe") {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { proxy.scrollTo("passport", anchor: .top) }
                    }
                }
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(item: $shownAchievement) { status in
            AchievementSheet(status: status).presentationDetents([.medium])
        }
        .sheet(item: $shownTown) { chapter in
            TownSheet(chapter: chapter, date: progress.stamps[chapter.id], replay: nil)
                .presentationDetents([.medium])
        }
        .sheet(isPresented: $showAllAchievements) {
            AllAchievementsView(statuses: progress.achievementStatuses()) { status in
                showAllAchievements = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { shownAchievement = status }
            }
        }
    }

    // MARK: - Header

    private var joined: String? {
        guard let first = progress.days.keys.sorted().first, let date = CourseProgress.date(first, .current) else { return nil }
        return "Joined \(date.formatted(.dateTime.month(.wide).year()))"
    }

    private var header: some View {
        let level = progress.playerLevel
        return VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 18) {
                Image("TabMe")
                    .resizable()
                    .scaledToFit()
                    .padding(12)
                    .frame(width: 104, height: 104)
                    .background(Circle().fill(Theme.blueTint))
                    .overlay(Circle().strokeBorder(Theme.line, lineWidth: 2))
                    .overlay(alignment: .bottomTrailing) { LevelBadge(level: level, size: 42).offset(x: 4, y: 4) }
                VStack(alignment: .leading, spacing: 4) {
                    Text(level.title).font(Theme.heading(28, relativeTo: .title)).foregroundStyle(Theme.ink)
                    Text("Level \(level.number) · \(level.titleEn)").font(Theme.font(16, .bold, relativeTo: .subheadline))
                        .foregroundStyle(Theme.inkSoft)
                    if let joined {
                        Text(joined).font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.muted)
                    }
                    HStack(spacing: 6) {
                        Image("FlagHR").resizable().scaledToFit().frame(width: 26, height: 26)
                        Text("Croatian").font(Theme.font(15, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    }
                    .padding(.top, 2)
                }
            }
            VStack(alignment: .leading, spacing: 6) {
                QuestBar(value: level.fraction, color: Theme.gold, height: 16)
                Text("\(level.toNext) XP to level \(level.number + 1)").capsLabel(Theme.goldText, size: 13)
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Statistics

    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            StatTile(icon: "flame.fill", value: "\(max(progress.bestStreak, progress.currentStreak(now: .now)))",
                     label: "Best streak", color: Theme.orangeText)
            StatTile(icon: "bolt.fill", value: "\(progress.xp)", label: "Total XP", color: Theme.goldText)
            StatTile(icon: "book.fill", value: "\(progress.lessonsDone)", label: "Lessons", color: Theme.blueText)
            StatTile(icon: "text.book.closed.fill", value: "\(progress.introducedPoints.count)", label: "Grammar points",
                     color: Theme.purpleText)
            StatTile(icon: "character.bubble.fill", value: "\(progress.seenWords.count)", label: "Words met", color: Theme.greenText)
            StatTile(icon: "seal.fill", value: "\(progress.stamps.count)", label: "Town stamps", color: Theme.redText)
        }
    }

    // MARK: - Passport

    private var passport: some View {
        let chapters = content.chapters
        return VStack(alignment: .leading, spacing: 14) {
            SectionTitle(text: "Passport", trailing: "\(progress.stamps.count) of \(chapters.count)")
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
            .padding(.vertical, 8)
            .card(padding: 10)
        }
    }

    // MARK: - Achievements

    private var achievements: some View {
        let statuses = progress.achievementStatuses()
        // The ones closest to their next tier come first; finished ones last.
        let shown = statuses.sorted { rank($0) > rank($1) }.prefix(4)
        return VStack(alignment: .leading, spacing: 14) {
            SectionTitle(text: "Achievements", trailing: "\(statuses.reduce(0) { $0 + $1.tier }) of \(statuses.count * 3)")
            VStack(spacing: 0) {
                ForEach(Array(shown.enumerated()), id: \.element.id) { index, status in
                    Button { shownAchievement = status } label: { AchievementRow(status: status) }
                        .buttonStyle(.plain)
                    if index < shown.count - 1 { Divider().overlay(Theme.line) }
                }
            }
            .card(padding: 2)
            Button("View all") { showAllAchievements = true }
                .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
        }
    }

    private func rank(_ status: AchievementStatus) -> Double {
        status.goal == nil ? -1 : status.fraction
    }
}

/// What lasts, apart from all the counting: how many rules you still knew when they came up again after a week or more.
struct MemoryCard: View {
    let progress: CourseProgress

    var body: some View {
        let lasting = progress.lasting(now: .now)
        let share = lasting.of == 0 ? 0 : Double(lasting.knew) / Double(lasting.of)
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(text: "What stays")
            VStack(alignment: .leading, spacing: 10) {
                // With only a few, one mistake would turn the figure upside down.
                if lasting.of >= 10 {
                    Text("\(Int((share * 100).rounded()))%").font(Theme.heading(34, relativeTo: .largeTitle)).foregroundStyle(Theme.purpleText)
                    QuestBar(value: share, color: Theme.purple, height: 14)
                    Text("You still knew \(lasting.knew) of \(lasting.of) rules that came up again after a week or more.")
                } else {
                    Text("When a rule comes up again after a week or more, Fleka notes whether you still know it. After ten, you'll see here how much stays.")
                }
            }
            .font(Theme.font(16, .medium, relativeTo: .subheadline))
            .foregroundStyle(Theme.ink)
            .fixedSize(horizontal: false, vertical: true)
            .card()
            .accessibilityElement(children: .combine)
        }
    }
}

/// Shown until there is a backup, since a reinstall would take everything with it, and when the last one didn't work.
struct BackupCard: View {
    let problem: String?
    let open: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label(problem == nil ? "Your progress is only on this iPhone" : "The last backup didn't work", systemImage: "externaldrive.badge.exclamationmark")
                .font(Theme.font(17, .heavy, relativeTo: .headline)).foregroundStyle(Theme.orangeText)
            Text(problem ?? "If Fleka has to be reinstalled, it's gone. Pick a folder once, and there's a copy after every lesson.")
                .font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button(problem == nil ? "Set up the backup" : "Open the settings", action: open)
                .buttonStyle(OutlineButtonStyle(text: Theme.orangeText))
        }
        .card(border: Theme.orange.opacity(0.6))
    }
}

/// An achievement as a row: medal, title, what's next and a bar.
struct AchievementRow: View {
    let status: AchievementStatus

    var body: some View {
        HStack(spacing: 16) {
            MedalView(status: status, size: 60, pips: false)
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(status.title).font(Theme.font(18, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
                    Spacer()
                    if let goal = status.goal {
                        Text("\(min(status.value, goal))/\(goal)").font(Theme.font(14, .bold, relativeTo: .caption))
                            .foregroundStyle(Theme.inkSoft).monospacedDigit()
                    } else {
                        Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.goldText)
                    }
                }
                QuestBar(value: status.goal == nil ? 1 : status.fraction, color: Theme.gold, height: 12)
                Text(status.detail).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    .lineLimit(2)
            }
        }
        .padding(14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// Every achievement, as rows.
struct AllAchievementsView: View {
    let statuses: [AchievementStatus]
    let open: (AchievementStatus) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(statuses.enumerated()), id: \.element.id) { index, status in
                        Button { open(status) } label: { AchievementRow(status: status) }
                            .buttonStyle(.plain)
                        if index < statuses.count - 1 { Divider().overlay(Theme.line) }
                    }
                }
                .card(padding: 2)
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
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
        VStack(alignment: .leading, spacing: 14) {
            SectionTitle(text: "Activity", trailing: "\(total) XP in 14 days")
            VStack(alignment: .leading, spacing: 16) {
                Chart {
                    ForEach(days) { day in
                        BarMark(x: .value("Day", day.date, unit: .day), y: .value("XP", day.xp))
                            .foregroundStyle(day.xp >= progress.dailyGoal ? Theme.orange : Theme.gold)
                            .cornerRadius(5)
                    }
                    RuleMark(y: .value("Goal", progress.dailyGoal))
                        .foregroundStyle(Theme.inkSoft.opacity(0.6))
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [3, 4]))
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
            .card()
        }
    }
}

/// Five weeks of days: practised (orange), frozen (ice), missed (grey).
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
                        .font(Theme.font(12, .heavy, relativeTo: .caption2)).foregroundStyle(Theme.muted)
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
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(cellColor(xp: xp, games: games, frozen: frozen, future: future))
                            .overlay {
                                if calendar.isDate(date, inSameDayAs: today) {
                                    RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(Theme.ink, lineWidth: 2)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .aspectRatio(1, contentMode: .fit)
                    }
                }
            }
            HStack(spacing: 14) {
                legend(Theme.orange, "Goal met")
                legend(Theme.orange.opacity(0.5), "Practised")
                legend(Theme.ice.opacity(0.5), "Frozen")
            }
            .padding(.top, 4)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Calendar of the last five weeks")
    }

    private func cellColor(xp: Int, games: Int, frozen: Bool, future: Bool) -> Color {
        if future { return .clear }
        if xp >= progress.dailyGoal { return Theme.orange }
        if xp > 0 || games > 0 { return Theme.orange.opacity(0.5) }
        if frozen { return Theme.ice.opacity(0.5) }
        return Theme.stone
    }

    private func legend(_ color: Color, _ text: String) -> some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 12, height: 12)
            Text(text).font(Theme.font(12, .bold, relativeTo: .caption2)).foregroundStyle(Theme.inkSoft)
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
            Text(status.title).font(Theme.heading(28, relativeTo: .title)).foregroundStyle(Theme.ink)
            Text(["Not earned yet", "Bronze", "Silver", "Gold"][min(max(status.tier, 0), 3)])
                .capsLabel(status.tier > 0 ? Theme.tierColor(status.tier) : Theme.muted, size: 14)
            Text(status.goal == nil ? "You've earned gold: \(status.detail.lowercased())." : "Next: \(status.detail.lowercased()).")
                .font(Theme.font(17, .medium, relativeTo: .body))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            if let goal = status.goal {
                QuestBar(value: status.fraction, color: Theme.gold, height: 18, label: "\(min(status.value, goal)) / \(goal)")
                    .padding(.horizontal, 40)
            }
            Spacer(minLength: 0)
            Button("Close") { dismiss() }
                .buttonStyle(ChunkyButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity)
        .background(Theme.bg.ignoresSafeArea())
    }
}
