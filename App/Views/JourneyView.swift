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
    @State private var grammarChapter: Chapter?
    /// The chapter in the middle of the screen.
    @State private var seenChapter: String?
    @State private var currentY: CGFloat?
    @State private var log: [String] = []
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

    /// The step to do next, and the button on the path that's marked: the step itself, or the review in front of it.
    private var current: (chapter: Chapter, step: String, node: String)? {
        progress.next(in: chapters).map { next in
            let step = "\(next.chapter.id)-\(next.step)"
            return (next.chapter, step, progress.reviewIsNext(in: chapters, now: .now) ? "review" : step)
        }
    }

    private var currentVisible: Bool {
        guard let y = currentY else { return true }
        return y > 60 && y < viewport - 60
    }

    var body: some View {
        VStack(spacing: 0) {
            JourneyTopBar(chapter: current?.chapter.number ?? chapters.last?.number ?? 1) {
                grammarChapter = current?.chapter ?? chapters.last
            }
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
                                        .background {
                                            GeometryReader { geo in
                                                let frame = geo.frame(in: .named("map")), isSeen = frame.minY <= viewport / 2 && frame.maxY > viewport / 2
                                                Color.clear.preference(key: SeenChapter.self, value: isSeen ? chapter.id : nil)
                                            }
                                        }
                                        .id(chapter.id)
                                }
                            } header: {
                                UnitBanner(unit: unit.id, name: unit.name, chapters: unit.chapters) { openGrammar(unit.chapters) }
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
                .onPreferenceChange(SeenChapter.self) { id in if let id { seenChapter = id } }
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
        .overlay(alignment: .topLeading) { Text((seenChapter ?? "none") + "|" + log.joined(separator: " ")).font(.system(size: 8)).lineLimit(1).accessibilityIdentifier("seen") }
        .background(Theme.bg.ignoresSafeArea())
        .sheet(item: $tipChapter) { chapter in
            if let tip = chapter.tip { TipView(tip: tip, chapter: chapter) }
        }
        .sheet(item: $stampChapter) { chapter in
            TownSheet(chapter: chapter, date: progress.stamps[chapter.id], replay: {
                stampChapter = nil
                let steps = LessonPlanner.steps(for: chapter)
                let story = steps.firstIndex(where: \.isStory)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    router.lesson = .lesson(chapter, step: story ?? max(0, steps.count - 1), in: chapters, progress: progress,
                                            vocabulary: content.vocabulary)
                }
            })
            .presentationDetents([.medium])
        }
        .sheet(item: $grammarChapter) { GrammarBookView(section: .chapters, chapter: $0.id) }
    }

    /// Opens the grammar at the chapter you're looking at. Where the screen shows two units, it stays within the banner's own.
    private func openGrammar(_ unit: [Chapter]) {
        let seen = chapters.first { $0.id == seenChapter } ?? current?.chapter
        grammarChapter = unit.last { $0.number <= seen?.number ?? 0 } ?? unit.first
    }

    /// Brings the next step to the middle. SwiftUI only finds a step once its chapter is loaded, and until it has drawn the chapters
    /// above, it guesses their height and can miss by a chapter or more. So this looks where the step has ended up, and goes on from there.
    private func scroll(_ proxy: ScrollViewProxy, to target: (chapter: Chapter, step: String, node: String), animated: Bool = true,
                        tries: Int = 8, last: CGFloat? = nil) {
        let y = currentY
        log.append("\(currentY.map { String(Int($0)) } ?? "nil")/\(seenChapter ?? "-")")
        // Done if it's in the middle, or as close to it as the ends of the path allow.
        if let y, abs(y - viewport / 2) < 20 || abs(y - (last ?? .infinity)) < 1 { return }
        if y == nil {
            proxy.scrollTo(target.chapter.id, anchor: .top)
        } else {
            withAnimation(animated ? .spring(response: 0.35, dampingFraction: 0.9) : nil) { proxy.scrollTo(target.node, anchor: .center) }
        }
        guard tries > 1 else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + (animated && y != nil ? 0.6 : 0.12)) {
            scroll(proxy, to: target, animated: animated, tries: tries - 1, last: y)
        }
    }

    // MARK: - A chapter: town divider, steps, stamp

    @ViewBuilder private func chapterBlock(_ chapter: Chapter, unit: Int) -> some View {
        let steps = LessonPlanner.steps(for: chapter)
        let level = progress.level(chapter.id)
        let unlocked = progress.isUnlocked(chapter, in: chapters)
        let stop = Journey.stop(chapter: chapter.number)
        let next = current
        let currentNode = next?.node
        VStack(spacing: 0) {
            TownDivider(chapter: chapter, stop: stop, unlocked: unlocked) { tipChapter = chapter }
                .padding(.horizontal, 20)
                .padding(.top, 26)
                .padding(.bottom, 18)
            VStack(spacing: Self.gap) {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    let id = "\(chapter.id)-\(index)"
                    if id == next?.step && currentNode == "review" {
                        ReviewButton(rules: dueRules) {
                            router.lesson = .review(chapters, progress: progress, vocabulary: content.vocabulary)
                        }
                        .modifier(NextStepRow(isNext: true))
                        .shifted(Self.zigzag(index))
                        .frame(maxWidth: .infinity)
                        .id("review")
                    }
                    StepButton(step: step, chapter: chapter, index: index, count: steps.count,
                               status: status(index: index, level: level, unlocked: unlocked),
                               isCurrent: id == currentNode, isFirst: level == 0,
                               testSize: {
                                   let skipped = progress.skipped(to: chapter, step: index, in: chapters)
                                   return skipped.isEmpty ? nil : LessonPlanner.testSize(points: skipped.count)
                               }) {
                        if status(index: index, level: level, unlocked: unlocked) == .locked {
                            // Without a test, only the story is in the way.
                            let test = LessonPlan.test(to: chapter, step: index, in: chapters, progress: progress, vocabulary: content.vocabulary)
                            router.lesson = test ?? .lesson(chapter, step: level, in: chapters, progress: progress, vocabulary: content.vocabulary)
                        } else {
                            router.lesson = .lesson(chapter, step: index, in: chapters, progress: progress, vocabulary: content.vocabulary)
                        }
                    }
                    .modifier(NextStepRow(isNext: id == currentNode))
                    .shifted(Self.zigzag(index))
                    .frame(maxWidth: .infinity)
                    .background(alignment: Self.zigzag(index) > 0 ? .leading : .trailing) {
                        bystander(chapter, step: index, of: steps.count, isOpen: unlocked && level >= index)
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

    /// Whoever stands beside a step, if anyone does. They have a game for you once you've come as far as that step.
    @ViewBuilder private func bystander(_ chapter: Chapter, step: Int, of count: Int, isOpen: Bool) -> some View {
        if let cast = Cast.beside(chapter: chapter.number, step: step, of: count) {
            let game = cast.game(inChapter: chapter.number, listening: Settings.listeningAllowed)
            let spot = "\(chapter.id)-\(step)"
            // Face the path: characters on the right look left.
            PathCharacter(cast: cast, game: game, stars: progress.stars(spot), isOpen: isOpen, mirrored: Self.zigzag(step) <= 0) {
                router.game = GameStart(game: game, cast: cast, spot: spot, chapterID: chapter.id)
            }
            .padding(.horizontal, 30)
        }
    }

    /// The rules the next review takes on.
    private var dueRules: [GrammarPoint] {
        let due = LessonPlanner.duePoints(chapters: chapters, memory: progress.memory, now: .now).prefix(LessonPlanner.reviewRules)
        let points = chapters.flatMap(\.grammarPoints)
        return due.compactMap { id in points.first { $0.id == id } }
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
}

/// A row of the path. The next one leaves room for its bobbing tag, so it doesn't touch the step above, and says where it is.
struct NextStepRow: ViewModifier {
    let isNext: Bool

    func body(content: Content) -> some View {
        content
            .frame(height: JourneyView.row)
            .padding(.top, isNext ? 24 : 0)
            .background {
                if isNext {
                    GeometryReader { geo in
                        Color.clear.preference(key: CurrentNodeY.self, value: geo.frame(in: .named("map")).midY)
                    }
                }
            }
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

/// The chapter in the middle of the scroll view, so that the grammar opens at it.
struct SeenChapter: PreferenceKey {
    static let defaultValue: String? = nil
    static func reduce(value: inout String?, nextValue: () -> String?) {
        value = nextValue() ?? value
    }
}

// MARK: - Games by the path

/// One of the cast beside the path; tap them to play. The game's icon stands below them three times, once per level, and takes on
/// colour with every level you pass. Until you've come that far, they are a shadow.
struct PathCharacter: View {
    let cast: Cast
    let game: MiniGame
    let stars: Int
    let isOpen: Bool
    let mirrored: Bool
    let play: () -> Void

    var body: some View {
        if isOpen {
            Button {
                Haptics.tap()
                SoundFX.shared.play(.tap)
                play()
            } label: {
                figure
                    .contentShape(Rectangle())
                    .overlay(alignment: .bottom) { levels.offset(y: 27) }
            }
            .buttonStyle(PressableStyle())
            .accessibilityLabel("Play \(game.title) with \(cast.name)")
            .accessibilityValue("\(stars) of \(MiniGame.levels) stars")
        } else {
            figure
        }
    }

    private var levels: some View {
        HStack(spacing: 2) {
            ForEach(1...MiniGame.levels, id: \.self) { number in
                Image(systemName: game.symbol)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(number <= stars ? game.color : Theme.muted)
                    .frame(width: 28, height: 24)
            }
        }
        .fixedSize()
    }

    private var figure: some View {
        CharacterView(cast: cast, silhouette: !isOpen, mirrored: mirrored, idle: true)
            // Fleka is a dog, so he comes up to the others' waist or so.
            .characterFrame(cast, height: cast == .fleka ? 128 : 176)
    }
}

// MARK: - Top bar

struct JourneyTopBar: View {
    let chapter: Int
    let openGrammar: () -> Void
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var router: AppRouter

    var body: some View {
        let progress = store.progress
        let today = progress.today(now: .now)
        let streak = progress.currentStreak(now: .now)
        let practised = progress.practisedToday(now: .now)
        HStack(spacing: 0) {
            Button(action: openGrammar) {
                HStack(spacing: 8) {
                    Image("FlagHR").resizable().scaledToFit().frame(width: 34, height: 34)
                    Text("EC \(chapter)").foregroundStyle(Theme.inkSoft)
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityLabel("Croatian, chapter \(chapter). Opens the grammar")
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

/// "UNIT 2 · EC 10–19 / Zagreb → Rab", in the unit's colour, with the grammar on the right.
struct UnitBanner: View {
    let unit: Int
    let name: String
    let chapters: [Chapter]
    let grammar: () -> Void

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
            Button(action: grammar) {
                Image(systemName: "list.bullet.rectangle.portrait.fill")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 70)
                    .frame(maxHeight: .infinity)
            }
            .accessibilityLabel("Grammar for unit \(unit)")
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
                    Text("\(stop.town) · \(chapter.shortTitle)").lineLimit(1)
                }
                .capsLabel(unlocked ? Theme.inkSoft : Theme.muted, size: 15)
                .layoutPriority(1)
                Rectangle().fill(Theme.line).frame(height: 2)
            }
        }
        .buttonStyle(.plain)
        .disabled(chapter.tip == nil)
        .accessibilityLabel("\(stop.town), EC \(chapter.number), \(chapter.shortTitle)")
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
    /// How long the test to get here would be, if the step is locked; nil if there is nothing to test.
    let testSize: () -> (questions: Int, hearts: Int)?
    let start: () -> Void
    @State private var showCard = false

    private var icon: String {
        if status == .locked { return "lock.fill" }
        if status == .done, step.isStory { return "book.fill" }
        if status == .done { return "checkmark" }
        switch step {
        case .learn: return "star.fill"
        case .review: return "arrow.triangle.2.circlepath"
        case let .practice(round): return round == 1 ? "dumbbell.fill" : "trophy.fill"
        case .story: return "book.fill"
        case .yourTurn: return "bubble.left.and.bubble.right.fill"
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
            StepOval(icon: icon, fill: fill, edge: edge, locked: status == .locked, ring: isCurrent)
        }
        .buttonStyle(PressableStyle())
        .overlay(alignment: .top) {
            if isCurrent { StartBubble(text: isFirst && index == 0 ? "Start" : "Next", color: Theme.unitText(chapter.unit)) }
        }
        .onAppear {
            // CI screenshots: -showStep opens the next step's bubble, -showLocked that of the locked step after it.
            let arguments = ProcessInfo.processInfo.arguments
            if (isCurrent && arguments.contains("-showStep")) || (index == 3 && chapter.number == 10 && arguments.contains("-showLocked")) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { showCard = true }
            }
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

/// The raised oval of a step; the next one has a ring around it.
struct StepOval: View {
    let icon: String
    let fill: Color
    let edge: Color
    var locked = false
    var ring = false

    var body: some View {
        ZStack {
            if ring {
                Circle()
                    .stroke(Theme.stone, lineWidth: 8)
                    .frame(width: 96, height: 96)
                Circle()
                    .stroke(fill.opacity(0.55), lineWidth: 8)
                    .frame(width: 96, height: 96)
            }
            Ellipse().fill(edge).frame(width: 72, height: 64).offset(y: 7)
            Ellipse().fill(fill).frame(width: 72, height: 64)
            Image(systemName: icon)
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .foregroundStyle(locked ? Theme.muted : .white)
                .shadow(color: locked ? .clear : edge, radius: 0, y: 2)
        }
        .frame(width: 100, height: 100)
    }
}

/// The review of the rules that are due, in front of the next step. That one stays open, for when you'd rather go on.
struct ReviewButton: View {
    let rules: [GrammarPoint]
    let start: () -> Void
    @State private var showCard = false

    var body: some View {
        Button {
            Haptics.tap()
            SoundFX.shared.play(.tap)
            withoutAnimation { showCard = true }
        } label: {
            StepOval(icon: "arrow.triangle.2.circlepath", fill: Theme.review, edge: Theme.reviewEdge, ring: true)
        }
        .buttonStyle(PressableStyle())
        .overlay(alignment: .top) { StartBubble(text: "Next", color: Theme.tealText) }
        .popover(isPresented: $showCard, arrowEdge: .bottom) {
            card
                .presentationCompactAdaptation(.popover)
                .presentationBackground(Theme.review)
        }
        .onAppear {
            // CI screenshots: -showStep opens the next step's bubble.
            guard ProcessInfo.processInfo.arguments.contains("-showStep") else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { showCard = true }
        }
        .accessibilityLabel("Review: \(title)")
        .accessibilityValue("next")
        .accessibilityHint("Shows details and a start button")
    }

    private var title: String { rules.count == 1 ? "Refresh 1 rule" : "Refresh \(rules.count) rules" }

    private var card: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(Theme.heading(20, relativeTo: .title3))
                .foregroundStyle(.white)
            VStack(alignment: .leading, spacing: 4) {
                ForEach(rules.prefix(3)) { Text("· \($0.title)") }
                if rules.count > 3 { Text("· and \(rules.count - 3) more") }
            }
            .font(Theme.font(15, .semibold, relativeTo: .subheadline))
            .foregroundStyle(Color.white.opacity(0.9))
            .fixedSize(horizontal: false, vertical: true)
            Button("Start") {
                showCard = false
                // Let the bubble close before the lesson covers the screen.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { start() }
            }
            .buttonStyle(ChunkyButtonStyle(.white(Theme.review)))
            .padding(.top, 6)
        }
        .padding(18)
        .frame(width: 300)
    }
}

/// The small "START" tag that bobs above the next step.
struct StartBubble: View {
    let text: String
    let color: Color
    @State private var bob = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        tag
            .offset(y: bob ? -44 : -38)
            .allowsHitTesting(false)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { bob = true }
            }
    }

    private var tag: some View {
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
    let testSize: () -> (questions: Int, hearts: Int)?
    let start: () -> Void

    var body: some View {
        let locked = status == .locked
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(Theme.heading(20, relativeTo: .title3))
                .foregroundStyle(locked ? Theme.ink : .white)
                .fixedSize(horizontal: false, vertical: true)
            Text(detail)
                .font(Theme.font(15, .semibold, relativeTo: .subheadline))
                .foregroundStyle(locked ? Theme.inkSoft : Color.white.opacity(0.88))
                .fixedSize(horizontal: false, vertical: true)
            Button(action: start) { Text(label) }
            .buttonStyle(locked ? ChunkyButtonStyle(.secondary) : ChunkyButtonStyle(.white(Theme.unitFill(chapter.unit))))
            .padding(.top, 6)
        }
        .padding(18)
        .frame(width: 300)
    }

    /// What the step is for, in a few words.
    private var title: String {
        switch step {
        case let .learn(point): return point.goal ?? point.title
        case .review: return "Review"
        case let .practice(round): return round == 1 ? "Mixed practice" : "Write and speak"
        case let .story(story): return story.title
        case .yourTurn: return "Your turn"
        }
    }

    private var detail: String {
        guard status == .locked else {
            if case .yourTurn = step { return "Say or write something of your own." }
            return "Step \(index + 1) of \(count)"
        }
        guard let test = testSize() else { return "Opens once you've read the story." }
        return "Know this already? \(test.questions) questions, \(test.hearts) hearts."
    }

    private var label: String {
        switch status {
        case .done: return isStory ? "Read again" : "Practise again"
        case .open: return isStory ? "Read" : "Start"
        case .locked: return testSize() == nil ? "Read the story" : "Take the test"
        }
    }

    private var isStory: Bool { step.isStory }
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
                    "Collected for EC \(chapter.number) · \(chapter.shortTitle)")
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
