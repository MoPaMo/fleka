import SwiftUI
import FlekaCore

/// The journey: a sea route along the coast. Each chapter is a town; its steps are buoys on the water,
/// and the last buoy is the town's passport stamp.
struct JourneyView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var router: AppRouter
    @State private var tipChapter: Chapter?
    @State private var stampChapter: Chapter?
    @State private var showGuidebook = false
    @State private var currentVisible = true
    @State private var viewport: CGFloat = 600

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
            JourneyTopBar()
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(units) { unit in
                            RegionBanner(unit: unit.id, name: unit.name, chapters: unit.chapters,
                                         stamped: unit.chapters.filter { progress.stamps[$0.id] != nil }.count) {
                                showGuidebook = true
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 22)
                            ForEach(unit.chapters) { chapter in
                                chapterBlock(chapter, unit: unit.id)
                            }
                        }
                        MoreTownsFooter()
                            .padding(.top, 30)
                        if let error = content.loadError {
                            Text(error).font(.footnote).foregroundStyle(Theme.coral).padding()
                        }
                    }
                    .padding(.bottom, 50)
                }
                .scrollIndicators(.hidden)
                .coordinateSpace(name: "map")
                .background(GeometryReader { geo in Color.clear.onAppear { viewport = geo.size.height } })
                .onPreferenceChange(CurrentNodeY.self) { y in
                    guard let y else { return }
                    let visible = y > 40 && y < viewport - 40
                    if visible != currentVisible { currentVisible = visible }
                }
                .overlay(alignment: .bottomTrailing) {
                    if !currentVisible, let node = currentNode {
                        Button {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { proxy.scrollTo(node, anchor: .center) }
                        } label: {
                            Image(systemName: "location.fill")
                                .font(.title3.weight(.bold))
                                .foregroundStyle(.white)
                                .frame(width: 54, height: 54)
                                .background(Circle().fill(Theme.terracottaFill).shadow(color: Theme.terracottaFillEdge, radius: 0, y: 4))
                        }
                        .padding(20)
                        .transition(.scale.combined(with: .opacity))
                        .accessibilityLabel("Jump to your next step")
                    }
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: currentVisible)
                .onAppear {
                    // -noScroll keeps the top of the map in view for CI screenshots.
                    guard !ProcessInfo.processInfo.arguments.contains("-noScroll") else { return }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        if let node = currentNode { proxy.scrollTo(node, anchor: .center) }
                    }
                }
            }
        }
        .sandBackground()
        .toolbarBackground(Theme.paper, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .sheet(item: $tipChapter) { chapter in
            if let tip = chapter.tip { TipView(tip: tip, chapter: chapter) }
        }
        .sheet(item: $stampChapter) { chapter in
            TownSheet(chapter: chapter, date: progress.stamps[chapter.id], replay: {
                stampChapter = nil
                let steps = LessonPlanner.steps(for: chapter)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    router.lesson = .lesson(chapter, step: max(0, steps.count - 1), progress: progress,
                                            vocabulary: content.vocabulary)
                }
            })
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showGuidebook) { GuidebookView(chapters: chapters) }
    }

    // MARK: - A chapter: town header, buoys, stamp

    @ViewBuilder private func chapterBlock(_ chapter: Chapter, unit: Int) -> some View {
        let steps = LessonPlanner.steps(for: chapter)
        let level = progress.level(chapter.id)
        let unlocked = progress.isUnlocked(chapter, in: chapters)
        let stop = Journey.stop(chapter: chapter.number)
        TownHeader(chapter: chapter, stop: stop, unit: unit, unlocked: unlocked, stamped: progress.stamps[chapter.id] != nil) {
            tipChapter = chapter
        }
        .padding(.horizontal, 20)
        .padding(.top, 26)
        .padding(.bottom, 14)
        VStack(spacing: Self.gap) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                let id = "\(chapter.id)-\(index)"
                BuoyButton(step: step, chapter: chapter, index: index, count: steps.count,
                           status: status(index: index, level: level, unlocked: unlocked),
                           isCurrent: id == currentNode, isFirst: progress.level(chapter.id) == 0) {
                    router.lesson = .lesson(chapter, step: index, progress: progress, vocabulary: content.vocabulary)
                }
                .frame(height: Self.row)
                .background {
                    if id == currentNode {
                        GeometryReader { geo in
                            Color.clear.preference(key: CurrentNodeY.self, value: geo.frame(in: .named("map")).midY)
                        }
                    }
                }
                .shifted(Self.zigzag(index))
                .id(id)
            }
            Button {
                SoundFX.shared.play(.tap)
                stampChapter = chapter
            } label: {
                StampView(stop: stop, chapter: chapter.number, unit: unit, date: progress.stamps[chapter.id],
                          collected: progress.stamps[chapter.id] != nil, size: 82)
                    .background(Circle().fill(Theme.sand).padding(-4))
            }
            .buttonStyle(PressableStyle())
            .frame(height: Self.row)
            .shifted(Self.zigzag(steps.count))
        }
        .frame(maxWidth: .infinity)
        .background {
            let offsets = (0...steps.count).map(Self.zigzag)
            ZStack {
                RouteShape(offsets: offsets, row: Self.row, gap: Self.gap)
                    .stroke(Theme.water, style: StrokeStyle(lineWidth: 94, lineCap: .round, lineJoin: .round))
                RouteShape(offsets: offsets, row: Self.row, gap: Self.gap)
                    .stroke(Theme.sea.opacity(0.35), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [2, 9]))
            }
            .accessibilityHidden(true)
        }
    }

    private func status(index: Int, level: Int, unlocked: Bool) -> BuoyButton.Status {
        if index < level { return .done }
        if unlocked && index == level { return .open }
        return .locked
    }

    static let row: CGFloat = 92
    static let gap: CGFloat = 18

    static func zigzag(_ index: Int) -> CGFloat {
        [0, 50, 76, 50, 0, -50, -76, -50][index % 8]
    }
}

