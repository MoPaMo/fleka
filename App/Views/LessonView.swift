import SwiftUI
import FlekaCore

struct LessonView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var model: LessonModel
    @State private var showTip = false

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
        .sheet(isPresented: $showTip) {
            if let point = model.currentPoint {
                TeachView(point: point, sentence: { model.sentence(id: $0) }, isReview: true) { showTip = false }
            }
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
            Button { dismiss() } label: {
                Image(systemName: "xmark").font(.title3.weight(.bold)).foregroundStyle(Theme.muted)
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
        .background(Capsule().fill(Theme.flame).shadow(color: Theme.flame.opacity(0.4), radius: 10, y: 4))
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
                        Text(feedback.title).font(Theme.rounded(.title2))
                            .foregroundStyle(feedback.correct ? Theme.greenDark : Theme.redDark)
                        if let solution = feedback.solution {
                            if !feedback.correct {
                                Text("Correct answer:").font(Theme.rounded(.subheadline, .heavy))
                                    .foregroundStyle(Theme.redDark)
                            }
                            Text(solution).font(Theme.rounded(.title3, .semibold))
                        }
                    }
                }
                ForEach(feedback.lines, id: \.self) { line in
                    Text(rich(line, style: .subheadline)).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(.secondary)
                }
                Button("Continue") { model.next() }
                    .buttonStyle(ChunkyButtonStyle(fill: feedback.correct ? Theme.green : Theme.red,
                                                   edge: feedback.correct ? Theme.greenDark : Theme.redDark))
                    .padding(.top, 4)
            } else {
                HStack(spacing: 12) {
                    if let giveUp {
                        Button("I don't know", action: giveUp)
                            .buttonStyle(OutlineButtonStyle())
                    }
                    Button("Check", action: check)
                        .buttonStyle(ChunkyButtonStyle(fill: Theme.green, edge: Theme.greenDark))
                        .disabled(!canCheck)
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(background.ignoresSafeArea(edges: .bottom))
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: model.phase)
    }

    private var background: Color {
        if case let .feedback(feedback) = model.phase {
            return (feedback.correct ? Theme.green : Theme.red).opacity(0.16)
        }
        return Color(.systemBackground)
    }
}

/// The end of a lesson: confetti, stats, streak, daily goal and quests.
struct FinishView: View {
    @ObservedObject var model: LessonModel
    let done: () -> Void
    @EnvironmentObject var store: ProgressStore
    @State private var outcome: ProgressStore.Outcome?
    @State private var shown = false

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 22) {
                    Mascot(mood: .cheer).frame(height: 170).padding(.top, 30)
                    Text(model.isPerfect ? "Savršeno!" : "Lekcija gotova!").font(Theme.rounded(.largeTitle))
                    Text(subtitle).font(Theme.rounded(.headline, .semibold)).foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        stat("TOTAL XP", "\(model.xp + model.perfectBonus)", Theme.sun)
                        stat(model.isPerfect ? "PERFECT" : "ACCURACY", "\(Int((model.accuracy * 100).rounded()))%", Theme.green)
                        stat("COMBO", "\(model.bestCombo)", Theme.flame)
                    }
                    .opacity(shown ? 1 : 0)
                    .offset(y: shown ? 0 : 20)
                    if let outcome {
                        if outcome.streakExtended {
                            Label("\(outcome.streak) day streak!", systemImage: "flame.fill")
                                .font(Theme.rounded(.title2))
                                .foregroundStyle(Theme.flame)
                        }
                        goalCard(outcome)
                    }
                }
                .padding(24)
            }
            ConfettiView()
        }
        .safeAreaInset(edge: .bottom) {
            Button("Continue", action: done)
                .buttonStyle(ChunkyButtonStyle(fill: Theme.green, edge: Theme.greenDark))
                .padding(20)
                .background(Color(.systemBackground))
        }
        .onAppear {
            guard outcome == nil else { return }
            outcome = store.finish(model)
            SoundFX.shared.play(.finish)
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.3)) { shown = true }
        }
    }

    private var subtitle: String {
        if outcome?.levelUp == true { return "New step unlocked: \(model.plan.title)" }
        return model.plan.title
    }

    private func goalCard(_ outcome: ProgressStore.Outcome) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Daily goal").font(Theme.rounded(.headline))
                Spacer()
                Text("\(min(outcome.todayXP, outcome.goal)) / \(outcome.goal) XP")
                    .font(Theme.rounded(.subheadline, .semibold)).foregroundStyle(.secondary)
            }
            QuestBar(value: Double(outcome.todayXP) / Double(max(1, outcome.goal)), color: Theme.flame)
            ForEach(outcome.quests) { quest in
                HStack(spacing: 10) {
                    Image(systemName: quest.done ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(quest.done ? Theme.green : Theme.muted)
                    Text(quest.title).font(Theme.rounded(.subheadline, .medium))
                    Spacer()
                }
            }
            if outcome.chestReady {
                Label("Chest ready on the home screen!", systemImage: "gift.fill")
                    .font(Theme.rounded(.subheadline, .bold)).foregroundStyle(Theme.violet)
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18).fill(Theme.card))
    }

    private func stat(_ title: String, _ value: String, _ color: Color) -> some View {
        VStack(spacing: 6) {
            Text(title).font(Theme.rounded(.caption, .heavy)).foregroundStyle(.white)
            Text(value).font(Theme.rounded(.title2)).foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color(.systemBackground)))
                .padding(3)
        }
        .padding(.top, 6)
        .background(RoundedRectangle(cornerRadius: 14).fill(color))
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
                    Text(String(format: "EC %02d · %@", chapter.number, chapter.title))
                        .font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.sea)
                    Text(tip.title).font(Theme.rounded(.title))
                    ForEach(tip.paragraphs, id: \.self) { paragraph in
                        Text(rich(paragraph, style: .body)).font(Theme.rounded(.body, .medium))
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
    }
}
