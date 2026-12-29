import SwiftUI
import FlekaCore

struct LessonView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: ProgressStore
    @StateObject private var model: LessonModel
    @State private var showTip = false
    @State private var confirmQuit = false

    init(plan: LessonPlan, vocabulary: Vocabulary, progress: CourseProgress) {
        _model = StateObject(wrappedValue: LessonModel(plan: plan, vocabulary: vocabulary, progress: progress))
    }

    var body: some View {
        ZStack(alignment: .top) {
            VStack(spacing: 0) {
                if model.phase != .finished { topBar }
                content
            }
            if let combo = model.comboBanner {
                ComboBanner(count: combo)
                    .padding(.top, 70)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                            withAnimation { model.comboBanner = nil }
                        }
                    }
            }
        }
        .animation(.spring(response: 0.24, dampingFraction: 0.9), value: model.index)
        .animation(.easeOut(duration: 0.16), value: model.shownBites)
        .animation(.easeOut(duration: 0.16), value: model.seenNow)
        .animation(.easeOut(duration: 0.16), value: model.showsReminder)
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: model.comboBanner)
        .background(Theme.bg.ignoresSafeArea())
        .onAppear { Haptics.prepare() }
        .sheet(isPresented: $showTip) {
            if let point = model.currentPoint {
                TeachView(point: point, sentence: { model.sentence(id: $0) }, isReview: true) { showTip = false }
            }
        }
        .confirmationDialog(model.isTest ? "End this test?" : "End this lesson?", isPresented: $confirmQuit, titleVisibility: .visible) {
            Button(model.isTest ? "End test" : "End lesson", role: .destructive) { dismiss() }
            Button("Keep going", role: .cancel) {}
        } message: {
            Text(model.isTest ? "You can take it again whenever you like." : "You'll lose the progress you've made in it.")
        }
    }

    private func close() {
        if model.index > 0 || model.storyLine > 0 || model.written > 0 || model.isShowingFeedback || !model.shownBites.isEmpty {
            confirmQuit = true
        } else {
            dismiss()
        }
    }

    @ViewBuilder private var content: some View {
        if model.phase == .finished {
            FinishView(model: model) { dismiss() }
        } else if model.showsReminder, let key = model.plan.spotKey, let info = SpotInfo(key: key, chapters: model.plan.chapters) {
            SpotReminder(info: info, errors: store.progress.errors(for: key, limit: 2), sentence: { model.sentence(id: $0) }) {
                model.finishReminder()
            }
            .transition(.opacity)
        } else if let story = model.plan.story {
            StoryView(story: story, model: model)
        } else if let tasks = model.plan.tasks, let chapter = model.plan.chapter {
            YourTurnView(tasks: tasks, chapter: chapter, model: model)
        } else if let teaching = model.pendingTeach {
            TeachView(point: teaching.point, bite: teaching, sentence: { model.sentence(id: $0) }) { model.finishTeaching() }
                .id("teach-\(teaching.point.id)-\(teaching.bite)")
                .transition(.opacity)
        } else if !model.pendingWords.isEmpty {
            NewWordsCard(words: model.pendingWords) { model.dismissWords() }
                .id("words-\(model.pendingWords.map(\.lemma).joined(separator: "-"))")
                .transition(.opacity)
        } else if let exercise = model.current {
            ExerciseHost(exercise: exercise, model: model)
                .environment(\.comeback, model.comeback)
                .id("\(exercise.id)#\(model.index)")
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                        removal: .move(edge: .leading).combined(with: .opacity)))
        }
    }

    private var topBar: some View {
        HStack(spacing: 16) {
            Button { close() } label: {
                Image(systemName: "xmark").font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.muted)
                    .frame(width: 32, height: 32)
            }
            .accessibilityLabel("Close lesson")
            LessonProgressBar(value: model.progress)
            if let hearts = model.hearts {
                HStack(spacing: 4) {
                    Image(systemName: "heart.fill")
                    Text("\(hearts)").contentTransition(.numericText())
                }
                .font(Theme.font(18, .heavy, relativeTo: .headline))
                .foregroundStyle(Theme.redText)
                .accessibilityLabel(hearts == 1 ? "1 heart left" : "\(hearts) hearts left")
            } else if model.combo >= 3 {
                HStack(spacing: 3) {
                    Image(systemName: "flame.fill")
                    Text("\(model.combo)")
                }
                .font(Theme.font(17, .heavy, relativeTo: .headline))
                .foregroundStyle(Theme.orangeText)
                .transition(.scale.combined(with: .opacity))
                .accessibilityLabel("\(model.combo) in a row")
            }
            if model.currentPoint?.teach != nil && model.pendingTeach == nil && !model.isTest {
                Button {
                    model.openRule()
                    showTip = true
                } label: {
                    Image(systemName: "lightbulb.fill").font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.gold)
                }
                .accessibilityLabel("Show the grammar again")
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: model.combo)
    }
}

