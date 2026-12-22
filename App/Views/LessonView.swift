import SwiftUI
import FlekaCore

struct LessonView: View {
    @Environment(\.dismiss) private var dismiss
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
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: model.index)
        .animation(.easeInOut(duration: 0.25), value: model.introducedNow)
        .animation(.easeInOut(duration: 0.25), value: model.seenNow)
        .animation(.spring(response: 0.4, dampingFraction: 0.6), value: model.comboBanner)
        .background(Theme.sand.ignoresSafeArea())
        .sheet(isPresented: $showTip) {
            if let point = model.currentPoint {
                TeachView(point: point, sentence: { model.sentence(id: $0) }, isReview: true) { showTip = false }
            }
        }
        .confirmationDialog("End this lesson?", isPresented: $confirmQuit, titleVisibility: .visible) {
            Button("End lesson", role: .destructive) { dismiss() }
            Button("Keep learning", role: .cancel) {}
        } message: {
            Text("You'll lose the progress you've made in it.")
        }
    }

    private func close() {
        if model.index > 0 || model.isShowingFeedback || !model.introducedNow.isEmpty {
            confirmQuit = true
        } else {
            dismiss()
        }
    }

    @ViewBuilder private var content: some View {
        if model.phase == .finished {
            FinishView(model: model) { dismiss() }
        } else if let point = model.pendingTeach {
            TeachView(point: point, sentence: { model.sentence(id: $0) }) { model.finishTeaching() }
                .id("teach-\(point.id)")
                .transition(.opacity)
        } else if !model.pendingWords.isEmpty {
            NewWordsCard(words: model.pendingWords) { model.dismissWords() }
                .id("words-\(model.pendingWords.map(\.lemma).joined(separator: "-"))")
                .transition(.opacity)
        } else if let exercise = model.current {
            ExerciseHost(exercise: exercise, model: model)
                .id("\(exercise.id)#\(model.index)")
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                        removal: .move(edge: .leading).combined(with: .opacity)))
        }
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            Button { close() } label: {
                Image(systemName: "xmark").font(.title3.weight(.bold)).foregroundStyle(Theme.inkSoft)
                    .frame(width: 32, height: 32)
            }
            .accessibilityLabel("Close lesson")
            LessonProgressBar(value: model.progress)
            if model.combo >= 3 {
                Label("\(model.combo)", systemImage: "flame.fill")
                    .font(Theme.rounded(.headline))
                    .foregroundStyle(Theme.flame)
                    .transition(.scale.combined(with: .opacity))
            }
            if model.currentPoint?.teach != nil && model.pendingTeach == nil {
                Button { showTip = true } label: {
                    Image(systemName: "lightbulb.fill").font(.title3).foregroundStyle(Theme.sun)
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
            Text("\(count) in a row").font(Theme.rounded(.subheadline, .semibold)).opacity(0.85)
        }
        .font(Theme.rounded(.title3))
        .foregroundStyle(.white)
        .padding(.horizontal, 18)
        .padding(.vertical, 10)
        .background(Capsule().fill(Theme.terracottaFill).shadow(color: Theme.terracotta.opacity(0.4), radius: 10, y: 4))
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
        case .meaning?:
            MeaningExercise(exercise: exercise, model: model)
        case .build?:
            BuildExercise(exercise: exercise, model: model, listening: false)
        case .hear?:
            BuildExercise(exercise: exercise, model: model, listening: true)
        case .translate?, .listen?:
            TypeExercise(exercise: exercise, model: model)
        case .speak?:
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

/// The bottom bar: "Check" while answering, then the verdict and "Continue".
struct CheckBar: View {
    @ObservedObject var model: LessonModel
    let canCheck: Bool
    var giveUp: (() -> Void)? = nil
    let check: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if case let .feedback(feedback) = model.phase {
                HStack(alignment: .top, spacing: 12) {
                    Mascot(mood: feedback.correct ? .happy : .oops).frame(width: 54, height: 54)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(feedback.title).font(Theme.display(26, relativeTo: .title2))
                            .foregroundStyle(feedback.correct ? Theme.greenDark : Theme.redDark)
                        if let solution = feedback.solution {
                            if !feedback.correct {
                                Text("Correct answer:").font(Theme.rounded(.subheadline, .heavy))
                                    .foregroundStyle(Theme.redDark)
                            }
                            Text(solution).font(Theme.rounded(.title3, .semibold)).foregroundStyle(Theme.ink)
                        }
                    }
                }
                ForEach(feedback.lines, id: \.self) { line in
                    Text(rich(line, style: .subheadline)).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                }
                Button("Continue") { model.next() }
                    .buttonStyle(ChunkyButtonStyle(fill: feedback.correct ? Theme.oliveFill : Theme.coralFill,
                                                   edge: feedback.correct ? Theme.oliveFillEdge : Theme.coralFillEdge))
                    .padding(.top, 4)
            } else {
                HStack(spacing: 12) {
                    if let giveUp {
                        Button("I don't know", action: giveUp)
                            .buttonStyle(OutlineButtonStyle())
                    }
                    Button("Check", action: check)
                        .buttonStyle(ChunkyButtonStyle())
                        .disabled(!canCheck)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(background.ignoresSafeArea(edges: .bottom))
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: model.phase)
        .onChange(of: model.phase) { _, phase in
            if case let .feedback(feedback) = phase {
                let answer = feedback.solution.map { String($0.characters) } ?? ""
                AccessibilityNotification.Announcement(feedback.correct ? "\(feedback.title) \(answer)"
                                                       : "Not quite. Correct answer: \(answer)").post()
            }
        }
    }

    private var background: Color {
        if case let .feedback(feedback) = model.phase {
            return feedback.correct ? Theme.olive.opacity(0.16) : Theme.coral.opacity(0.16)
        }
        return Theme.sand
    }
}

