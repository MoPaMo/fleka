import SwiftUI
import FlekaCore

// MARK: - Speed round

/// Sixty seconds of quick recognition: pick the form, the meaning, or the wrong word. One tap per item.
struct SpeedRoundView: View {
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @Environment(\.dismiss) private var dismiss
    @State private var items: [Exercise] = []
    @State private var index = 0
    @State private var score = 0
    @State private var streak = 0
    @State private var picked: String?
    @State private var busy = false
    @State private var playing = false
    @State private var endDate = Date()
    @State private var outcome: ProgressStore.ActivityOutcome?
    @State private var finished = false
    @State private var missed: [LessonModel.MissedItem] = []
    @State private var round = 0

    static let duration: TimeInterval = 60
    private let arguments = ProcessInfo.processInfo.arguments

    var body: some View {
        Group {
            if finished {
                GameResultView(title: score > 0 ? "Vrijeme!" : "Time's up", score: score,
                               caption: score == 1 ? "right answer" : "right answers", bestLabel: "Best",
                               outcome: outcome, missed: missed, again: restart) { dismiss() }
            } else if playing, index < items.count {
                playView
            } else {
                intro
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .onAppear {
            guard items.isEmpty else { return }
            load()
            if arguments.contains("-gameDone") {
                score = 17
                missed = [LessonModel.MissedItem(id: "x", question: "I'm reading a book.", answer: "Čitam knjigu.")]
                finish()
            } else if arguments.contains("-gamePlay") {
                start()
            }
        }
        .task(id: round) {
            guard playing else { return }
            do {
                try await Task.sleep(nanoseconds: UInt64(Self.duration * 1_000_000_000))
            } catch {
                return  // a new round started
            }
            if playing && !finished { finish() }
        }
    }

    private func load() {
        items = LessonPlanner.speedRound(chapters: content.chapters, progress: store.progress, vocabulary: content.vocabulary,
                                        seed: .random(in: 0...UInt64.max))
    }

    private func start() {
        guard !items.isEmpty else { return }
        index = 0
        score = 0
        streak = 0
        missed = []
        picked = nil
        busy = false
        endDate = Date().addingTimeInterval(Self.duration)
        playing = true
        round += 1
    }

    private func restart() {
        finished = false
        outcome = nil
        load()
        start()
    }

    private func finish() {
        playing = false
        if score > 0 {
            // Games top up the day; lessons stay the main source of XP.
            outcome = store.finishActivity(.speed, score: score, xp: min(10, max(1, score / 3)))
            SoundFX.shared.play(.finish)
        }
        finished = true
    }

    // MARK: Intro

    private var intro: some View {
        VStack(spacing: 20) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.muted)
                }
                .accessibilityLabel("Close")
                Spacer()
            }
            Spacer()
            IconBadge(symbol: "stopwatch.fill", color: Theme.gold, edge: Theme.goldEdge, size: 130)
            Text("Speed round").font(Theme.heading(34, relativeTo: .largeTitle)).foregroundStyle(Theme.ink)
            SpeakerLine(cast: .ivan, height: 140) {
                Text("60 seconds. Tap the right answer as fast as you can. A wrong tap only costs time.")
                    .font(Theme.font(17, .medium, relativeTo: .body))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            let best = store.progress.counter("speedBest")
            if best > 0 {
                Label("Your best: \(best)", systemImage: "trophy.fill")
                    .capsLabel(Theme.goldText, size: 15)
            }
            Spacer()
            if items.isEmpty {
                Text("Start your first chapter to unlock the speed round.")
                    .font(Theme.font(16, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.redText)
            }
            Button("Start") { start() }
                .buttonStyle(ChunkyButtonStyle(.gold))
                .disabled(items.isEmpty)
        }
        .padding(24)
    }

    // MARK: Playing

