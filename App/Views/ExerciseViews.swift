import SwiftUI
import FlekaCore

// MARK: - Pick the form / complete the ending

struct ChoiceExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State var selected: String?

    private var isEnding: Bool { exercise.type == .chips }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(isEnding ? "Complete the word" : "Pick the right form").font(Theme.rounded(.title2)).foregroundStyle(Theme.ink)
                    if let en = exercise.en {
                        Text(en).font(Theme.rounded(.body, .medium)).foregroundStyle(Theme.inkSoft)
                    }
                    promptText
                        .font(Theme.rounded(.title, .semibold))
                        .padding(.vertical, 8)
                    WordHelp(exercise: exercise, model: model, hidden: gapWord)
                    VStack(spacing: 12) {
                        ForEach(exercise.options ?? [], id: \.self) { option in
                            OptionButton(text: isEnding ? "-\(option)" : option, look: look(option)) {
                                selected = option
                                SoundFX.shared.play(.tap)
                                Haptics.tap()
                            }
                        }
                    }
                    .allowsHitTesting(!model.isShowingFeedback)
                }
                .padding(20)
            }
            CheckBar(model: model, canCheck: selected != nil, giveUp: {
                model.giveUp(solution: exercise.answer.map { Blank.fill(exercise.prompt ?? "", with: $0).sentence })
            }, check: check)
        }
    }

    private func look(_ option: String) -> OptionButton.Look {
        if model.isShowingFeedback {
            if option == exercise.answer { return .correct }
            return option == selected ? .wrong : .idle
        }
        return option == selected ? .selected : .idle
    }

    private var gapWord: String? {
        exercise.answer.map { Blank.fill(exercise.prompt ?? "", with: $0).word }
    }

    private var promptText: Text {
        let prompt = exercise.prompt ?? ""
        let parts = prompt.components(separatedBy: Blank.marker)
        guard parts.count == 2 else { return Text(prompt) }
        let gap = selected ?? (isEnding ? "__" : "_____")
        return Text(parts[0]) + Text(gap).foregroundColor(Theme.sea).underline() + Text(parts[1])
    }

    private func check() {
        guard let selected, let answer = exercise.answer else { return }
        let prompt = exercise.prompt ?? ""
        let expected = Blank.fill(prompt, with: answer)
        if selected == answer {
            model.submit(correct: true)
            speaker.say(expected.sentence, recording: content.audioURL(for: exercise.sentence), delay: 0.35)
        } else {
            let typed = Blank.fill(prompt, with: selected)
            let result = AnswerChecker.check(typed.sentence, accepted: [expected.sentence], lexicon: model.lexicon)
            var lines = result.diagnoses.map(\.message)
            if let explain = exercise.explain { lines.append(explain) }
            model.submit(correct: false, solution: expected.sentence, typed: typed.sentence, lines: lines)
        }
    }
}

// MARK: - What does it mean?

struct MeaningExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State var selected: String?

    private var sentence: Sentence? { model.sentence(for: exercise) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("What does this mean?").font(Theme.rounded(.title2)).foregroundStyle(Theme.ink)
                    HStack(alignment: .top, spacing: 14) {
                        Mascot().frame(width: 64, height: 64)
                        Button(action: play) {
                            HStack(alignment: .firstTextBaseline, spacing: 10) {
                                Image(systemName: "speaker.wave.2.fill").foregroundStyle(Theme.sea)
                                Text(exercise.prompt ?? sentence?.hr ?? "")
                                    .font(Theme.rounded(.title2, .semibold))
                                    .foregroundStyle(Theme.ink)
                                    .multilineTextAlignment(.leading)
                            }
                            .padding(14)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.paper))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                    }
                    WordHelp(exercise: exercise, model: model)
                    VStack(spacing: 12) {
                        ForEach(exercise.options ?? [], id: \.self) { option in
                            OptionButton(text: option, look: look(option)) {
                                selected = option
                                SoundFX.shared.play(.tap)
                                Haptics.tap()
                            }
                        }
                    }
                    .allowsHitTesting(!model.isShowingFeedback)
                }
                .padding(20)
            }
            CheckBar(model: model, canCheck: selected != nil, giveUp: {
                model.giveUp(solution: exercise.answer)
            }, check: check)
        }
        .onAppear(perform: play)
    }

    private func play() {
        guard let sentence else { return }
        speaker.say(sentence.hr, recording: content.audioURL(for: sentence.id))
    }

    private func look(_ option: String) -> OptionButton.Look {
        if model.isShowingFeedback {
            if option == exercise.answer { return .correct }
            return option == selected ? .wrong : .idle
        }
        return option == selected ? .selected : .idle
    }

    private func check() {
        guard let selected else { return }
        if selected == exercise.answer {
            model.submit(correct: true)
        } else {
            model.submit(correct: false, solution: exercise.answer, lines: exercise.explain.map { [$0] } ?? [])
        }
    }
}

