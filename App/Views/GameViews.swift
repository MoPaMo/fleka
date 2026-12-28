import SwiftUI
import FlekaCore

// MARK: - Speed round

/// A minute of quick recognition: pick the form, the meaning, or the wrong word. One tap per item, and it goes on after the goal.
struct SpeedRoundView: View {
    let items: [Exercise]
    let level: GameLevel
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    @State private var index = 0
    @State private var score = 0
    @State private var streak = 0
    @State private var picked: String?
    @State private var busy = false
    @State private var missed: [LessonModel.MissedItem] = []
    @State private var clock: Countdown

    init(items: [Exercise], level: GameLevel, close: @escaping () -> Void, done: @escaping (Int, [LessonModel.MissedItem]) -> Void) {
        self.items = items
        self.level = level
        self.close = close
        self.done = done
        _clock = State(initialValue: Countdown(seconds: TimeInterval(level.seconds ?? 60), from: .now))
    }

    var body: some View {
        VStack(spacing: 0) {
            GameBar(clock: clock, score: score, level: level, color: MiniGame.speed.color) {
                if score > 0 { finish() } else { close() }
            }
            HStack(spacing: 16) {
                Label("\(score)", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(Theme.greenText)
                    .accessibilityLabel("Score \(score)")
                if streak >= 3 {
                    Label("\(streak) in a row", systemImage: "bolt.fill")
                        .foregroundStyle(Theme.orangeText)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .font(Theme.rounded(.subheadline, .heavy))
            .padding(.top, 10)
            ScrollView {
                if items.indices.contains(index) {
                    let item = items[index]
                    SpeedItemView(exercise: item, picked: picked) { choice in answer(choice, item: item) }
                        .padding(20)
                        .id(index)
                        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
                }
            }
            .allowsHitTesting(!busy)
        }
        .animation(.easeOut(duration: 0.13), value: index)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: streak)
        .task(id: clock) {
            try? await Task.sleep(for: .seconds(clock.left(at: .now)))
            if !Task.isCancelled { finish() }
        }
    }

    private func finish() { done(score, missed) }

    private func answer(_ choice: String, item: Exercise) {
        guard !busy else { return }
        busy = true
        picked = choice
        let correct = SpeedItemView.isCorrect(choice, item: item)
        if correct {
            score += 1
            streak += 1
            SoundFX.shared.play(.correct)
            Haptics.tap()
        } else {
            streak = 0
            SoundFX.shared.play(.wrong)
            Haptics.error()
            if let answer = SpeedItemView.solution(item) {
                missed.append(LessonModel.MissedItem(id: item.id + "#\(index)", question: item.en ?? "", answer: answer))
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + (correct ? 0.16 : 0.9)) {
            picked = nil
            busy = false
            if index + 1 < items.count { index += 1 } else { finish() }
        }
    }
}

/// One speed-round item. Tapping an option or a word answers at once.
struct SpeedItemView: View {
    let exercise: Exercise
    let picked: String?
    let choose: (String) -> Void

    static func isCorrect(_ choice: String, item: Exercise) -> Bool {
        guard let answer = item.answer else { return false }
        if item.type == .spot { return Normalizer.folded(choice) == Normalizer.folded(answer) }
        return choice == answer
    }

    /// The full right answer, for the review list.
    static func solution(_ item: Exercise) -> String? {
        switch item.type {
        case .spot?: return item.acceptedAnswers.first
        case .meaning?: return item.answer.map { "\(item.prompt ?? "") = \($0)" }
        default: return item.answer.map { Blank.fill(item.prompt ?? "", with: $0).sentence }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            switch exercise.type {
            case .spot?:
                Text("Tap the wrong word").font(Theme.heading(24, relativeTo: .title2)).foregroundStyle(Theme.ink)
                if let en = exercise.en {
                    Text(en).font(Theme.rounded(.body, .medium)).foregroundStyle(Theme.inkSoft)
                }
                FlowLayout(spacing: 10) {
                    ForEach(Array((exercise.tiles ?? []).enumerated()), id: \.offset) { _, token in
                        Button { choose(token) } label: {
                            WordTile(text: token, tint: tint(for: token))
                        }
                        .buttonStyle(.plain)
                    }
                }
            case .meaning?:
                Text("What does it mean?").font(Theme.heading(24, relativeTo: .title2)).foregroundStyle(Theme.ink)
                Text(exercise.prompt ?? "").font(Theme.rounded(.title, .semibold)).foregroundStyle(Theme.ink)
                options(columns: 1)
            default:
                Text(exercise.type == .chips ? "Complete the word" : "Pick the right form")
                    .font(Theme.heading(24, relativeTo: .title2)).foregroundStyle(Theme.ink)
                if let en = exercise.en {
                    Text(en).font(Theme.rounded(.body, .medium)).foregroundStyle(Theme.inkSoft)
                }
                Text(gapped).font(Theme.rounded(.title, .semibold)).foregroundStyle(Theme.ink)
                options(columns: 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var gapped: AttributedString {
        let prompt = exercise.prompt ?? ""
        let parts = prompt.components(separatedBy: Blank.marker)
        guard parts.count == 2 else { return AttributedString(prompt) }
        var gap = AttributedString(picked ?? (exercise.type == .chips ? "__" : "_____"))
        gap[AttributeScopes.SwiftUIAttributes.ForegroundColorAttribute.self] = Theme.blueText
        return AttributedString(parts[0]) + gap + AttributedString(parts[1])
    }

    private func options(columns: Int) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: columns), spacing: 12) {
            ForEach(exercise.options ?? [], id: \.self) { option in
                OptionButton(text: exercise.type == .chips ? "-\(option)" : option, look: look(option)) { choose(option) }
            }
        }
    }

    private func look(_ option: String) -> OptionButton.Look {
        guard let picked else { return .idle }
        if option == exercise.answer { return .correct }
        return option == picked ? .wrong : .idle
    }

    private func tint(for token: String) -> Color? {
        guard let picked, let answer = exercise.answer else { return nil }
        if Normalizer.folded(token) == Normalizer.folded(answer) { return Theme.greenText }
        return Normalizer.folded(token) == Normalizer.folded(picked) ? Theme.redText : nil
    }
}

// MARK: - On, ona, ono

/// Sort nouns by gender: tap on, ona or ono. Wrong answers explain the ending rule.
struct GenderSortView: View {
    let words: [Word]
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    @EnvironmentObject private var speaker: Speaker
    @State private var index = 0
    @State private var correct = 0
    @State private var feedback: (right: Bool, gender: String)?
    @State private var missed: [LessonModel.MissedItem] = []

    init(words: [Word], close: @escaping () -> Void, done: @escaping (Int, [LessonModel.MissedItem]) -> Void) {
        self.words = words
        self.close = close
        self.done = done
    }

    var body: some View {
        // The last noun stays until the result is there.
        if let word = words.indices.contains(index) ? words[index] : words.last { playView(word) }
    }

    private func playView(_ word: Word) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                CloseButton(label: "End the game", action: close)
                LessonProgressBar(value: Double(index) / Double(max(1, words.count)))
                Text("\(correct)").font(Theme.font(18, .heavy, relativeTo: .headline).monospacedDigit()).foregroundStyle(Theme.greenText)
                    .accessibilityLabel("\(correct) correct")
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            Spacer()
            Text("On, ona or ono?").font(Theme.heading(24, relativeTo: .title2)).foregroundStyle(Theme.ink)
            Button { speaker.say(word.lemma) } label: {
                VStack(spacing: 8) {
                    Text(word.lemma).font(Theme.heading(46, relativeTo: .largeTitle)).foregroundStyle(Theme.ink)
                    Text(word.en).font(Theme.rounded(.title3, .medium)).foregroundStyle(Theme.inkSoft)
                    Image(systemName: "speaker.wave.2.fill").foregroundStyle(Theme.blueText).padding(.top, 4)
                }
                .padding(.vertical, 30)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(cardFill)
                        .shadow(color: Theme.line, radius: 0, y: 4)
                )
                .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(cardStroke, lineWidth: 2.5))
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .accessibilityLabel("\(word.lemma), \(word.en). Double tap to hear it.")
            if let feedback, !feedback.right {
                VStack(spacing: 6) {
                    Text("\(word.lemma) is \(Self.pronoun(feedback.gender))")
                        .font(Theme.font(20, .heavy, relativeTo: .title3)).foregroundStyle(Theme.redText)
                    Text(Self.rule(for: word)).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 30)
                .padding(.top, 14)
                .transition(.opacity)
            }
            Spacer()
            if let feedback, !feedback.right {
                Button("Continue") { advance() }
                    .buttonStyle(ChunkyButtonStyle(.danger))
                    .padding(20)
            } else {
                HStack(spacing: 12) {
                    genderButton("on", "masculine", "m", Theme.unitFill(3), Theme.unitEdge(3), word)
                    genderButton("ona", "feminine", "f", Theme.unitFill(2), Theme.unitEdge(2), word)
                    genderButton("ono", "neuter", "n", Theme.unitFill(1), Theme.unitEdge(1), word)
                }
                .padding(20)
                .allowsHitTesting(feedback == nil)
            }
        }
        .animation(.easeOut(duration: 0.13), value: index)
    }

    private var cardFill: Color {
        guard let feedback else { return Theme.bg }
        return feedback.right ? Theme.greenTint : Theme.redTint
    }

    private var cardStroke: Color {
        guard let feedback else { return Theme.line }
        return feedback.right ? Theme.green : Theme.red
    }

    private func genderButton(_ title: String, _ subtitle: String, _ gender: String, _ fill: Color, _ edge: Color,
                              _ word: Word) -> some View {
        Button {
            pick(gender, word: word)
        } label: {
            VStack(spacing: 2) {
                Text(title).font(Theme.heading(26, relativeTo: .title2)).textCase(nil).tracking(0)
                Text(subtitle).font(Theme.font(13, .bold, relativeTo: .caption)).textCase(nil).tracking(0)
                    .lineLimit(1).minimumScaleFactor(0.7).opacity(0.9)
            }
            .frame(maxWidth: .infinity, minHeight: 72)
        }
        .buttonStyle(ChunkyButtonStyle(fill: fill, edge: edge))
        .accessibilityLabel("\(title), \(subtitle)")
    }

    private func pick(_ gender: String, word: Word) {
        guard feedback == nil, let right = word.g else { return }
        if gender == right {
            correct += 1
            feedback = (true, right)
            SoundFX.shared.play(.correct)
            Haptics.tap()
            speaker.say(word.lemma)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { advance() }
        } else {
            feedback = (false, right)
            missed.append(LessonModel.MissedItem(id: word.lemma, question: "\(word.lemma) (\(word.en))",
                                                 answer: "\(Self.pronoun(right)): \(Self.rule(for: word))"))
            SoundFX.shared.play(.wrong)
            Haptics.error()
            AccessibilityNotification.Announcement("\(word.lemma) is \(Self.pronoun(right))").post()
        }
    }

    private func advance() {
        feedback = nil
        index += 1
        if index >= words.count { done(correct, missed) }
    }

    static func pronoun(_ gender: String) -> String {
        switch gender {
        case "m": return "on"
        case "f": return "ona"
        default: return "ono"
        }
    }

    /// Why a noun has its gender, from its ending.
    static func rule(for word: Word) -> String {
        let lemma = word.lemma.lowercased()
        let last = lemma.last.map(String.init) ?? ""
        switch word.g {
        case "m":
            if last == "a" { return "It ends in -a, but it means a man, so it's masculine." }
            if last == "o" || last == "e" { return "It ends in -\(last), but it's one of the few masculine nouns that do." }
            return "Nouns that end in a consonant are usually masculine."
        case "f":
            if last == "a" { return "Nouns that end in -a are usually feminine." }
            return "It ends in a consonant, but it's one of the feminine nouns like noć and stvar."
        default:
            return "Nouns that end in -o or -e are usually neuter."
        }
    }
}
