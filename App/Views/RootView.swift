import SwiftUI
import FlekaCore

/// Four tabs (Journey, Practice, Quests, Me), with lessons and games shown full screen above them.
struct RootView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var router: AppRouter
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(Settings.onboarded) private var onboarded = false
    @State private var showOnboarding = false
    @State private var shownPoint: GrammarPoint?
    @State private var shownPointChapter: Chapter?
    @State private var didLaunchHooks = false

    private var progress: CourseProgress { store.progress }

    var body: some View {
        // The bar sits below the tabs: a safeAreaInset on a TabView doesn't reach their scroll views.
        VStack(spacing: 0) {
            TabView(selection: $router.tab) {
                JourneyView()
                    .tag(AppRouter.Tab.journey)
                    .toolbar(.hidden, for: .tabBar)
                PracticeView()
                    .tag(AppRouter.Tab.practice)
                    .toolbar(.hidden, for: .tabBar)
                QuestsView()
                    .tag(AppRouter.Tab.quests)
                    .toolbar(.hidden, for: .tabBar)
                ProfileView()
                    .tag(AppRouter.Tab.me)
                    .toolbar(.hidden, for: .tabBar)
            }
            FlekaTabBar(selection: $router.tab, dots: [
                .practice: dueCount > 0,
                .quests: progress.canOpenChest(now: .now),
            ])
        }
        .fullScreenCover(item: $router.lesson) { plan in
            LessonView(plan: plan, vocabulary: content.vocabulary, progress: progress)
        }
        .fullScreenCover(item: $router.game) { game in
            switch game {
            case .speed: SpeedRoundView()
            case .sort: GenderSortView()
            }
        }
        .fullScreenCover(isPresented: $showOnboarding) {
            OnboardingView { showOnboarding = false }
        }
        .sheet(item: $shownPoint) { point in
            TeachView(point: point, sentence: { shownPointChapter?.sentence($0) }, isReview: true) { shownPoint = nil }
        }
        .onAppear(perform: launch)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Haptics.prepare()
                refreshReminders()
                checkCourse()
            } else if phase == .background {
                shareDeck()
            }
        }
        // A new course waits until the lesson or game is over.
        .onChange(of: content.pending) { _, _ in useNewCourse() }
        .onChange(of: router.lesson?.id) { _, _ in useNewCourse() }
        .onChange(of: router.game) { _, _ in useNewCourse() }
        .onChange(of: showOnboarding) { _, _ in useNewCourse() }
        .onChange(of: store.progress.lastPracticeDay) { _, _ in refreshReminders() }
    }

    private var dueCount: Int {
        LessonPlanner.duePoints(chapters: content.chapters, memory: progress.memory, now: .now).count
    }

    /// The town you're heading for, for the reminder text.
    private var nextTown: String? {
        let chapters = content.chapters
        return progress.next(in: chapters).map { Journey.stop(chapter: $0.chapter.number).town }
    }

    private func refreshReminders() {
        Reminders.reschedule(progress: progress, nextTown: nextTown)
    }

    private func checkCourse() {
        guard !store.isDemo else { return }
        Task { await content.checkForUpdate() }
    }

    private func shareDeck() {
        store.shareDeck(content.chapters, vocabulary: content.vocabulary)
    }

    private func useNewCourse() {
        guard content.pending != nil, router.lesson == nil, router.game == nil, !showOnboarding else { return }
        content.usePending()
        content.hide(store.progress.flags)
        store.backfillStamps(chapters: content.chapters)
    }

    private func launch() {
        guard !didLaunchHooks else { return }
        checkCourse()
        didLaunchHooks = true
        Haptics.prepare()
        store.upgrade(for: content.allChapters)
        content.hide(store.progress.flags)
        store.backfillStamps(chapters: content.chapters)
        shareDeck()
        let arguments = ProcessInfo.processInfo.arguments
        func value(after flag: String) -> String? {
            guard let i = arguments.firstIndex(of: flag), i + 1 < arguments.count else { return nil }
            return arguments[i + 1]
        }
        // New learners get the welcome; people who used earlier builds skip it.
        let screenshot = arguments.contains { $0.hasPrefix("-screenshot") || $0 == "-demoProgress" }
        if arguments.contains("-onboarding") {
            showOnboarding = true
        } else if !onboarded && !screenshot {
            if progress.lessonsDone == 0 { showOnboarding = true } else { onboarded = true }
        }
        // CI screenshots.
        switch value(after: "-tab") {
        case "practice": router.tab = .practice
        case "quests": router.tab = .quests
        case "me": router.tab = .me
        default: break
        }
        if let id = value(after: "-screenshotTeach") {
            for chapter in content.chapters {
                if let point = chapter.grammarPoints.first(where: { $0.id == id }) {
                    shownPointChapter = chapter
                    shownPoint = point
                }
            }
        }
        if arguments.contains("-screenshotLesson") {
            let wanted = value(after: "-screenshotChapter").flatMap(Int.init) ?? 3
            if let chapter = content.chapters.first(where: { $0.number == wanted }) {
                // -screenshotStep takes a number, "story", or "last" for your turn.
                let steps = LessonPlanner.steps(for: chapter)
                let story = steps.firstIndex(where: \.isStory) ?? 0
                let step = value(after: "-screenshotStep").map { $0 == "story" ? story : $0 == "last" ? steps.count - 1 : Int($0) ?? 0 } ?? 0
                router.lesson = .lesson(chapter, step: step, in: content.chapters, progress: store.progress,
                                        vocabulary: content.vocabulary, seed: 1)
            }
        }
        if let id = value(after: "-screenshotItem"), let item = content.chapters.lazy.flatMap(\.exercises).first(where: { $0.id == id }) {
            router.lesson = LessonPlan(kind: .practice, title: "One item", exercises: [item], chapters: content.chapters, chapterID: nil, step: nil)
        }
        if arguments.contains("-screenshotTest") {
            let wanted = value(after: "-screenshotChapter").flatMap(Int.init) ?? 12
            if let chapter = content.chapters.first(where: { $0.number == wanted }) {
                router.lesson = .test(to: chapter, step: 0, in: content.chapters, progress: store.progress, vocabulary: content.vocabulary, seed: 1)
            }
        }
        if arguments.contains("-screenshotSpot"), let spot = progress.weakSpots().first {
            router.lesson = .weakSpot(spot, chapters: content.chapters, progress: progress, vocabulary: content.vocabulary,
                                      analyzer: content.analyzer)
        }
        switch value(after: "-screenshotGame") {
        case "speed": router.game = .speed
        case "sort": router.game = .sort
        default: break
        }
        refreshReminders()
    }
}