// MARK: - Sentence builder, and "tap what you hear"

struct BuildExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    let listening: Bool
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State var picked: [Int] = []

    private var tiles: [String] { exercise.tiles ?? [] }
    private var sentence: Sentence? { model.sentence(for: exercise) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(listening ? "Tap what you hear" : "Build the sentence").font(Theme.rounded(.title2)).foregroundStyle(Theme.ink)
                    if listening {
                        ListenButtons { slow in play(slow: slow) }
                        CantListenButton(model: model)
                    } else if let en = exercise.en {
                        HStack(alignment: .top, spacing: 14) {
                            Mascot().frame(width: 56, height: 56)
                            Text(en).font(Theme.rounded(.title3, .semibold))
                                .padding(14)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.paper))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 2))
                        }
                        WordHelp(exercise: exercise, model: model)
                    }
                    FlowLayout(spacing: 8) {
                        ForEach(picked, id: \.self) { index in
                            Button {
                                picked.removeAll { $0 == index }
                                SoundFX.shared.play(.tap)
                                Haptics.tap()
                            } label: {
                                WordTile(text: tiles[index])
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 110, alignment: .topLeading)
                    .padding(.vertical, 8)
                    .overlay(alignment: .bottom) { Rectangle().fill(Theme.line).frame(height: 2) }
                    FlowLayout(spacing: 8) {
                        ForEach(tiles.indices, id: \.self) { index in
                            let used = picked.contains(index)
                            Button {
                                picked.append(index)
                                SoundFX.shared.play(.tap)
                                Haptics.tap()
                            } label: {
                                WordTile(text: tiles[index], hidden: used)
                            }
                            .buttonStyle(.plain)
                            .disabled(used)
                        }
                    }
                }
                .padding(20)
                .allowsHitTesting(!model.isShowingFeedback)
            }
            CheckBar(model: model, canCheck: !picked.isEmpty, giveUp: {
                model.giveUp(solution: listening ? sentence?.hr : exercise.acceptedAnswers.first)
            }, check: check)
        }
        .onAppear {
            if listening { play(slow: false) }
        }
    }

    private func play(slow: Bool) {
        guard let sentence else { return }
        speaker.say(sentence.hr, recording: content.audioURL(for: sentence.id), slow: slow)
    }

    private func check() {
        let built = picked.map { tiles[$0] }.joined(separator: " ")
        let result = AnswerChecker.check(built, accepted: exercise.acceptedAnswers, lexicon: model.lexicon)
        let feedback = model.feedback(for: result, exercise: exercise)
        model.submit(correct: result.accepted, solution: feedback.solution, typed: built, lines: feedback.lines)
        if result.accepted {
            speaker.say(result.closestAnswer, recording: content.audioURL(for: exercise.sentence), delay: 0.35)
        }
    }
}

// MARK: - Translate / dictation