// MARK: - Top bar

struct JourneyTopBar: View {
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var router: AppRouter

    var body: some View {
        let progress = store.progress
        let today = progress.today(now: .now)
        let streak = progress.currentStreak(now: .now)
        let practised = progress.practisedToday(now: .now)
        let level = progress.playerLevel
        HStack(spacing: 14) {
            Button { router.tab = .quests } label: {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                    Text("\(streak)")
                }
                .foregroundStyle(practised ? Theme.terracotta : Theme.inkSoft)
            }
            .accessibilityLabel("\(streak) day streak\(practised ? "" : ", not practised today")")
            Button { router.tab = .quests } label: {
                HStack(spacing: 6) {
                    ProgressRing(value: Double(today.xp) / Double(max(1, progress.dailyGoal)), color: Theme.sun, lineWidth: 5)
                        .frame(width: 24, height: 24)
                    Text("\(min(today.xp, progress.dailyGoal))/\(progress.dailyGoal)")
                }
                .foregroundStyle(Theme.sunDark)
            }
            .accessibilityLabel("Daily goal: \(min(today.xp, progress.dailyGoal)) of \(progress.dailyGoal) XP")
            if progress.streakFreezes > 0 {
                HStack(spacing: 3) {
                    Image(systemName: "snowflake")
                    Text("\(progress.streakFreezes)")
                }
                .foregroundStyle(Theme.ice)
                .accessibilityLabel("\(progress.streakFreezes) streak freezes")
            }
            Spacer()
            Button { router.tab = .me } label: {
                HStack(spacing: 8) {
                    LevelBadge(level: level, size: 34)
                    Text("\(progress.xp)").foregroundStyle(Theme.ink)
                }
            }
            .accessibilityLabel("Level \(level.number), \(progress.xp) XP")
        }
        .font(Theme.rounded(.headline))
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 10)
        .background(Theme.paper.ignoresSafeArea(edges: .top))
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.line).frame(height: 1) }
    }
}

// MARK: - Banners and headers

/// "UNIT 2 · GENDER AND DESCRIPTION — Rijeka → Motovun"
struct RegionBanner: View {
    let unit: Int
    let name: String
    let chapters: [Chapter]
    let stamped: Int
    let guidebook: () -> Void

    var body: some View {
        let color = Theme.regionFill(unit)
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text("UNIT \(unit) · \(name.uppercased())")
                    .font(Theme.rounded(.caption, .heavy))
                    .foregroundStyle(.white.opacity(0.85))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(Journey.route(chapters: chapters.map(\.number)))
                    .font(Theme.display(26))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Label("\(stamped) of \(chapters.count) towns stamped", systemImage: "seal.fill")
                    .font(Theme.rounded(.caption, .bold))
                    .foregroundStyle(.white.opacity(0.9))
            }
            Spacer(minLength: 8)
            Button(action: guidebook) {
                Image(systemName: "book.fill")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(color)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(.white))
            }
            .accessibilityLabel("Guidebook")
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(color)
                .overlay(alignment: .bottom) {
                    VStack(spacing: 6) {
                        WaveShape(waves: 4, amplitude: 4).stroke(.white.opacity(0.18), lineWidth: 2).frame(height: 10)
                        WaveShape(waves: 3, amplitude: 5).stroke(.white.opacity(0.12), lineWidth: 2).frame(height: 10)
                    }
                    .padding(.bottom, 8)
                }
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .shadow(color: color.opacity(0.35), radius: 0, x: 0, y: 4)
        )
        .accessibilityElement(children: .contain)
    }
}

