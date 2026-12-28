import SwiftUI
import FlekaCore

/// "Beat the clock": a few questions, and all of them have to be right in time. What you miss comes back at the end.
struct SprintGame: View {
    let level: GameLevel
    let lexicon: FormLexicon
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    /// What's still to get right, the question on screen first.
    @State private var queue: [Exercise]
    @State private var cleared = 0
    /// Goes up with every question, also when one comes back.
    @State private var turn = 0
    @State private var picked: String?
    @State private var tiles: [Int] = []
    @State private var verdict: Bool?
    @State private var missed: [LessonModel.MissedItem] = []
    @State private var clock: Countdown

    init(items: [Exercise], level: GameLevel, lexicon: FormLexicon, close: @escaping () -> Void,
         done: @escaping (Int, [LessonModel.MissedItem]) -> Void) {
        self.level = level
        self.lexicon = lexicon
        self.close = close
        self.done = done
        _queue = State(initialValue: items)
        _clock = State(initialValue: Countdown(seconds: TimeInterval(level.seconds ?? 90), from: .now))
    }

    var body: some View {
        VStack(spacing: 0) {
            GameBar(clock: clock, score: cleared, level: level, color: MiniGame.sprint.color) {
                if cleared > 0 { finish() } else { close() }
            }
            if let item = queue.first {
                ScrollView {
                    question(item)
                        .padding(20)
                        .id(turn)
                        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
                }
                .allowsHitTesting(verdict == nil)
                footer(item)
            } else {
                Spacer()
            }
        }
        .animation(.easeOut(duration: 0.13), value: turn)
        .task(id: clock) {
            guard !clock.isPaused else { return }
            try? await Task.sleep(for: .seconds(clock.left(at: .now)))
            if !Task.isCancelled { finish() }
        }
    }

    @ViewBuilder private func question(_ item: Exercise) -> some View {
        if item.type == .build {
            VStack(alignment: .leading, spacing: 18) {
                Text("Write this in Croatian").font(Theme.heading(24, relativeTo: .title2)).foregroundStyle(Theme.ink)
                Text(item.en ?? "").font(Theme.rounded(.title3, .medium)).foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                TileBuilder(tiles: item.tiles ?? [], picked: $tiles)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            SpeedItemView(exercise: item, picked: picked) { choice in
                picked = choice
                judge(SpeedItemView.isCorrect(choice, item: item), item)
            }
        }
    }

    @ViewBuilder private func footer(_ item: Exercise) -> some View {
        if verdict == false {
            VStack(alignment: .leading, spacing: 8) {
                Text("The right answer").capsLabel(Theme.redText, size: 14)
                Text(solution(item)).font(Theme.font(20, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                if let explain = item.explain {
                    Text(rich(explain, style: .subheadline)).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                }
                Button("Continue", action: advance)
                    .buttonStyle(ChunkyButtonStyle(.danger))
                    .padding(.top, 8)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(Theme.redTint.ignoresSafeArea(edges: .bottom))
            .transition(.move(edge: .bottom))
        } else if item.type == .build {
            Button(verdict == true ? "Točno!" : "Check") {
                let built = tiles.compactMap { item.tiles?[$0] }.joined(separator: " ")
                judge(AnswerChecker.check(built, accepted: item.acceptedAnswers, lexicon: lexicon).accepted, item)
            }
            .buttonStyle(ChunkyButtonStyle())
            .disabled(tiles.isEmpty)
            .allowsHitTesting(verdict == nil)
            .padding(20)
        }
    }

    private func solution(_ item: Exercise) -> String {
        (item.type == .build ? item.acceptedAnswers.first : SpeedItemView.solution(item)) ?? ""
    }

    private func judge(_ correct: Bool, _ item: Exercise) {
        guard verdict == nil else { return }
        verdict = correct
        if correct {
            cleared += 1
            SoundFX.shared.play(.correct)
            Haptics.success()
            let answered = turn
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                if answered == turn { advance() }
            }
        } else {
            clock.pause(at: .now)
            SoundFX.shared.play(.wrong)
            Haptics.error()
            if !missed.contains(where: { $0.id == item.id }) {
                missed.append(LessonModel.MissedItem(id: item.id, question: item.en ?? "", answer: solution(item)))
            }
            AccessibilityNotification.Announcement("The right answer: \(solution(item))").post()
        }
    }

    private func advance() {
        guard !queue.isEmpty else { return }
        let item = queue.removeFirst()
        if verdict == false { queue.append(item) }
        verdict = nil
        picked = nil
        tiles = []
        turn += 1
        if queue.isEmpty { return finish() }
        clock.resume(at: .now)
    }

    private func finish() { done(cleared, missed) }
}
