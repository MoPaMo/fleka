import SwiftUI
import FlekaCore

/// The path: a node per lesson step, grouped by unit and chapter, with quests and practice on top.
struct HomeView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @State private var activePlan: LessonPlan?
    @State private var selectedNode: String?
    @State private var tipChapter: Chapter?
    @State private var showSettings = false
    @State private var showGuidebook = false
    @State private var chestReward: ChestReward?
    @State private var shownPoint: GrammarPoint?
    @State private var shownPointChapter: Chapter?

    private var progress: CourseProgress { store.progress }
    private var chapters: [Chapter] { content.chapters }

    private struct UnitGroup: Identifiable {
        let id: Int
        let name: String
        let chapters: [Chapter]
    }

    private var units: [UnitGroup] {
        var order: [Int] = []
        var byUnit: [Int: [Chapter]] = [:]
        for chapter in chapters {
            if byUnit[chapter.unit] == nil { order.append(chapter.unit) }
            byUnit[chapter.unit, default: []].append(chapter)
        }
        return order.map { unit in
            let list = byUnit[unit] ?? []
            return UnitGroup(id: unit, name: list.first?.unitName ?? "Unit \(unit)", chapters: list)
        }
    }

    /// The step to do next: the first open chapter that isn't finished.
    private var currentNode: String? {
        for chapter in chapters where progress.isUnlocked(chapter, in: chapters) && !progress.isDone(chapter) {
            return "\(chapter.id)-\(progress.level(chapter.id))"
        }
        return nil
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
                .padding(.horizontal, 20)
                .padding(.bottom, 10)
                .background(Color(.systemBackground))
                .overlay(alignment: .bottom) { Rectangle().fill(Theme.line.opacity(0.6)).frame(height: 1) }
            path
        }
        .overlay {
            if let reward = chestReward {
                ChestOverlay(reward: reward) {
                    withAnimation { chestReward = nil }
                }
                .transition(.opacity)
            }
        }
        .fullScreenCover(item: $activePlan) { plan in
            LessonView(plan: plan, vocabulary: content.vocabulary, progress: progress)
        }
        .sheet(item: $tipChapter) { chapter in
            if let tip = chapter.tip { TipView(tip: tip, chapter: chapter) }
        }
        .sheet(isPresented: $showSettings) { SettingsView() }
        .sheet(isPresented: $showGuidebook) { GuidebookView(chapters: chapters) }
        .sheet(item: $shownPoint) { point in
            TeachView(point: point, sentence: { shownPointChapter?.sentence($0) }, isReview: true) { shownPoint = nil }
        }
        .onAppear {
            // CI screenshots: -screenshotLesson opens a step (default: chapter 3, step 1).
            let arguments = ProcessInfo.processInfo.arguments
            func number(after flag: String) -> Int? {
                guard let i = arguments.firstIndex(of: flag), i + 1 < arguments.count else { return nil }
                return Int(arguments[i + 1])
            }
            // -screenshotTeach <point id> opens that point's teaching cards.
            if let i = arguments.firstIndex(of: "-screenshotTeach"), i + 1 < arguments.count {
                for chapter in chapters {
                    if let point = chapter.grammarPoints.first(where: { $0.id == arguments[i + 1] }) {
                        shownPointChapter = chapter
                        shownPoint = point
                    }
                }
            }
            let wanted = number(after: "-screenshotChapter") ?? 3
            if arguments.contains("-screenshotLesson"), let chapter = chapters.first(where: { $0.number == wanted }) {
                activePlan = .lesson(chapter, step: number(after: "-screenshotStep") ?? 0, progress: progress,
                                     vocabulary: content.vocabulary, seed: 1)
            }
        }
    }

    private var path: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 18) {
                    QuestsCard(quests: progress.quests(now: .now), canOpen: progress.canOpenChest(now: .now),
                               opened: progress.chestsOpened.contains(CourseProgress.day(.now, .current))) {
                        if let reward = store.openChest() {
                            SoundFX.shared.play(.chest)
                            Haptics.success()
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) { chestReward = reward }
                        }
                    }
                    practiceRow
                    ForEach(units) { unit in
                        UnitHeader(number: unit.id, name: unit.name) { showGuidebook = true }
                            .padding(.top, 8)
                        ForEach(unit.chapters) { chapter in
                            chapterSection(chapter)
                        }
                    }
                    if let error = content.loadError {
                        Text(error).font(.footnote).foregroundStyle(Theme.red)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
            .onAppear {
                // -noScroll keeps the quests in view for CI screenshots.
                guard !ProcessInfo.processInfo.arguments.contains("-noScroll") else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    if let node = currentNode { proxy.scrollTo(node, anchor: .center) }
                }
            }
        }
    }

    // MARK: - Top

    private var topBar: some View {
        let today = progress.today(now: .now)
        let streak = progress.currentStreak(now: .now)
        let practised = progress.practisedToday(now: .now)
        return HStack(spacing: 16) {
            Label("\(streak)", systemImage: "flame.fill")
                .foregroundStyle(practised ? Theme.flame : Theme.muted)
            HStack(spacing: 6) {
                ProgressRing(value: Double(today.xp) / Double(max(1, progress.dailyGoal)), color: Theme.flame, lineWidth: 5)
                    .frame(width: 26, height: 26)
                Text("\(min(today.xp, progress.dailyGoal))/\(progress.dailyGoal)")
            }
            .foregroundStyle(Theme.flame)
            if progress.streakFreezes > 0 {
                Label("\(progress.streakFreezes)", systemImage: "snowflake").foregroundStyle(Theme.ice)
            }
            Spacer()
            Label("\(progress.xp)", systemImage: "star.fill").foregroundStyle(Theme.sun)
            Button { showSettings = true } label: {
                Image(systemName: "gearshape.fill").foregroundStyle(Theme.muted)
            }
            .accessibilityLabel("Settings")
        }
        .font(Theme.rounded(.headline))
        .padding(.top, 6)
    }

    private var practiceRow: some View {
        let due = LessonPlanner.duePoints(chapters: chapters, memory: progress.memory, now: .now).count
        let mistakes = progress.mistakes.count
        return HStack(spacing: 12) {
            PracticeTile(title: "Review", subtitle: due == 0 ? "All caught up" : "\(due) due", icon: "arrow.triangle.2.circlepath",
                         color: Theme.sea, enabled: due > 0) {
                activePlan = LessonPlan.review(chapters, progress: progress, vocabulary: content.vocabulary)
            }
            PracticeTile(title: "Mistakes", subtitle: mistakes == 0 ? "None to fix" : "\(mistakes) to fix", icon: "bandage.fill",
                         color: Theme.red, enabled: mistakes > 0) {
                activePlan = LessonPlan.mistakes(chapters, progress: progress)
            }
        }
    }

    // MARK: - Path

    @ViewBuilder private func chapterSection(_ chapter: Chapter) -> some View {
        let steps = LessonPlanner.steps(for: chapter)
        let level = progress.level(chapter.id)
        let unlocked = progress.isUnlocked(chapter, in: chapters)
        Button { tipChapter = chapter } label: {
            HStack(spacing: 10) {
                Rectangle().fill(Theme.line).frame(height: 2)
                Text(String(format: "EC %d · %@", chapter.number, chapter.title))
                    .font(Theme.rounded(.subheadline, .bold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .layoutPriority(1)
                Image(systemName: "book.closed.fill").font(.caption).foregroundStyle(.secondary)
                Rectangle().fill(Theme.line).frame(height: 2)
            }
        }
        .buttonStyle(.plain)
        .padding(.top, 10)
        ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
            let id = "\(chapter.id)-\(index)"
            let state = nodeState(index: index, level: level, unlocked: unlocked, id: id)
            VStack(spacing: 10) {
                StepNode(step: step, round: roundNumber(step), state: state, isCurrent: id == currentNode)
                    .onTapGesture {
                        SoundFX.shared.play(.tap)
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedNode = selectedNode == id ? nil : id
                        }
                    }
                if selectedNode == id {
                    StepCard(step: step, chapter: chapter, index: index, count: steps.count, state: state) {
                        selectedNode = nil
                        activePlan = .lesson(chapter, step: index, progress: progress, vocabulary: content.vocabulary)
                    }
                    .transition(.scale(scale: 0.9, anchor: .top).combined(with: .opacity))
                }
            }
            .offset(x: selectedNode == id ? 0 : Self.zigzag(index))
            .id(id)
        }
    }

    private func roundNumber(_ step: Step) -> Int {
        if case let .practice(round) = step { return round }
        return 0
    }

    private func nodeState(index: Int, level: Int, unlocked: Bool, id: String) -> StepNode.Status {
        if index < level { return .done }
        if unlocked && index == level { return .open }
        return .locked
    }

    static func zigzag(_ index: Int) -> CGFloat {
        [0, 46, 70, 46, 0, -46, -70, -46][index % 8]
    }
}