struct TownHeader: View {
    let chapter: Chapter
    let stop: JourneyStop
    let unit: Int
    let unlocked: Bool
    let stamped: Bool
    let showTip: () -> Void

    var body: some View {
        let color = unlocked ? Theme.regionColor(unit) : Theme.inkSoft
        Button(action: showTip) {
            HStack(spacing: 14) {
                Image(systemName: stop.icon)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(color)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(color.opacity(0.14)))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(stop.town).font(Theme.display(24)).foregroundStyle(unlocked ? Theme.ink : Theme.inkSoft)
                        if stamped {
                            Image(systemName: "checkmark.seal.fill").foregroundStyle(Theme.sun)
                                .accessibilityLabel("stamped")
                        }
                    }
                    Text("EC \(chapter.number) · \(chapter.title)")
                        .font(Theme.rounded(.subheadline, .semibold))
                        .foregroundStyle(Theme.inkSoft)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                if chapter.tip != nil {
                    Image(systemName: "book.closed.fill").foregroundStyle(Theme.inkSoft)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(chapter.tip == nil)
        .accessibilityHint(chapter.tip == nil ? "" : "Opens the chapter summary")
    }
}

struct MoreTownsFooter: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "sailboat.fill")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(Theme.sea.opacity(0.6))
            Text("More towns are on the way")
                .font(Theme.display(20, relativeTo: .headline))
                .foregroundStyle(Theme.inkSoft)
            Text("New chapters of Easy Croatian arrive in updates.")
                .font(Theme.rounded(.footnote, .medium))
                .foregroundStyle(Theme.inkSoft)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 30)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - The water and the buoys

/// The sea route through a town's buoys: a line through the centre of every row, stroked wide in
/// water colour and again thin and dashed for the route.
struct RouteShape: Shape {
    let offsets: [CGFloat]
    let row: CGFloat
    let gap: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for (i, offset) in offsets.enumerated() {
            let point = CGPoint(x: rect.midX + offset, y: rect.minY + row / 2 + CGFloat(i) * (row + gap))
            if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        return path
    }
}

extension View {
    /// Moves a centred row sideways in layout (not just on screen), so popovers point at the right place.
    func shifted(_ x: CGFloat) -> some View {
        padding(.leading, x > 0 ? 2 * x : 0)
            .padding(.trailing, x < 0 ? -2 * x : 0)
    }
}

/// Where the next step sits in the scroll view, to show the jump button when it's off screen.
struct CurrentNodeY: PreferenceKey {
    static let defaultValue: CGFloat? = nil
    static func reduce(value: inout CGFloat?, nextValue: () -> CGFloat?) {
        value = nextValue() ?? value
    }
}

/// One step on the map. Tap for a bubble with the step's name and a start button.
struct BuoyButton: View {
    enum Status { case done, open, locked }

    let step: Step
    let chapter: Chapter
    let index: Int
    let count: Int
    let status: Status
    let isCurrent: Bool
    let isFirst: Bool
    let start: () -> Void
    @State private var showCard = false
    @State private var pulse = false
    @State private var bob = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var icon: String {
        switch step {
        case .learn: return status == .done ? "checkmark" : "star.fill"
        case let .practice(round): return round == 1 ? "dumbbell.fill" : "trophy.fill"
        }
    }

    private var fill: Color {
        switch status {
        case .done: return Theme.sun
        case .open: return Theme.terracottaFill
        case .locked: return Theme.stone
        }
    }

    private var edge: Color {
        switch status {
        case .done: return Theme.sunDark
        case .open: return Theme.terracottaFillEdge
        case .locked: return Theme.stoneDark
        }
    }