struct TypeExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State var text = ""
    @FocusState var focused: Bool

    private var isListening: Bool { exercise.type == .listen }
    private var sentence: Sentence? { model.sentence(for: exercise) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(isListening ? "Type what you hear" : "Write this in Croatian").font(Theme.rounded(.title2)).foregroundStyle(Theme.ink)
                    if isListening {
                        ListenButtons { slow in play(slow: slow) }
                        CantListenButton(model: model)
                    } else if let en = exercise.en {
                        HStack(alignment: .top, spacing: 14) {
                            Mascot().frame(width: 56, height: 56)
                            Text(en).font(Theme.rounded(.title3, .semibold))
                                .padding(14)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.paper))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 2))
                        }
                        WordHelp(exercise: exercise, model: model)
                    }
                    TextField("Type in Croatian", text: $text, axis: .vertical)
                        .font(Theme.rounded(.title3, .medium))
                        .textInputAutocapitalization(.sentences)
                        .autocorrectionDisabled()
                        .focused($focused)
                        .lineLimit(2...5)
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.paper))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(focused ? Theme.sea : Theme.line, lineWidth: 2))
                        .disabled(model.isShowingFeedback)
                    HStack(spacing: 8) {
                        ForEach(["č", "ć", "š", "ž", "đ"], id: \.self) { letter in
                            Button(letter) {
                                text.append(letter)
                                SoundFX.shared.play(.tap)
                            }
                            .font(Theme.rounded(.title3, .semibold))
                            .foregroundStyle(Theme.ink)
                            .frame(width: 46, height: 42)
                            .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.paper))
                            .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.line, lineWidth: 1.5))
                            .buttonStyle(.plain)
                        }
                    }
                    .disabled(model.isShowingFeedback)
                }
                .padding(20)
            }
            CheckBar(model: model, canCheck: !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, giveUp: {
                focused = false
                model.giveUp(solution: isListening ? sentence?.hr : exercise.acceptedAnswers.first)
            }, check: check)
        }
        .onAppear {
            if isListening { play(slow: false) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { focused = true }
        }
    }

    private func play(slow: Bool) {
        guard let sentence else { return }
        speaker.say(sentence.hr, recording: content.audioURL(for: sentence.id), slow: slow)
    }

    private func check() {
        focused = false
        let result = AnswerChecker.check(text, accepted: exercise.acceptedAnswers, lexicon: model.lexicon)
        let feedback = model.feedback(for: result, exercise: exercise)
        model.submit(correct: result.accepted, solution: feedback.solution ?? (result.accepted ? nil : result.closestAnswer),
                     typed: text, lines: feedback.lines)
        if result.accepted && !isListening {
            speaker.say(result.closestAnswer, recording: content.audioURL(for: exercise.sentence), delay: 0.35)
        }
    }
}

// MARK: - Speaking

struct SpeakExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @StateObject var recognizer = SpeechRecognizer()

    private var sentence: Sentence? { model.sentence(for: exercise) }

    private var statusText: String {
        if !recognizer.transcript.isEmpty { return recognizer.transcript }
        return recognizer.isListening ? "Listening…" : "Tap the microphone and speak."
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Say this sentence").font(Theme.rounded(.title2)).foregroundStyle(Theme.ink)
                    if let sentence {
                        Button {
                            speaker.say(sentence.hr, recording: content.audioURL(for: sentence.id))
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "speaker.wave.2.fill").foregroundStyle(Theme.sea)
                                Text(sentence.hr).font(Theme.rounded(.title, .semibold)).foregroundStyle(Theme.ink)
                            }
                        }
                        .buttonStyle(.plain)
                        Text(sentence.en).font(Theme.rounded(.body, .medium)).foregroundStyle(Theme.inkSoft)
                    }
                    HStack {
                        Spacer()
                        Button {
                            Task {
                                if recognizer.isListening { recognizer.finish() } else { await recognizer.start() }
                            }
                        } label: {
                            Image(systemName: recognizer.isListening ? "stop.fill" : "mic.fill")
                                .font(.system(size: 34, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 96, height: 96)
                                .background(Circle().fill(recognizer.isListening ? Theme.coralFill : Theme.seaFill))
                                .shadow(color: recognizer.isListening ? Theme.coralFillEdge : Theme.seaFillEdge, radius: 0, x: 0, y: 5)
                        }
                        .buttonStyle(.plain)
                        .disabled(model.isShowingFeedback)
                        Spacer()
                    }
                    .padding(.vertical, 12)
                    Text(statusText)
                        .font(Theme.rounded(.title3, .medium))
                        .foregroundStyle(recognizer.transcript.isEmpty ? Theme.inkSoft : Theme.ink)
                    switch recognizer.state {
                    case .denied:
                        Text("Allow microphone and speech recognition for Fleka in Settings.").foregroundStyle(Theme.red)
                    case let .unavailable(message):
                        Text(message).foregroundStyle(Theme.red)
                    default:
                        EmptyView()
                    }
                    if !model.isShowingFeedback {
                        Button {
                            recognizer.stop()
                            Settings.pauseSpeaking()
                            model.skipAll([.speak])
                        } label: {
                            Label("Can't speak now", systemImage: "mic.slash.fill")
                        }
                        .font(Theme.rounded(.subheadline, .bold))
                        .foregroundStyle(Theme.inkSoft)
                        .accessibilityHint("Skips speaking exercises for an hour")
                    }
                }
                .padding(20)
            }
            CheckBar(model: model, canCheck: !recognizer.transcript.isEmpty && !recognizer.isListening, check: check)
        }
        .onDisappear { recognizer.stop() }
    }

    private func check() {
        let score = SpeechMatcher.best(transcript: recognizer.transcript, answers: exercise.acceptedAnswers)
        let heard = "We heard: \(recognizer.transcript)"
        switch score.verdict {
        case .pass:
            model.countSpoken()
            model.submit(correct: true, lines: [heard])
        case .almost:
            model.countSpoken()
            model.submit(correct: true, solution: score.answer, lines: [heard, "Almost: listen for \(score.missing.joined(separator: ", "))"])
        case .retry:
            model.submit(correct: false, solution: score.answer, lines: [heard, "Missing: \(score.missing.joined(separator: ", "))"])
        }
    }
}