// MARK: - Path parts

struct StepNode: View {
    enum Status { case done, open, locked }

    let step: Step
    let round: Int
    let state: Status
    let isCurrent: Bool
    @State private var bounce = false

    private var icon: String {
        switch step {
        case .learn: return state == .done ? "checkmark" : "star.fill"
        case .practice: return round == 1 ? "dumbbell.fill" : "trophy.fill"
        }
    }

    private var fill: Color {
        switch state {
        case .done: return Theme.sun
        case .open: return Theme.green
        case .locked: return Theme.locked
        }
    }

    private var edge: Color {
        switch state {
        case .done: return Theme.sunDark
        case .open: return Theme.greenDark
        case .locked: return Theme.lockedDark
        }
    }

    var body: some View {
        VStack(spacing: 6) {
            if isCurrent {
                Text("START")
                    .font(Theme.rounded(.caption, .heavy))
                    .foregroundStyle(Theme.green)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Capsule().fill(Color(.systemBackground)).shadow(color: .black.opacity(0.15), radius: 3, y: 2))
                    .offset(y: bounce ? -4 : 0)
            }
            ZStack {
                if isCurrent {
                    Circle().stroke(Theme.green.opacity(0.35), lineWidth: 8).frame(width: 92, height: 92)
                }
                Ellipse().fill(edge).frame(width: 72, height: 66).offset(y: 6)
                Ellipse().fill(fill).frame(width: 72, height: 66)
                Image(systemName: icon)
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(state == .locked ? Color(.systemGray) : .white)
            }
            .frame(width: 96, height: 96)
        }
        .onAppear {
            guard isCurrent else { return }
            withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { bounce = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(step.title)
        .accessibilityAddTraits(.isButton)
    }
}

struct StepCard: View {
    let step: Step
    let chapter: Chapter
    let index: Int
    let count: Int
    let state: StepNode.Status
    let start: () -> Void