    var body: some View {
        Button {
            SoundFX.shared.play(.tap)
            Haptics.tap()
            showCard = true
        } label: {
            ZStack {
                if isCurrent {
                    Circle()
                        .stroke(Theme.terracotta.opacity(pulse ? 0.0 : 0.45), lineWidth: 6)
                        .frame(width: pulse ? 104 : 82, height: pulse ? 104 : 82)
                }
                Ellipse().fill(edge).frame(width: 70, height: 64).offset(y: 6)
                Ellipse().fill(fill).frame(width: 70, height: 64)
                Ellipse().fill(.white.opacity(0.22)).frame(width: 40, height: 14).offset(y: -18)
                Image(systemName: icon)
                    .font(.system(size: 26, weight: .heavy, design: .rounded))
                    .foregroundStyle(status == .locked ? Theme.inkSoft : .white)
                    .shadow(color: .black.opacity(status == .done ? 0.25 : 0), radius: 0, x: 0, y: 1.5)
            }
            .frame(width: 96, height: 80)
        }
        .buttonStyle(PressableStyle())
        .overlay(alignment: .top) {
            if isCurrent {
                Text(isFirst && index == 0 ? "START" : "NEXT")
                    .font(Theme.rounded(.caption, .heavy))
                    .foregroundStyle(Theme.terracotta)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Capsule().fill(Theme.paper).shadow(color: .black.opacity(0.12), radius: 3, y: 2))
                    .overlay(Capsule().stroke(Theme.line, lineWidth: 1))
                    .offset(y: -26)
                    .allowsHitTesting(false)
            }
        }
        .overlay(alignment: .trailing) {
            if isCurrent {
                Image(systemName: "sailboat.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(Theme.sea)
                    .offset(x: 34, y: bob ? -3 : 3)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .onAppear {
            // CI screenshots: -showStep opens the next step's bubble.
            if isCurrent && ProcessInfo.processInfo.arguments.contains("-showStep") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { showCard = true }
            }
            guard isCurrent, !reduceMotion else { return }
            withAnimation(.easeOut(duration: 1.6).repeatForever(autoreverses: false)) { pulse = true }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { bob = true }
        }
        .popover(isPresented: $showCard, arrowEdge: .bottom) {
            StepCard(step: step, chapter: chapter, index: index, count: count, status: status) {
                showCard = false
                // Let the bubble close before the lesson covers the screen.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { start() }
            }
            .presentationCompactAdaptation(.popover)
            .presentationBackground(Theme.paper)
        }
        .accessibilityLabel("Step \(index + 1) of \(count): \(step.title)")
        .accessibilityValue(status == .done ? "done" : status == .open ? "next" : "locked")
        .accessibilityHint("Shows details and a start button")
    }
}

/// The bubble above a buoy.
struct StepCard: View {
    let step: Step
    let chapter: Chapter
    let index: Int
    let count: Int
    let status: BuoyButton.Status
    let start: () -> Void

    private var color: Color {
        switch status {
        case .done: return Theme.sunDark
        case .open: return Theme.terracotta
        case .locked: return Theme.inkSoft
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("\(Journey.stop(chapter: chapter.number).town.uppercased()) · STEP \(index + 1) OF \(count)")
                .font(Theme.rounded(.caption, .heavy))
                .foregroundStyle(color)
            Text(step.title).font(Theme.rounded(.title3)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(detail).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: start) {
                Text(status == .done ? "Practise again" : status == .locked ? "Jump here" : "Start")
            }
            .buttonStyle(status == .done ? ChunkyButtonStyle(fill: Theme.sun, edge: Theme.sunDark, text: Theme.onSun)
                         : status == .locked ? ChunkyButtonStyle(fill: Theme.stoneDark, edge: Theme.inkSoft, text: Theme.ink)
                         : ChunkyButtonStyle(fill: Theme.terracottaFill, edge: Theme.terracottaFillEdge))
            .padding(.top, 4)
        }
        .padding(18)
        .frame(width: 290)
    }

    private var detail: String {
        switch (step, status) {
        case (_, .locked): return "You haven't reached this step yet. Jump here if you already know it."
        case (.learn, _): return "New grammar, explained in small steps, then practice."
        case let (.practice(round), _):
            return round == 1 ? "Mix the chapter's grammar together." : "Write and speak whole sentences. Finish it to earn the stamp."
        }
    }
}

/// A town's stamp, its fact, and a way to replay its last step.
struct TownSheet: View {
    let chapter: Chapter
    let date: String?
    let replay: (() -> Void)?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let stop = Journey.stop(chapter: chapter.number)
        VStack(spacing: 16) {
            StampView(stop: stop, chapter: chapter.number, unit: chapter.unit, date: date, collected: date != nil, size: 130)
                .padding(.top, 26)
            Text(stop.town).font(Theme.display(32)).foregroundStyle(Theme.ink)
            Text(stop.fact)
                .font(Theme.rounded(.body, .medium))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Text(date == nil ? "Finish every step of EC \(chapter.number) to collect this stamp." :
                    "Collected for EC \(chapter.number) · \(chapter.title)")
                .font(Theme.rounded(.footnote, .semibold))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Spacer(minLength: 0)
            if date != nil, let replay {
                Button("Replay the final step", action: replay)
                    .buttonStyle(OutlineButtonStyle(text: Theme.sea))
                    .padding(.horizontal, 24)
            }
            Button("Close") { dismiss() }
                .buttonStyle(ChunkyButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity)
        .background(Theme.sand.ignoresSafeArea())
    }
}