/// "5 in a row!" for a moment.
struct ComboBanner: View {
    let count: Int

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "flame.fill")
            Text("\(count) u nizu!")
            Text("\(count) in a row").font(Theme.font(15, .bold, relativeTo: .subheadline)).opacity(0.9)
        }
        .font(Theme.font(19, .heavy, relativeTo: .title3))
        .foregroundStyle(.white)
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(Capsule().fill(Theme.orange).shadow(color: Theme.orangeEdge, radius: 0, y: 4))
    }
}

/// Picks the view for an exercise kind.
struct ExerciseHost: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel

    var body: some View {
        switch exercise.type {
        case .pickForm?, .chips?:
            ChoiceExercise(exercise: exercise, model: model)
        case .fill?:
            FillExercise(exercise: exercise, model: model)
        case .meaning?, .heard?, .ask?:
            MeaningExercise(exercise: exercise, model: model)
        case .pickSentence?:
            SentenceChoiceExercise(exercise: exercise, model: model)
        case .picture?:
            PictureExercise(exercise: exercise, model: model)
        case .build?:
            BuildExercise(exercise: exercise, model: model, listening: false)
        case .hear?:
            BuildExercise(exercise: exercise, model: model, listening: true)
        case .translate?, .listen?:
            TypeExercise(exercise: exercise, model: model)
        case .speak?, .say?:
            SpeakExercise(exercise: exercise, model: model)
        case .match?:
            MatchExercise(exercise: exercise, model: model)
        case .spot?:
            SpotExercise(exercise: exercise, model: model)
        default:
            UnsupportedExercise(model: model)
        }
    }
}