    private var color: Color {
        switch state {
        case .done: return Theme.sun
        case .open: return Theme.green
        case .locked: return Theme.muted
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(step.title).font(Theme.rounded(.headline)).foregroundStyle(.white)
            Text("EC \(chapter.number) · step \(index + 1) of \(count)")
                .font(Theme.rounded(.subheadline, .semibold)).foregroundStyle(.white.opacity(0.85))
            if state == .locked {
                Text("Finish the steps before this one first, or jump ahead.")
                    .font(Theme.rounded(.footnote, .medium)).foregroundStyle(.white.opacity(0.9))
            }
            Button(action: start) {
                Text(state == .done ? "PRACTISE AGAIN" : state == .locked ? "JUMP HERE" : "START")
            }
            .buttonStyle(ChunkyButtonStyle(fill: .white, edge: Color.black.opacity(0.18), text: color))
        }
        .padding(16)
        .frame(maxWidth: 320)
        .background(RoundedRectangle(cornerRadius: 18).fill(color))
    }
}

struct UnitHeader: View {
    let number: Int
    let name: String
    let guidebook: () -> Void

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("UNIT \(number)").font(Theme.rounded(.caption, .heavy)).foregroundStyle(.white.opacity(0.85))
                Text(name).font(Theme.rounded(.title2)).foregroundStyle(.white)
            }
            Spacer()
            Button(action: guidebook) {
                Label("Guidebook", systemImage: "book.fill")
                    .font(Theme.rounded(.subheadline, .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.6), lineWidth: 2))
            }
        }
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 18).fill(Theme.green).shadow(color: Theme.greenDark, radius: 0, y: 4))
    }
}

struct PracticeTile: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: icon).font(.title3.weight(.bold)).foregroundStyle(enabled ? color : Theme.muted)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Theme.rounded(.headline)).foregroundStyle(.primary)
                    Text(subtitle).font(Theme.rounded(.caption, .semibold)).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 16).fill(Color(.systemBackground)).shadow(color: Theme.line, radius: 0, y: 3))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.line, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
    }
}