    private var playView: some View {
        let item = items[index]
        return VStack(spacing: 0) {
            HStack(spacing: 14) {
                Button { finish() } label: {
                    Image(systemName: "xmark").font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.muted)
                }
                .accessibilityLabel("End the round")
                TimelineView(.periodic(from: .now, by: 0.1)) { context in
                    let left = max(0, endDate.timeIntervalSince(context.date))
                    HStack(spacing: 10) {
                        QuestBar(value: left / Self.duration, color: left < 10 ? Theme.red : Theme.gold, height: 16)
                        Text("\(Int(left.rounded(.up)))s")
                            .font(Theme.rounded(.headline).monospacedDigit())
                            .foregroundStyle(left < 10 ? Theme.redText : Theme.ink)
                            .frame(width: 44, alignment: .trailing)
                    }
                }
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                    Text("\(score)").monospacedDigit()
                }
                .font(Theme.rounded(.headline))
                .foregroundStyle(Theme.greenText)
                .accessibilityLabel("Score \(score)")
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            if streak >= 3 {
                Label("\(streak) in a row", systemImage: "bolt.fill")
                    .font(Theme.rounded(.subheadline, .heavy))
                    .foregroundStyle(Theme.orangeText)
                    .padding(.top, 8)
                    .transition(.scale.combined(with: .opacity))
            }
            ScrollView {
                SpeedItemView(exercise: item, picked: picked) { choice in answer(choice, item: item) }
                    .padding(20)
                    .id(index)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            }
            .allowsHitTesting(!busy)
        }
        .animation(.easeOut(duration: 0.2), value: index)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: streak)
    }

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
        DispatchQueue.main.asyncAfter(deadline: .now() + (correct ? 0.25 : 0.9)) {
            guard playing else { return }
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
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var speaker: Speaker
    @Environment(\.dismiss) private var dismiss
    @State private var words: [Word] = []
    @State private var index = 0
    @State private var correct = 0
    @State private var feedback: (right: Bool, gender: String)?
    @State private var missed: [LessonModel.MissedItem] = []
    @State private var finished = false
    @State private var outcome: ProgressStore.ActivityOutcome?

    static let roundLength = 15

    var body: some View {
        Group {
            if finished {
                GameResultView(title: correct == words.count ? "Savršeno!" : "Gotovo!", score: correct,
                               caption: "of \(words.count) sorted", bestLabel: "Best",
                               outcome: outcome, missed: missed, again: restart) { dismiss() }
            } else if index < words.count {
                playView(words[index])
            } else {
                VStack(spacing: 16) {
                    Text("No nouns yet.").font(Theme.rounded(.title3))
                    Button("Close") { dismiss() }.buttonStyle(ChunkyButtonStyle())
                }
                .padding(24)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .onAppear {
            guard words.isEmpty else { return }
            load()
            if ProcessInfo.processInfo.arguments.contains("-gameDone") {
                correct = max(0, words.count - 2)
                missed = [LessonModel.MissedItem(id: "x", question: "noć (night)", answer: "ona: ends in a consonant but is feminine")]
                finish()
            }
        }
    }

    private func load() {
        words = Array(LessonPlanner.sortingWords(chapters: content.chapters, progress: store.progress,
                                                 seed: .random(in: 0...UInt64.max)).prefix(Self.roundLength))
    }

    private func restart() {
        index = 0
        correct = 0
        missed = []
        feedback = nil
        outcome = nil
        finished = false
        load()
    }

    private func finish() {
        if correct > 0 {
            outcome = store.finishActivity(.sort, score: correct, xp: max(1, correct / 3))
            SoundFX.shared.play(.finish)
        }
        finished = true
    }

    private func playView(_ word: Word) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.muted)
                }
                .accessibilityLabel("Close")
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
        .animation(.easeInOut(duration: 0.2), value: index)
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
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { advance() }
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
        if index + 1 < words.count { index += 1 } else { index += 1; finish() }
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

// MARK: - Result screen

struct GameResultView: View {
    let title: String
    let score: Int
    let caption: String
    let bestLabel: String
    let outcome: ProgressStore.ActivityOutcome?
    let missed: [LessonModel.MissedItem]
    let again: () -> Void
    let done: () -> Void

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 18) {
                    Mascot(mood: score > 0 ? .cheer : .oops).frame(height: 170).padding(.top, 24)
                    VStack(spacing: 6) {
                        Text(title).font(Theme.heading(32, relativeTo: .largeTitle)).foregroundStyle(Theme.goldText)
                        Text("\(score) \(caption)").font(Theme.font(19, .medium, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    }
                    .accessibilityElement(children: .combine)
                    HStack(spacing: 12) {
                        BigStat(title: "Score", value: "\(score)", icon: "checkmark.circle.fill", color: Theme.green,
                                text: Theme.greenText)
                        if let outcome {
                            BigStat(title: "Total XP", value: "\(outcome.xp)", icon: "bolt.fill", color: Theme.gold, text: Theme.goldText)
                            if outcome.best > 0 {
                                BigStat(title: outcome.newBest ? "New best" : bestLabel, value: "\(outcome.best)", icon: "trophy.fill",
                                        color: outcome.newBest ? Theme.orange : Theme.blue,
                                        text: outcome.newBest ? Theme.orangeText : Theme.blueText)
                            }
                        }
                    }
                    if let outcome {
                        if outcome.streakExtended {
                            Label("\(outcome.streak) day streak!", systemImage: "flame.fill")
                                .font(Theme.font(20, .heavy, relativeTo: .title3)).foregroundStyle(Theme.orangeText)
                        }
                        if outcome.levelAfter.number > outcome.levelBefore.number {
                            LevelUpCard(level: outcome.levelAfter)
                        }
                        if !outcome.unlocks.isEmpty { UnlockList(unlocks: outcome.unlocks) }
                        if let monthly = outcome.monthly { MonthlyBadgeCard(challenge: monthly) }
                    } else {
                        Text("Answer at least one to count it for your streak.")
                            .font(Theme.font(16, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    }
                    if !missed.isEmpty { MissedList(items: missed) }
                }
                .padding(24)
            }
            if score > 0 { ConfettiView() }
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                Button("Play again", action: again)
                    .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
                Button("Done", action: done)
                    .buttonStyle(ChunkyButtonStyle())
            }
            .padding(20)
            .background(Theme.bg)
        }
    }
}