// MARK: - Match the pairs

struct MatchExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @State private var left: [String] = []
    @State private var right: [String] = []
    @State private var pickedLeft: String?
    @State private var pickedRight: String?
    @State private var matched: Set<String> = []
    @State private var wrongFlash: Set<String> = []
    @State private var mistakes = 0

    private var pairs: [[String]] { (exercise.pairs ?? []).filter { $0.count == 2 } }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Match the pairs").font(Theme.rounded(.title2)).foregroundStyle(Theme.ink)
                    HStack(alignment: .top, spacing: 12) {
                        VStack(spacing: 12) {
                            ForEach(left, id: \.self) { word in
                                OptionButton(text: word, look: look(word, picked: pickedLeft)) { tapLeft(word) }
                                    .disabled(matched.contains(word))
                            }
                        }
                        VStack(spacing: 12) {
                            ForEach(right, id: \.self) { meaning in
                                OptionButton(text: meaning, look: look(meaning, picked: pickedRight)) { tapRight(meaning) }
                                    .disabled(matched.contains(meaning))
                            }
                        }
                    }
                    .allowsHitTesting(!model.isShowingFeedback)
                }
                .padding(20)
            }
            if model.isShowingFeedback {
                CheckBar(model: model, canCheck: false, check: {})
            }
        }
        .onAppear {
            guard left.isEmpty else { return }
            let words = pairs.map { $0[0] }.shuffled()
            var meanings = pairs.map { $0[1] }.shuffled()
            // Reshuffle so the two columns don't line up row by row.
            var tries = 0
            while alignedRows(words, meanings) > 1 && tries < 30 {
                meanings.shuffle()
                tries += 1
            }
            left = words
            right = meanings
        }
    }

    private func alignedRows(_ words: [String], _ meanings: [String]) -> Int {
        zip(words, meanings).filter { pair in pairs.contains { $0[0] == pair.0 && $0[1] == pair.1 } }.count
    }

    private func look(_ item: String, picked: String?) -> OptionButton.Look {
        if matched.contains(item) { return .correct }
        if wrongFlash.contains(item) { return .wrong }
        return item == picked ? .selected : .idle
    }

    private func tapLeft(_ word: String) {
        pickedLeft = word
        speaker.say(word)
        tryMatch()
    }

    private func tapRight(_ meaning: String) {
        pickedRight = meaning
        SoundFX.shared.play(.tap)
        tryMatch()
    }

    private func tryMatch() {
        guard let word = pickedLeft, let meaning = pickedRight else { return }
        pickedLeft = nil
        pickedRight = nil
        if pairs.contains(where: { $0[0] == word && $0[1] == meaning }) {
            withAnimation(.easeOut(duration: 0.2)) {
                matched.insert(word)
                matched.insert(meaning)
            }
            SoundFX.shared.play(.match)
            Haptics.tap()
            if matched.count == pairs.count * 2 {
                let title = mistakes == 0 ? "All pairs matched!" : "\(mistakes) mix-up\(mistakes == 1 ? "" : "s"), all matched"
                model.submit(correct: true, lines: [title])
            }
        } else {
            mistakes += 1
            wrongFlash = [word, meaning]
            SoundFX.shared.play(.wrong)
            Haptics.error()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { wrongFlash = [] }
        }
    }
}