/// The end of a lesson: confetti and stats, then whatever you earned (level, stamp, badges),
/// the daily goal and quests, and the mistakes to read through once more.
struct FinishView: View {
    @ObservedObject var model: LessonModel
    let done: () -> Void
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var router: AppRouter
    @State private var outcome: ProgressStore.Outcome?
    @State private var shown = false

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 18) {
                    Mascot(mood: .cheer).frame(height: 160).padding(.top, 24)
                    Text(model.isPerfect ? "Savršeno!" : "Lekcija gotova!")
                        .font(Theme.display(36, relativeTo: .largeTitle))
                        .foregroundStyle(Theme.ink)
                    Text(subtitle).font(Theme.rounded(.headline, .semibold)).foregroundStyle(Theme.inkSoft)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        BigStat(title: "XP", value: "+\(model.xp + model.perfectBonus)", color: Theme.sunDark)
                        BigStat(title: model.isPerfect ? "PERFECT" : "ACCURACY", value: "\(Int((model.accuracy * 100).rounded()))%",
                                color: Theme.oliveFill)
                        BigStat(title: "COMBO", value: "\(model.bestCombo)", color: Theme.terracottaFill)
                    }
                    .opacity(shown ? 1 : 0)
                    .offset(y: shown ? 0 : 20)
                    if let outcome {
                        if let number = outcome.stampChapter, let chapter = model.plan.chapters.first(where: { $0.number == number }) {
                            StampReveal(chapter: chapter)
                        }
                        if outcome.leveledUp { LevelUpCard(level: outcome.levelAfter) }
                        if outcome.streakExtended {
                            Label("\(outcome.streak) day streak!", systemImage: "flame.fill")
                                .font(Theme.rounded(.title3))
                                .foregroundStyle(Theme.terracotta)
                        }
                        if !outcome.unlocks.isEmpty { UnlockList(unlocks: outcome.unlocks) }
                        if let monthly = outcome.monthly { MonthlyBadgeCard(challenge: monthly) }
                        goalCard(outcome)
                    }
                    if !model.missedItems.isEmpty { MissedList(items: model.missedItems) }
                }
                .padding(24)
            }
            ConfettiView()
        }
        .background(Theme.sand.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            Button("Continue", action: done)
                .buttonStyle(ChunkyButtonStyle())
                .padding(20)
                .background(Theme.sand)
        }
        .onAppear {
            guard outcome == nil else { return }
            outcome = store.finish(model)
            SoundFX.shared.play(.finish)
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3)) { shown = true }
            AccessibilityNotification.Announcement("Lesson complete. \(model.xp + model.perfectBonus) XP").post()
        }
    }

    private var subtitle: String {
        if outcome?.stepUnlocked == true, model.plan.kind == .lesson { return "Step done: \(model.plan.title)" }
        return model.plan.title
    }

    private func goalCard(_ outcome: ProgressStore.Outcome) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Daily goal").font(Theme.rounded(.headline)).foregroundStyle(Theme.ink)
                Spacer()
                Text("\(min(outcome.todayXP, outcome.goal)) / \(outcome.goal) XP")
                    .font(Theme.rounded(.subheadline, .semibold)).foregroundStyle(Theme.inkSoft)
            }
            QuestBar(value: Double(outcome.todayXP) / Double(max(1, outcome.goal)), color: Theme.sun)
            ForEach(outcome.quests) { quest in
                HStack(spacing: 10) {
                    Image(systemName: quest.done ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(quest.done ? Theme.olive : Theme.inkSoft)
                    Text(quest.title).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.ink)
                    Spacer()
                }
            }
            if outcome.chestReady {
                Button {
                    router.tab = .quests
                    done()
                } label: {
                    Label("Your chest is ready in Quests", systemImage: "gift.fill")
                        .font(Theme.rounded(.subheadline, .bold)).foregroundStyle(Theme.lavender)
                }
                .buttonStyle(.plain)
            }
        }
        .paperCard()
    }
}

/// A chapter's summary card, from the guidebook.
struct TipView: View {
    let tip: TipCard
    let chapter: Chapter
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("\(Journey.stop(chapter: chapter.number).town.uppercased()) · EC \(chapter.number) · \(chapter.title.uppercased())")
                        .font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.sea)
                    Text(tip.title).font(Theme.display(30, relativeTo: .title)).foregroundStyle(Theme.ink)
                    ForEach(tip.paragraphs, id: \.self) { paragraph in
                        Text(rich(paragraph, style: .body)).font(Theme.rounded(.body, .medium)).foregroundStyle(Theme.ink)
                    }
                    if let table = tip.table {
                        TeachTable(rows: [table.head] + table.rows, header: true)
                    }
                    ForEach(tip.examples ?? [], id: \.self) { id in
                        if let sentence = chapter.sentence(id) {
                            ExampleRow(sentence: sentence)
                        }
                    }
                }
                .padding(24)
            }
            Button("Close") { dismiss() }
                .buttonStyle(ChunkyButtonStyle())
                .padding(20)
        }
        .background(Theme.sand.ignoresSafeArea())
    }
}