/// Icon-only tabs; the selected one sits in an outlined, tinted box.
struct FlekaTabBar: View {
    @Binding var selection: AppRouter.Tab
    var dots: [AppRouter.Tab: Bool] = [:]

    private let tabs: [(tab: AppRouter.Tab, image: String, name: String)] = [
        (.journey, "TabJourney", "Journey"),
        (.practice, "TabPractice", "Practice"),
        (.quests, "TabQuests", "Quests"),
        (.me, "TabMe", "Me"),
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.tab) { item in
                let selected = selection == item.tab
                Button {
                    if selection != item.tab {
                        withAnimation(.spring(response: 0.2, dampingFraction: 0.65)) { selection = item.tab }
                        Haptics.select()
                    }
                } label: {
                    Image(item.image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 34, height: 34)
                        .scaleEffect(selected ? 1.08 : 0.94)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(selected ? Theme.blueTint : Color.clear)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(selected ? Theme.blue.opacity(0.8) : Color.clear, lineWidth: 2)
                        )
                        .overlay(alignment: .topTrailing) {
                            if dots[item.tab] == true {
                                Circle().fill(Theme.red)
                                    .frame(width: 12, height: 12)
                                    .overlay(Circle().strokeBorder(Theme.bg, lineWidth: 2))
                                    .offset(x: -10, y: 4)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.name)
                .accessibilityAddTraits(selected ? [.isSelected, .isButton] : .isButton)
                .accessibilityValue(dots[item.tab] == true ? "new" : "")
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background(Theme.bg.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Rectangle().fill(Theme.line).frame(height: 2) }
    }
}
