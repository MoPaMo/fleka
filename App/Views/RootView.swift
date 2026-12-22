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
        TabView(selection: $router.tab) {
            JourneyView()
                .tabItem { Label("Journey", systemImage: "map.fill") }
                .tag(AppRouter.Tab.journey)
            PracticeView()
                .tabItem { Label("Practice", systemImage: "dumbbell.fill") }
                .tag(AppRouter.Tab.practice)
                .badge(dueCount)
            QuestsView()
                .tabItem { Label("Quests", systemImage: "gift.fill") }
                .tag(AppRouter.Tab.quests)
                .badge(progress.canOpenChest(now: .now) ? Text("!") : nil)
            ProfileView()
                .tabItem { Label("Me", systemImage: "person.crop.circle.fill") }
                .tag(AppRouter.Tab.me)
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
            if phase == .active { refreshReminders() }
        }
        .onChange(of: store.progress.lastPracticeDay) { _, _ in refreshReminders() }
    }

    private var dueCount: Int {
        LessonPlanner.duePoints(chapters: content.chapters, memory: progress.memory, now: .now).count
    }

    /// The town you're heading for, for the reminder text.
    private var nextTown: String? {
        let chapters = content.chapters
        let next = chapters.first { progress.isUnlocked($0, in: chapters) && !progress.isDone($0) }
        return next.map { Journey.stop(chapter: $0.number).town }
    }

    private func refreshReminders() {
        Reminders.reschedule(progress: progress, nextTown: nextTown)
    }

    private func launch() {
        guard !didLaunchHooks else { return }
        didLaunchHooks = true
        store.backfillStamps(chapters: content.chapters)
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
                router.lesson = .lesson(chapter, step: value(after: "-screenshotStep").flatMap(Int.init) ?? 0,
                                        progress: progress, vocabulary: content.vocabulary, seed: 1)
            }
        }
        switch value(after: "-screenshotGame") {
        case "speed": router.game = .speed
        case "sort": router.game = .sort
        default: break
        }
        refreshReminders()
    }
}