struct QuestsCard: View {
    let quests: [Quest]
    let canOpen: Bool
    let opened: Bool
    let open: () -> Void
    @State private var wiggle = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Daily quests").font(Theme.rounded(.headline))
                Spacer()
                Button(action: open) {
                    Image(systemName: opened ? "gift" : "gift.fill")
                        .font(.title2)
                        .foregroundStyle(canOpen ? Theme.violet : Theme.muted)
                        .rotationEffect(.degrees(canOpen && wiggle ? 12 : 0))
                }
                .disabled(!canOpen)
                .accessibilityLabel(canOpen ? "Open today's chest" : "Chest")
            }
            ForEach(quests) { quest in
                HStack(spacing: 10) {
                    Image(systemName: quest.done ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(quest.done ? Theme.green : Theme.muted)
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(quest.title).font(Theme.rounded(.subheadline, .semibold))
                            Spacer()
                            Text("\(min(quest.progress, quest.target))/\(quest.target)")
                                .font(Theme.rounded(.caption, .bold)).foregroundStyle(.secondary)
                        }
                        QuestBar(value: quest.fraction, color: quest.done ? Theme.green : Theme.sun)
                    }
                }
            }
            if canOpen {
                Text("All done! Tap the gift.").font(Theme.rounded(.footnote, .bold)).foregroundStyle(Theme.violet)
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18).stroke(Theme.line, lineWidth: 2))
        .onAppear {
            withAnimation(.easeInOut(duration: 0.25).repeatForever(autoreverses: true)) { wiggle = true }
        }
    }
}

struct ChestOverlay: View {
    let reward: ChestReward
    let done: () -> Void
    @State private var pop = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 18) {
                Mascot(mood: .cheer).frame(height: 150)
                Image(systemName: "gift.fill").font(.system(size: 64)).foregroundStyle(Theme.violet)
                    .scaleEffect(pop ? 1.15 : 0.6)
                Text("+\(reward.xp) XP").font(Theme.rounded(.largeTitle)).foregroundStyle(Theme.sun)
                if reward.freeze {
                    Label("+1 streak freeze", systemImage: "snowflake").font(Theme.rounded(.title3)).foregroundStyle(Theme.ice)
                }
                Button("Continue", action: done)
                    .buttonStyle(ChunkyButtonStyle(fill: Theme.green, edge: Theme.greenDark))
                    .frame(maxWidth: 260)
            }
            .padding(28)
            .background(RoundedRectangle(cornerRadius: 24).fill(Color(.systemBackground)))
            .padding(30)
            ConfettiView()
        }
        .onAppear { withAnimation(.spring(response: 0.45, dampingFraction: 0.5)) { pop = true } }
    }
}

// MARK: - Guidebook and settings

struct GuidebookView: View {
    let chapters: [Chapter]
    @Environment(\.dismiss) private var dismiss
    @State private var point: GrammarPoint?
    @State private var pointChapter: Chapter?
    @State private var tipChapter: Chapter?

    var body: some View {
        NavigationStack {
            List {
                ForEach(chapters) { chapter in
                    Section(String(format: "EC %d · %@", chapter.number, chapter.title)) {
                        ForEach(chapter.grammarPoints) { grammar in
                            Button {
                                pointChapter = chapter
                                point = grammar
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(grammar.title).font(Theme.rounded(.body, .semibold)).foregroundStyle(.primary)
                                    if let rule = grammar.rule {
                                        Text(rule).font(Theme.rounded(.footnote, .regular)).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                        if chapter.tip != nil {
                            Button("Chapter summary") { tipChapter = chapter }
                                .font(Theme.rounded(.subheadline, .bold))
                        }
                    }
                }
            }
            .navigationTitle("Guidebook")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .sheet(item: $point) { grammar in
            TeachView(point: grammar, sentence: { id in pointChapter?.sentence(id) }, isReview: true) { point = nil }
        }
        .sheet(item: $tipChapter) { chapter in
            if let tip = chapter.tip { TipView(tip: tip, chapter: chapter) }
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject var store: ProgressStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Settings.sounds) private var sounds = true
    @AppStorage(Settings.speaking) private var speaking = true
    @State private var showChecks = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Daily goal") {
                    Picker("XP per day", selection: Binding(get: { store.progress.dailyGoal }, set: { store.setDailyGoal($0) })) {
                        Text("Casual · 10 XP").tag(10)
                        Text("Regular · 20 XP").tag(20)
                        Text("Serious · 30 XP").tag(30)
                        Text("Intense · 50 XP").tag(50)
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                Section {
                    Toggle("Sound effects", isOn: $sounds)
                    Toggle("Speaking exercises", isOn: $speaking)
                } footer: {
                    Text("Turn speaking off when you can't talk out loud; it comes back when you switch it on.")
                }
                Section {
                    Button("Voice and speech check") { showChecks = true }
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .sheet(isPresented: $showChecks) { ChecksView() }
    }
}
