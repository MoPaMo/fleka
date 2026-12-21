import SwiftUI
import FlekaCore

struct LessonView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var model: LessonModel

    init(plan: LessonPlan, vocabulary: Vocabulary, progress: CourseProgress) {
        _model = StateObject(wrappedValue: LessonModel(plan: plan, vocabulary: vocabulary, progress: progress))
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            if model.phase == .finished {
                FinishView(model: model) { dismiss() }
            } else if let point = model.pendingIntro {
                IntroCard(point: point, example: model.example(for: point)) { model.dismissIntro() }
                    .id("intro-\(point.id)")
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
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: model.index)
        .animation(.easeInOut(duration: 0.25), value: model.introducedNow)
        .animation(.easeInOut(duration: 0.25), value: model.seenNow)
    }

    private var topBar: some View {
        HStack(spacing: 14) {
            Button { dismiss() } label: {
                Image(systemName: "xmark").font(.title3.weight(.bold)).foregroundStyle(.secondary)
            }
            LessonProgressBar(value: model.progress)
            if model.combo >= 3 {
                Label("\(model.combo)", systemImage: "flame.fill")
                    .font(Theme.rounded(.headline))
                    .foregroundStyle(Theme.flame)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: model.combo)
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
        case .build?:
            BuildExercise(exercise: exercise, model: model)
        case .translate?, .listen?:
            TypeExercise(exercise: exercise, model: model)
        case .speak?:
            SpeakExercise(exercise: exercise, model: model)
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
                HStack(spacing: 10) {
                    Image(systemName: feedback.correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.title)
                    Text(feedback.title).font(Theme.rounded(.title2))
                }
                .foregroundStyle(feedback.correct ? Theme.greenDark : Theme.redDark)
                if let solution = feedback.solution {
                    Text(solution).font(Theme.rounded(.title3, .semibold))
                }
                ForEach(feedback.lines, id: \.self) { line in
                    Text(line).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(.secondary)
                }
                Button("Continue") { model.next() }
                    .buttonStyle(ChunkyButtonStyle(fill: feedback.correct ? Theme.green : Theme.red,
                                                   edge: feedback.correct ? Theme.greenDark : Theme.redDark))
                    .padding(.top, 4)
            } else {
                HStack(spacing: 12) {
                    if let giveUp {
                        Button("I don't know", action: giveUp)
                            .buttonStyle(ChunkyButtonStyle())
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
            return (feedback.correct ? Theme.green : Theme.red).opacity(0.15)
        }
        return Color(.systemBackground)
    }
}

struct FinishView: View {
    @ObservedObject var model: LessonModel
    let done: () -> Void
    @EnvironmentObject var store: ProgressStore
    @State private var saved = false
    @State private var levelUp = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Mascot(cheering: true).frame(height: 180)
            Text(levelUp ? "Step done!" : "Lekcija gotova!").font(Theme.rounded(.largeTitle))
            if levelUp {
                Text(model.plan.title).font(Theme.rounded(.headline, .semibold)).foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            HStack(spacing: 12) {
                stat("XP", "\(model.xp)", Theme.sun)
                stat("Accuracy", "\(Int((model.accuracy * 100).rounded()))%", Theme.green)
                stat("Best combo", "\(model.bestCombo)", Theme.flame)
            }
            Label("\(store.progress.streak) day streak", systemImage: "flame.fill")
                .font(Theme.rounded(.headline))
                .foregroundStyle(Theme.flame)
            Spacer()
            Button("Continue", action: done)
                .buttonStyle(ChunkyButtonStyle(fill: Theme.green, edge: Theme.greenDark))
        }
        .padding(24)
        .onAppear(perform: save)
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

    private func save() {
        guard !saved else { return }
        saved = true
        levelUp = store.finish(model)
    }
}

struct TipView: View {
    let tip: TipCard
    let chapter: Chapter
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Tip").font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.sea)
                Text(tip.title).font(Theme.rounded(.title))
                ForEach(tip.paragraphs, id: \.self) { paragraph in
                    Text(paragraph).font(Theme.rounded(.body, .regular))
                }
                if let table = tip.table {
                    Grid(alignment: .leading, horizontalSpacing: 28, verticalSpacing: 10) {
                        GridRow {
                            ForEach(table.head, id: \.self) { head in
                                Text(head).font(Theme.rounded(.headline)).foregroundStyle(Theme.sea)
                            }
                        }
                        Divider()
                        ForEach(table.rows.indices, id: \.self) { row in
                            GridRow {
                                ForEach(table.rows[row].indices, id: \.self) { column in
                                    Text(table.rows[row][column]).font(Theme.rounded(.body, .medium))
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemBackground)))
                }
                ForEach(tip.examples ?? [], id: \.self) { id in
                    if let sentence = chapter.sentence(id) {
                        Button {
                            speaker.say(sentence.hr, recording: content.audioURL(for: sentence.id))
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "speaker.wave.2.fill").foregroundStyle(Theme.sea)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(sentence.hr).font(Theme.rounded(.body, .semibold)).foregroundStyle(.primary)
                                    Text(sentence.en).font(Theme.rounded(.subheadline, .regular)).foregroundStyle(.secondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                Button("Let's go") { dismiss() }
                    .buttonStyle(ChunkyButtonStyle(fill: Theme.green, edge: Theme.greenDark))
                    .padding(.top, 8)
            }
            .padding(24)
        }
    }
}
