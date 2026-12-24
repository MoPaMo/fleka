import SwiftUI
import FlekaCore

/// The journey: each unit is a leg of the trip with a sticky banner; each chapter is a town whose
/// steps are raised buttons on a winding path, ending in the town's passport stamp.
struct JourneyView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var router: AppRouter
    @State private var tipChapter: Chapter?
    @State private var stampChapter: Chapter?
    @State private var showGuidebook = false
    @State private var currentY: CGFloat?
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

    /// The chapter and step to do next.
    private var current: (chapter: Chapter, node: String)? {
        progress.next(in: chapters).map { ($0.chapter, "\($0.chapter.id)-\($0.step)") }
    }

    private var currentVisible: Bool {
        guard let y = currentY else { return true }
        return y > 60 && y < viewport - 60
    }

    var body: some View {
        VStack(spacing: 0) {
            JourneyTopBar(chapter: current?.chapter.number ?? chapters.last?.number ?? 1) { showGuidebook = true }
            if !content.news.isEmpty {
                NewsCard(chapters: content.news) { withAnimation { content.news = [] } }
            }
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                        ForEach(units) { unit in
                            Section {
                                ForEach(unit.chapters) { chapter in
                                    chapterBlock(chapter, unit: unit.id)
                                        .id(chapter.id)
                                }
                            } header: {
                                UnitBanner(unit: unit.id, name: unit.name, chapters: unit.chapters) { showGuidebook = true }
                                    .padding(.horizontal, 16)
                                    .padding(.top, 8)
                                    .padding(.bottom, 12)
                                    .background(Theme.bg)
                            }
                        }
                        MoreTownsFooter()
                            .padding(.top, 36)
                        if let error = content.loadError {
                            Text(error).font(.footnote).foregroundStyle(Theme.redText).padding()
                        }
                    }
                    .padding(.bottom, 40)
                }
                .scrollIndicators(.hidden)
                .coordinateSpace(name: "map")
                .background(GeometryReader { geo in Color.clear.onAppear { viewport = geo.size.height } })
                .onPreferenceChange(CurrentNodeY.self) { y in currentY = y }
                .overlay(alignment: .bottomTrailing) {
                    if !currentVisible, let current {
                        Button {
                            scroll(proxy, to: current)
                        } label: {
                            Image(systemName: (currentY ?? 0) < 0 ? "arrow.up" : "arrow.down")
                                .font(.system(size: 22, weight: .heavy))
                                .foregroundStyle(Theme.blueText)
                                .frame(width: 58, height: 58)
                                .background(Circle().fill(Theme.bg).shadow(color: Theme.line, radius: 0, y: 4))
                                .overlay(Circle().strokeBorder(Theme.line, lineWidth: 2))
                        }
                        .buttonStyle(PressableStyle())
                        .padding(20)
                        .transition(.scale.combined(with: .opacity))
                        .accessibilityLabel("Jump to your next step")
                    }
                }
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: currentVisible)
                .onAppear {
                    // -noScroll keeps the top of the map in view for CI screenshots.
                    guard !ProcessInfo.processInfo.arguments.contains("-noScroll"), let current else { return }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { scroll(proxy, to: current, animated: false) }
                }
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .sheet(item: $tipChapter) { chapter in
            if let tip = chapter.tip { TipView(tip: tip, chapter: chapter) }
        }
        .sheet(item: $stampChapter) { chapter in
            TownSheet(chapter: chapter, date: progress.stamps[chapter.id], replay: {
                stampChapter = nil
                let steps = LessonPlanner.steps(for: chapter)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    router.lesson = .lesson(chapter, step: max(0, steps.count - 1), in: chapters, progress: progress,
                                            vocabulary: content.vocabulary)
                }
            })
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showGuidebook) { GuidebookView(chapters: chapters) }
    }

    /// Scrolls to the chapter first (so it's loaded), then centres the step.
    private func scroll(_ proxy: ScrollViewProxy, to target: (chapter: Chapter, node: String), animated: Bool = true) {
        proxy.scrollTo(target.chapter.id, anchor: .top)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
            if animated {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) { proxy.scrollTo(target.node, anchor: .center) }
            } else {
                proxy.scrollTo(target.node, anchor: .center)
            }
        }
    }

    // MARK: - A chapter: town divider, steps, stamp

    @ViewBuilder private func chapterBlock(_ chapter: Chapter, unit: Int) -> some View {
        let steps = LessonPlanner.steps(for: chapter)
        let level = progress.level(chapter.id)
        let unlocked = progress.isUnlocked(chapter, in: chapters)
        let stop = Journey.stop(chapter: chapter.number)
        let currentNode = current?.node
        VStack(spacing: 0) {
            TownDivider(chapter: chapter, stop: stop, unlocked: unlocked) { tipChapter = chapter }
                .padding(.horizontal, 20)
                .padding(.top, 26)
                .padding(.bottom, 18)
            VStack(spacing: Self.gap) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    let id = "\(chapter.id)-\(index)"
                    StepButton(step: step, chapter: chapter, index: index, count: steps.count,
                               status: status(index: index, level: level, unlocked: unlocked),
                               isCurrent: id == currentNode, isFirst: level == 0,
                               testSize: { LessonPlanner.testSize(points: progress.skipped(to: chapter, step: index, in: chapters).count) }) {
                        if status(index: index, level: level, unlocked: unlocked) == .locked {
                            router.lesson = .test(to: chapter, step: index, in: chapters, progress: progress, vocabulary: content.vocabulary)
                        } else {
                            router.lesson = .lesson(chapter, step: index, in: chapters, progress: progress, vocabulary: content.vocabulary)
                        }
                    }
                    .frame(height: Self.row)
                    // Room for the bobbing "Next" tag, so it doesn't touch the step above.
                    .padding(.top, id == currentNode ? 24 : 0)
                    .background {
                        if id == currentNode {
                            GeometryReader { geo in
                                Color.clear.preference(key: CurrentNodeY.self, value: geo.frame(in: .named("map")).midY)
                            }
                        }
                    }
                    .shifted(Self.zigzag(index))
                    .frame(maxWidth: .infinity)
                    .background(alignment: Self.zigzag(index) > 0 ? .leading : .trailing) {
                        if index == 2 || (index == 6 && steps.count > 7) {
                            // Face the path: characters on the right look left.
                            let cast = Self.cast(for: chapter, index: index)
                            CharacterView(cast: cast, silhouette: !unlocked,
                                          mirrored: Self.zigzag(index) <= 0, idle: true)
                                // Fleka is a dog, so he comes up to the others' waist or so.
                                .characterFrame(cast, height: cast == .fleka ? 128 : 176)
                                .padding(.horizontal, 30)
                        }
                    }
                    .id(id)
                }
                Button {
                    Haptics.tap()
                    SoundFX.shared.play(.tap)
                    stampChapter = chapter
                } label: {
                    StampView(stop: stop, chapter: chapter.number, unit: unit, date: progress.stamps[chapter.id],
                              collected: progress.stamps[chapter.id] != nil, size: 86)
                }
                .buttonStyle(PressableStyle())
                .frame(height: Self.row)
                .shifted(Self.zigzag(steps.count))
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func status(index: Int, level: Int, unlocked: Bool) -> StepButton.Status {
        if index < level { return .done }
        if unlocked && index == level { return .open }
        return .locked
    }

    static let row: CGFloat = 96
    static let gap: CGFloat = 14

    static func zigzag(_ index: Int) -> CGFloat {
        [0, 44, 70, 44, 0, -44, -70, -44][index % 8]
    }

    /// Two of the cast stand by each chapter's path; everyone has had a turn before anyone comes back.
    static func cast(for chapter: Chapter, index: Int) -> Cast {
        Cast.allCases[(2 * chapter.number + index / 4) % Cast.allCases.count]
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

// MARK: - Top bar

struct JourneyTopBar: View {
    let chapter: Int
    let openGuidebook: () -> Void
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var router: AppRouter

    var body: some View {
        let progress = store.progress
        let today = progress.today(now: .now)
        let streak = progress.currentStreak(now: .now)
        let practised = progress.practisedToday(now: .now)
        HStack(spacing: 0) {
            Button(action: openGuidebook) {
                HStack(spacing: 8) {
                    Image("FlagHR").resizable().scaledToFit().frame(width: 34, height: 34)
                    Text("EC \(chapter)").foregroundStyle(Theme.inkSoft)
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityLabel("Croatian, chapter \(chapter). Opens the guidebook")
            Button { router.tab = .quests } label: {
                HStack(spacing: 5) {
                    Image("Flame")
                        .resizable()
                        .renderingMode(practised ? .original : .template)
                        .scaledToFit()
                        .foregroundStyle(Theme.stone)
                        .frame(width: 26, height: 26)
                    Text("\(streak)").foregroundStyle(practised ? Theme.orangeText : Theme.muted)
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityLabel("\(streak) day streak\(practised ? "" : ", not practised today")")
            Button { router.tab = .quests } label: {
                HStack(spacing: 5) {
                    Image("Freeze")
                        .resizable()
                        .renderingMode(progress.streakFreezes > 0 ? .original : .template)
                        .scaledToFit()
                        .foregroundStyle(Theme.stone)
                        .frame(width: 26, height: 26)
                    Text("\(progress.streakFreezes)").foregroundStyle(progress.streakFreezes > 0 ? Theme.ice : Theme.muted)
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityLabel("\(progress.streakFreezes) streak freezes")
            Button { router.tab = .quests } label: {
                HStack(spacing: 6) {
                    ZStack {
                        ProgressRing(value: Double(today.xp) / Double(max(1, progress.dailyGoal)), color: Theme.gold, lineWidth: 4)
                        Image(systemName: "bolt.fill").font(.system(size: 11, weight: .heavy)).foregroundStyle(Theme.gold)
                    }
                    .frame(width: 26, height: 26)
                    Text("\(min(today.xp, progress.dailyGoal))").foregroundStyle(Theme.goldText)
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityLabel("Daily goal: \(min(today.xp, progress.dailyGoal)) of \(progress.dailyGoal) XP")
        }
        .font(Theme.font(18, .heavy, relativeTo: .headline))
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
        .padding(.top, 6)
        .padding(.bottom, 8)
        .background(Theme.bg.ignoresSafeArea(edges: .top))
    }
}

// MARK: - Banner and dividers

/// "UNIT 2 · EC 10–19 / Zagreb → Rab", in the unit's colour, with the guidebook on the right.
struct UnitBanner: View {
    let unit: Int
    let name: String
    let chapters: [Chapter]
    let guidebook: () -> Void

    var body: some View {
        let numbers = chapters.map(\.number)
        let first = numbers.min() ?? 0, last = numbers.max() ?? 0
        let range = first == last ? "\(first)" : "\(first)–\(last)"
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Unit \(unit) · EC \(range)")
                    .capsLabel(.white.opacity(0.82), size: 14)
                Text(Journey.route(chapters: numbers))
                    .font(Theme.heading(22, relativeTo: .title2))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(.leading, 18)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            Rectangle().fill(Color.black.opacity(0.16)).frame(width: 2)
            Button(action: guidebook) {
                Image(systemName: "list.bullet.rectangle.portrait.fill")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 70)
                    .frame(maxHeight: .infinity)
            }
            .accessibilityLabel("Guidebook for unit \(unit)")
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.unitFill(unit))
                .shadow(color: Theme.unitEdge(unit), radius: 0, y: 4)
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Unit \(unit), \(name), \(Journey.route(chapters: numbers))")
    }
}

/// "—— Zagreb · Gender ——": where a town begins. Tap it for the chapter summary.
struct TownDivider: View {
    let chapter: Chapter
    let stop: JourneyStop
    let unlocked: Bool
    let showTip: () -> Void

    var body: some View {
        Button(action: showTip) {
            HStack(spacing: 12) {
                Rectangle().fill(Theme.line).frame(height: 2)
                HStack(spacing: 6) {
                    Image(systemName: stop.icon).font(.system(size: 14, weight: .heavy))
                    Text("\(stop.town) · \(chapter.title)").lineLimit(1)
                }
                .capsLabel(unlocked ? Theme.inkSoft : Theme.muted, size: 15)
                .layoutPriority(1)
                Rectangle().fill(Theme.line).frame(height: 2)
            }
        }
        .buttonStyle(.plain)
        .disabled(chapter.tip == nil)
        .accessibilityLabel("\(stop.town), EC \(chapter.number), \(chapter.title)")
        .accessibilityHint(chapter.tip == nil ? "" : "Opens the chapter summary")
    }
}

struct MoreTownsFooter: View {
    var body: some View {
        VStack(spacing: 12) {
            Image("TabJourney").resizable().renderingMode(.template).scaledToFit()
                .frame(width: 70, height: 70)
                .foregroundStyle(Theme.stone)
            Text("More towns are on the way").font(Theme.heading(20, relativeTo: .headline)).foregroundStyle(Theme.inkSoft)
            Text("New chapters of Easy Croatian arrive in updates.")
                .font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 30)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Steps

/// One step on the path: a raised oval in the unit's colour. Tap for a bubble with a start button.
struct StepButton: View {
    enum Status { case done, open, locked }

    let step: Step
    let chapter: Chapter
    let index: Int
    let count: Int
    let status: Status
    let isCurrent: Bool
    let isFirst: Bool
    /// How long the test to get here would be, if the step is locked.
    let testSize: () -> (questions: Int, hearts: Int)
    let start: () -> Void
    @State private var showCard = false
    @State private var bob = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var icon: String {
        if status == .locked { return "lock.fill" }
        if status == .done, case .story = step { return "book.fill" }
        if status == .done { return "checkmark" }
        switch step {
        case .learn: return "star.fill"
        case .review: return "arrow.triangle.2.circlepath"
        case let .practice(round): return round == 1 ? "dumbbell.fill" : "trophy.fill"
        case .story: return "book.fill"
        }
    }

    private var fill: Color { status == .locked ? Theme.stone : Theme.unitFill(chapter.unit) }
    private var edge: Color { status == .locked ? Theme.stoneDark : Theme.unitEdge(chapter.unit) }

    var body: some View {
        Button {
            Haptics.tap()
            SoundFX.shared.play(.tap)
            withoutAnimation { showCard = true }
        } label: {
            ZStack {
                if isCurrent {
                    Circle()
                        .stroke(Theme.stone, lineWidth: 8)
                        .frame(width: 96, height: 96)
                    Circle()
                        .trim(from: 0, to: 0.999)
                        .stroke(Theme.unitFill(chapter.unit).opacity(0.55), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 96, height: 96)
                }
                Ellipse().fill(edge).frame(width: 72, height: 64).offset(y: 7)
                Ellipse().fill(fill).frame(width: 72, height: 64)
                Image(systemName: icon)
                    .font(.system(size: 28, weight: .heavy, design: .rounded))
                    .foregroundStyle(status == .locked ? Theme.muted : .white)
                    .shadow(color: status == .locked ? .clear : edge, radius: 0, y: 2)
            }
            .frame(width: 100, height: 100)
        }
        .buttonStyle(PressableStyle())
        .overlay(alignment: .top) {
            if isCurrent {
                StartBubble(text: isFirst && index == 0 ? "Start" : "Next", color: Theme.unitText(chapter.unit))
                    .offset(y: bob ? -44 : -38)
                    .allowsHitTesting(false)
            }
        }
        .onAppear {
            // CI screenshots: -showStep opens the next step's bubble, -showLocked that of the locked step after it.
            let arguments = ProcessInfo.processInfo.arguments
            if (isCurrent && arguments.contains("-showStep")) || (index == 3 && chapter.number == 10 && arguments.contains("-showLocked")) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { showCard = true }
            }
            guard isCurrent, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { bob = true }
        }
        .popover(isPresented: $showCard, arrowEdge: .bottom) {
            StepCard(step: step, chapter: chapter, index: index, count: count, status: status, testSize: testSize) {
                showCard = false
                // Let the bubble close before the lesson covers the screen.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { start() }
            }
            .presentationCompactAdaptation(.popover)
            .presentationBackground(status == .locked ? Theme.surface : Theme.unitFill(chapter.unit))
        }
        .accessibilityLabel("Step \(index + 1) of \(count): \(step.title)")
        .accessibilityValue(status == .done ? "done" : status == .open ? "next" : "locked")
        .accessibilityHint("Shows details and a start button")
    }
}

/// The small "START" tag that bobs above the next step.
struct StartBubble: View {
    let text: String
    let color: Color

    var body: some View {
        VStack(spacing: 0) {
            Text(text)
                .font(Theme.font(15, .heavy, relativeTo: .caption))
                .textCase(.uppercase)
                .tracking(0.8)
                .foregroundStyle(color)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.bg))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.line, lineWidth: 2))
            Triangle()
                .fill(Theme.line)
                .frame(width: 16, height: 9)
                .overlay(Triangle().fill(Theme.bg).frame(width: 11, height: 6).offset(y: -2))
                .offset(y: -1)
        }
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// The bubble above a step: in the unit's colour, with a white start button.
struct StepCard: View {
    let step: Step
    let chapter: Chapter
    let index: Int
    let count: Int
    let status: StepButton.Status
    let testSize: () -> (questions: Int, hearts: Int)
    let start: () -> Void

    var body: some View {
        let locked = status == .locked
        VStack(alignment: .leading, spacing: 10) {
            Text(step.title)
                .font(Theme.heading(20, relativeTo: .title3))
                .foregroundStyle(locked ? Theme.ink : .white)
                .fixedSize(horizontal: false, vertical: true)
            Text(detail)
                .font(Theme.font(16, .semibold, relativeTo: .subheadline))
                .foregroundStyle(locked ? Theme.inkSoft : Color.white.opacity(0.88))
                .fixedSize(horizontal: false, vertical: true)
            Button(action: start) {
                Text(status == .done ? (isStory ? "Read again" : "Practise again") : locked ? "Take the test" : isStory ? "Read" : "Start")
            }
            .buttonStyle(locked ? ChunkyButtonStyle(.secondary) : ChunkyButtonStyle(.white(Theme.unitFill(chapter.unit))))
            .padding(.top, 6)
        }
        .padding(18)
        .frame(width: 300)
    }

    private var detail: String {
        let place = "\(Journey.stop(chapter: chapter.number).town) · Step \(index + 1) of \(count)"
        switch (step, status) {
        case (_, .locked):
            let test = testSize()
            return "\(place). Opens once the steps before it are done. Know them already? \(test.questions) questions, \(test.hearts) hearts."
        case let (.learn(point), _): return "\(place). \(point.goal ?? "New grammar in small steps, then practice.")"
        case let (.review(range), _):
            return "\(place). The rules of EC \(range.lowerBound) to \(range.upperBound) once more, the shaky ones first."
        case let (.practice(round), _):
            return round == 1 ? "\(place). Mix the chapter's grammar together." : "\(place). Write and speak whole sentences."
        case let (.story(story), _): return "\(place). \(story.en): a short story to earn the stamp."
        }
    }

    private var isStory: Bool {
        if case .story = step { return true }
        return false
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
        VStack(spacing: 14) {
            StampView(stop: stop, chapter: chapter.number, unit: chapter.unit, date: date, collected: date != nil, size: 130)
                .padding(.top, 26)
            Text(stop.town).font(Theme.heading(30, relativeTo: .title)).foregroundStyle(Theme.ink)
            Text(stop.fact)
                .font(Theme.font(17, .medium, relativeTo: .body))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Text(date == nil ? "Finish every step of EC \(chapter.number) to collect this stamp." :
                    "Collected for EC \(chapter.number) · \(chapter.title)")
                .capsLabel(Theme.muted, size: 13)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            Spacer(minLength: 0)
            if date != nil, let replay {
                Button(chapter.story == nil ? "Replay the final step" : "Read the story again", action: replay)
                    .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
                    .padding(.horizontal, 24)
            }
            Button("Close") { dismiss() }
                .buttonStyle(ChunkyButtonStyle())
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
        }
        .frame(maxWidth: .infinity)
        .background(Theme.bg.ignoresSafeArea())
    }
}