/// The bottom bar: "Check" while answering, then a tinted panel with the verdict and "Continue".
struct CheckBar: View {
    @ObservedObject var model: LessonModel
    let canCheck: Bool
    /// Tapping an answer checks it, so there's no Check button.
    var autoCheck = false
    var giveUp: (() -> Void)? = nil
    let check: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if case let .feedback(feedback) = model.phase {
                let accent = feedback.correct ? Theme.greenText : Theme.redText
                HStack(spacing: 12) {
                    Image(systemName: feedback.correct ? "checkmark" : "xmark")
                        .font(.system(size: 18, weight: .black))
                        .foregroundStyle(feedback.correct ? Theme.onGreen : Color.white)
                        .frame(width: 34, height: 34)
                        .background(Circle().fill(feedback.correct ? Theme.green : Theme.red))
                    Text(feedback.correct ? feedback.title : "Not quite")
                        .font(Theme.heading(24, relativeTo: .title2))
                        .foregroundStyle(accent)
                    Spacer()
                    FlagButton(model: model, color: accent)
                }
                if let solution = feedback.solution {
                    VStack(alignment: .leading, spacing: 4) {
                        if !feedback.correct {
                            Text("Correct solution:").font(Theme.font(17, .heavy, relativeTo: .headline)).foregroundStyle(accent)
                        }
                        Text(solution).font(Theme.font(18, .medium, relativeTo: .body)).foregroundStyle(accent)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                ForEach(feedback.lines, id: \.self) { line in
                    Text(rich(line, accent: accent, style: .subheadline))
                        .font(Theme.font(16, .medium, relativeTo: .subheadline))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if model.isCurrentFlagged {
                    Text(FlagButton.thanks)
                        .font(Theme.font(16, .bold, relativeTo: .subheadline))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } else if model.isCurrentReported {
                    Text(FlagButton.reported)
                        .font(Theme.font(16, .bold, relativeTo: .subheadline))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !feedback.correct { ExplainButton(model: model) }
                Button(feedback.correct ? "Continue" : "Got it") { model.next() }
                    .buttonStyle(ChunkyButtonStyle(feedback.correct ? .primary : .danger))
                    .padding(.top, 2)
            } else {
                HStack(spacing: 12) {
                    if let giveUp {
                        Button("I don't know", action: giveUp)
                            .buttonStyle(OutlineButtonStyle(text: Theme.inkSoft))
                            .disabled(autoCheck && canCheck)
                    }
                    if !autoCheck {
                        Button("Check", action: check)
                            .buttonStyle(ChunkyButtonStyle())
                            .disabled(!canCheck)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 18)
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(background.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            if !model.isShowingFeedback { Rectangle().fill(Theme.line).frame(height: 2) }
        }
        .animation(.spring(response: 0.2, dampingFraction: 0.85), value: model.phase)
        .onChange(of: model.phase) { _, phase in
            if case let .feedback(feedback) = phase {
                let answer = feedback.solution.map { String($0.characters) } ?? ""
                AccessibilityNotification.Announcement(feedback.correct ? "\(feedback.title) \(answer)"
                                                       : "Not quite. Correct solution: \(answer)").post()
            }
        }
    }

    private var background: Color {
        if case let .feedback(feedback) = model.phase {
            return feedback.correct ? Theme.greenTint : Theme.redTint
        }
        return Theme.bg
    }
}

// MARK: - The end of a lesson

/// After a lesson, one page per thing to celebrate: the lesson, the streak, a new stamp, a new level,
/// achievements, and the quests that moved. Each has a Continue button.
struct FinishView: View {
    @ObservedObject var model: LessonModel
    let done: () -> Void
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var router: AppRouter
    @EnvironmentObject var content: ContentStore
    @State private var outcome: ProgressStore.Outcome?
    @State private var pages: [Page] = [.lesson]
    @State private var index = 0
    @State private var showMistakes = false

    enum Page: Hashable {
        case lesson, spots, streak, stamp(Int), level, unlocks, quests

        var name: String {
            switch self {
            case .lesson: "lesson"
            case .spots: "spots"
            case .streak: "streak"
            case .stamp: "stamp"
            case .level: "level"
            case .unlocks: "unlocks"
            case .quests: "quests"
            }
        }
    }

    /// The weak spot this lesson practised, if it isn't fixed yet.
    private var practisedSpot: WeakSpot? {
        model.plan.spotKey.flatMap { key in store.progress.weakSpots().first { $0.key == key } }
    }

    /// The weak spots a mixed session practised and that aren't fixed yet.
    private var mixedSpots: [WeakSpot] {
        store.progress.weakSpots().filter { model.plan.spotKeys.contains($0.key) }
    }

    private var page: Page { pages[min(index, pages.count - 1)] }
    /// What the lesson brought, with the extra for rules you still knew.
    private var earned: Int { model.xp + (outcome.map { CourseProgress.bonus(for: $0.kept) } ?? 0) }

    var body: some View {
        ZStack {
            ScrollView {
                pageContent
                    .padding(24)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 560)
            }
            .id(index)
            .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            if page == .lesson && !(model.isTest && !model.testPassed) { ConfettiView() }
        }
        .animation(.easeInOut(duration: 0.3), value: index)
        .background(Theme.bg.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) { buttons }
        .sheet(isPresented: $showMistakes) { MistakesSheet(items: model.missedItems) }
        .onAppear(perform: book)
    }

    private func book() {
        guard outcome == nil else { return }
        let booked = store.finish(model)
        outcome = booked
        var list: [Page] = [.lesson]
        if practisedSpot != nil || !mixedSpots.isEmpty || !booked.fixedSpots.isEmpty || !booked.foundSpots.isEmpty { list.append(.spots) }
        if booked.streakExtended { list.append(.streak) }
        if let chapter = booked.stampChapter { list.append(.stamp(chapter)) }
        if booked.leveledUp { list.append(.level) }
        if !booked.unlocks.isEmpty { list.append(.unlocks) }
        // Only for a quest you've just finished: a bar that moved a little isn't worth another tap.
        let done = zip(booked.quests, booked.questsBefore).contains { $0.done && !$1.done }
        if done { list.append(.quests) }
        pages = list
        // CI screenshots: -finishPage opens a page by number or name (streak, stamp, level, unlocks, quests).
        let arguments = ProcessInfo.processInfo.arguments
        if let flag = arguments.firstIndex(of: "-finishPage"), flag + 1 < arguments.count {
            let value = arguments[flag + 1]
            if let n = Int(value) {
                index = min(max(n, 0), list.count - 1)
            } else if let found = list.firstIndex(where: { $0.name == value }) {
                index = found
            }
        }
        if model.isTest && !model.testPassed {
            Haptics.tap()
            AccessibilityNotification.Announcement("Test not passed yet.").post()
            return
        }
        SoundFX.shared.play(.finish)
        Haptics.celebrate()
        AccessibilityNotification.Announcement("\(model.isTest ? "Test passed" : "Lesson complete"). \(earned) XP").post()
    }

    @ViewBuilder private var pageContent: some View {
        switch page {
        case .lesson: if model.isTest { testPage } else { lessonPage }
        case .spots:
            SpotsPage(fixed: outcome?.fixedSpots ?? [], found: outcome?.foundSpots ?? [], practised: practisedSpot,
                      mixed: mixedSpots, chapters: content.chapters)
        case .streak: StreakPage(streak: outcome?.streak ?? 0, progress: store.progress)
        case let .stamp(number):
            if let chapter = model.plan.chapters.first(where: { $0.number == number }) {
                StampReveal(chapter: chapter)
            }
        case .level:
            if let outcome { LevelUpPage(level: outcome.levelAfter) }
        case .unlocks:
            if let outcome { UnlocksPage(unlocks: outcome.unlocks) }
        case .quests:
            if let outcome {
                QuestProgressPage(quests: outcome.quests, before: outcome.questsBefore, chestReady: outcome.chestReady)
            }
        }
    }

    private var lessonPage: some View {
        VStack(spacing: 22) {
            Spacer(minLength: 10)
            Mascot(mood: model.isPerfect ? .love : .cheer).frame(height: 210)
            VStack(spacing: 10) {
                Text(model.isPerfect ? "Savršeno!" : "Lekcija gotova!")
                    .font(Theme.heading(32, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.goldText)
                Text(subtitle)
                    .font(Theme.font(19, .medium, relativeTo: .title3))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
            }
            HStack(spacing: 12) {
                BigStat(title: "Total XP", value: "\(earned)", icon: "bolt.fill",
                        color: Theme.gold, text: Theme.goldText)
                if model.plan.tasks == nil {
                    BigStat(title: model.isPerfect ? "Perfect" : "Accuracy", value: "\(Int((model.accuracy * 100).rounded()))%",
                            icon: "scope", color: Theme.green, text: Theme.greenText)
                }
                BigStat(title: "Time", value: model.elapsedText(), icon: "stopwatch.fill", color: Theme.blue,
                        text: Theme.blueText)
            }
            if let kept = outcome?.kept, !kept.isEmpty { KeptCard(kept: kept, chapters: content.chapters) }
            if let point = model.plan.learnedPoint { RecapCard(point: point, words: model.learnedWords) }
            if model.plan.reviewed != nil || model.plan.kind == .review { RulesCard(results: model.ruleResults) }
            Spacer(minLength: 10)
        }
    }

    private var testPage: some View {
        let passed = model.testPassed
        return VStack(spacing: 22) {
            Spacer(minLength: 10)
            Mascot(mood: passed ? .cheer : .oops).frame(height: 190)
            VStack(spacing: 10) {
                Text(passed ? "Položeno!" : "Još ne!")
                    .font(Theme.heading(32, relativeTo: .largeTitle))
                    .foregroundStyle(passed ? Theme.goldText : Theme.ink)
                Text(passed ? "Test passed. Your journey goes on in \(model.plan.target.map { Journey.stop(chapter: $0.number).town } ?? "the next town")."
                     : "That was your last heart. Learn the steps in between, or try again with other questions.")
                    .font(Theme.font(19, .medium, relativeTo: .title3))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            RulesCard(results: model.ruleResults)
            Spacer(minLength: 10)
        }
    }

    private var subtitle: String {
        if let story = model.plan.story { return "You've read “\(story.title)”." }
        if model.plan.tasks != nil { return "You said something of your own." }
        if model.plan.learnedPoint?.goal != nil { return "One more thing you can say." }
        if let range = model.plan.reviewed { return "EC \(range.lowerBound) to \(range.upperBound), repeated." }
        if model.plan.kind == .lesson { return "You finished \(model.plan.title)." }
        return model.plan.title
    }

    private var buttons: some View {
        HStack(spacing: 12) {
            if page == .lesson && !model.missedItems.isEmpty {
                Button("Review") { showMistakes = true }
                    .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
            }
            if page == .quests, outcome?.chestReady == true {
                Button("Open chest") {
                    router.tab = .quests
                    done()
                }
                .buttonStyle(OutlineButtonStyle(text: Theme.purpleText))
            }
            Button("Continue") {
                if index < pages.count - 1 { index += 1 } else { done() }
            }
            .buttonStyle(ChunkyButtonStyle())
        }
        .padding(20)
        .background(Theme.bg)
    }
}

/// Rules from a week ago or more that you still knew.
struct KeptCard: View {
    let kept: [Recall]
    let chapters: [Chapter]

    private var text: String {
        guard let longest = kept.max(by: { $0.gap < $1.gap }) else { return "" }
        let title = chapters.lazy.flatMap(\.grammarPoints).first { $0.id == longest.point }?.title ?? "a rule"
        let bonus = "+\(CourseProgress.bonus(for: kept)) XP."
        if kept.count == 1 { return "You still knew “\(title)” after \(longest.gap) days. \(bonus)" }
        return "You still knew \(kept.count) rules after a week or more, “\(title)” even after \(longest.gap) days. \(bonus)"
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: "brain.head.profile").font(.title3).foregroundStyle(Theme.purpleText)
            Text(text).font(Theme.font(17, .semibold, relativeTo: .body)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .accessibilityElement(children: .combine)
    }
}

/// After a review or a test: which rules are solid, and which need another look.
struct RulesCard: View {
    let results: (solid: [GrammarPoint], shaky: [GrammarPoint])

    var body: some View {
        let solid = results.solid.count, shaky = results.shaky
        VStack(alignment: .leading, spacing: 12) {
            if solid > 0 {
                row("checkmark.circle.fill", Theme.greenText, solid == 1 ? "1 rule is solid" : "\(solid) rules are solid", weight: .bold)
            }
            if !shaky.isEmpty {
                Text("Another look").capsLabel(Theme.orangeText, size: 13)
                ForEach(shaky.prefix(5)) { point in
                    row("arrow.triangle.2.circlepath", Theme.orangeText, point.title, weight: .semibold)
                }
                if shaky.count > 5 {
                    Text("and \(shaky.count - 5) more").font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .opacity(solid + shaky.count == 0 ? 0 : 1)
        .accessibilityElement(children: .combine)
    }

    private func row(_ icon: String, _ color: Color, _ text: String, weight: Font.Weight) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: icon).font(.system(size: 16, weight: .bold)).foregroundStyle(color)
            Text(text).font(Theme.font(17, weight, relativeTo: .body)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// What you take away from a learn step: what you can do now, the rule in a line, and the new words.
struct RecapCard: View {
    let point: GrammarPoint
    let words: [Word]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let goal = point.goal {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: "checkmark.circle.fill").font(.title3).foregroundStyle(Theme.greenText)
                    Text("You can now \(goal.prefix(1).lowercased() + goal.dropFirst())")
                        .font(Theme.font(18, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if let rule = point.rule {
                Text(rich(rule, style: .subheadline)).font(Theme.font(16, .medium, relativeTo: .subheadline))
                    .foregroundStyle(Theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !words.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(words, id: \.lemma) { word in
                        Text(word.name).font(Theme.font(15, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.purpleText)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().strokeBorder(Theme.purple.opacity(0.5), lineWidth: 2))
                    }
                }
                .accessibilityLabel("New words: " + words.map(\.name).joined(separator: ", "))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}

/// The mistakes from a lesson with their right answers.
struct MistakesSheet: View {
    let items: [LessonModel.MissedItem]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(items) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            if !item.question.isEmpty {
                                Text(item.question).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                            }
                            Text(item.answer).font(Theme.font(19, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                        }
                        .card()
                        .accessibilityElement(children: .combine)
                    }
                    Text("They come back in your reviews, from tomorrow on.")
                        .font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                }
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Review")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
    }
}

/// A chapter to read in one go, from the path or the grammar page: its summary, then every card with all its details.
struct TipView: View {
    let tip: TipCard
    let chapter: Chapter
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    Text("\(Journey.stop(chapter: chapter.number).town) · EC \(chapter.number) · \(chapter.shortTitle)")
                        .capsLabel(Theme.unitText(chapter.unit), size: 14)
                    Text(tip.title).font(Theme.heading(28, relativeTo: .title)).foregroundStyle(Theme.ink)
                    ForEach(tip.paragraphs, id: \.self) { paragraph in
                        Text(rich(paragraph, style: .body)).font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let table = tip.table {
                        TeachTable(rows: [table.head] + table.rows, header: true)
                    }
                    if let examples = tip.examples, !examples.isEmpty {
                        VStack(spacing: 0) {
                            ForEach(examples, id: \.self) { id in
                                if let sentence = chapter.sentence(id) {
                                    ExampleRow(sentence: sentence)
                                }
                            }
                        }
                        .card(padding: 4)
                    }
                    GrammarLinks(topics: content.grammar.topics(for: chapter.id))
                    ForEach(chapter.grammarPoints) { point in
                        Text(point.title).font(Theme.heading(24, relativeTo: .title2)).foregroundStyle(Theme.unitText(chapter.unit))
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 22)
                            .accessibilityAddTraits(.isHeader)
                        ForEach(Array((point.teach ?? []).enumerated()), id: \.offset) { _, card in
                            ReadCard(card: card, chapter: chapter)
                        }
                    }
                }
                .padding(24)
            }
            Button("Close") { dismiss() }
                .buttonStyle(ChunkyButtonStyle())
                .padding(20)
        }
        .background(Theme.bg.ignoresSafeArea())
    }
}

/// A teaching card as part of a page to read: no question, no buttons.
private struct ReadCard: View {
    let card: TeachCard
    let chapter: Chapter
    @AppStorage(Settings.german) private var german = true

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let title = card.title {
                Text(title).font(Theme.font(19, .heavy, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            ForEach(card.text, id: \.self) { line in
                Text(rich(line)).font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let rows = card.table, !rows.isEmpty { TeachTable(rows: rows) }
            ForEach(card.examples ?? [], id: \.self) { id in
                if let sentence = chapter.sentence(id) { ExampleRow(sentence: sentence).card(padding: 4) }
            }
            if german, let compare = card.compare { CompareLine(text: compare) }
            DetailParts(parts: card.more ?? []).padding(.top, 8)
        }
        .padding(.bottom, 10)
    }
}