// MARK: - Find the mistake

/// One word in the sentence is wrong: tap it, then check.
struct SpotExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State private var selected: Int?

    private var tokens: [String] { exercise.tiles ?? [] }
    private var correctSentence: String { exercise.acceptedAnswers.first ?? "" }

    /// Where the wrong word is, and what it should be.
    private var wrongIndex: Int? {
        guard let answer = exercise.answer else { return nil }
        return tokens.firstIndex { Normalizer.folded($0) == Normalizer.folded(answer) }
    }

    private var rightWord: String? {
        guard let index = wrongIndex else { return nil }
        let right = Normalizer.displayTokens(correctSentence)
        return right.count == tokens.count ? right[index] : nil
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Find the mistake").font(Theme.rounded(.title2)).foregroundStyle(Theme.ink)
                    if let en = exercise.en {
                        HStack(alignment: .top, spacing: 14) {
                            Mascot(mood: .oops).frame(width: 56, height: 56)
                            Text(en).font(Theme.rounded(.title3, .semibold)).foregroundStyle(Theme.ink)
                                .padding(14)
                                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.paper))
                                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 2))
                        }
                    }
                    Text("One word is wrong. Tap it.")
                        .font(Theme.rounded(.subheadline, .semibold)).foregroundStyle(Theme.inkSoft)
                    FlowLayout(spacing: 10) {
                        ForEach(tokens.indices, id: \.self) { index in
                            Button {
                                selected = index
                                SoundFX.shared.play(.tap)
                                Haptics.tap()
                            } label: {
                                WordTile(text: tokens[index], tint: tint(index))
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(selected == index ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 6)
                    WordHelp(exercise: exercise, model: model, hidden: exercise.answer)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .allowsHitTesting(!model.isShowingFeedback)
            }
            CheckBar(model: model, canCheck: selected != nil, giveUp: {
                model.giveUp(solution: correctSentence)
            }, check: check)
        }
    }

    private func tint(_ index: Int) -> Color? {
        if model.isShowingFeedback {
            if index == wrongIndex { return Theme.coral }
            return index == selected ? Theme.inkSoft : nil
        }
        return index == selected ? Theme.sea : nil
    }

    private func check() {
        guard let selected else { return }
        var lines: [String] = []
        if let index = wrongIndex, let right = rightWord {
            lines.append("**\(tokens[index])** should be **\(right)**.")
        }
        if let explain = exercise.explain { lines.append(explain) }
        if selected == wrongIndex {
            model.submit(correct: true, solution: correctSentence, lines: lines)
            speaker.say(correctSentence, recording: content.audioURL(for: exercise.sentence), delay: 0.35)
        } else {
            model.submit(correct: false, solution: correctSentence, lines: ["The wrong word was **\(exercise.answer ?? "")**."] + lines)
        }
    }
}

/// "Can't listen now": skips listening exercises for an hour.
struct CantListenButton: View {
    @ObservedObject var model: LessonModel

    var body: some View {
        if !model.isShowingFeedback {
            Button {
                Settings.pauseListening()
                model.skipAll([.hear, .listen])
            } label: {
                Label("Can't listen now", systemImage: "speaker.slash.fill")
            }
            .font(Theme.rounded(.subheadline, .bold))
            .foregroundStyle(Theme.inkSoft)
            .accessibilityHint("Skips listening exercises for an hour")
        }
    }
}

struct UnsupportedExercise: View {
    @ObservedObject var model: LessonModel

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("This exercise type arrives in a later build.").font(Theme.rounded(.title3))
            Button("Skip") { model.skip() }
                .buttonStyle(ChunkyButtonStyle())
            Spacer()
        }
        .padding(24)
    }
}
