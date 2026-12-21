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
                    Text(isEnding ? "Complete the word" : "Pick the right form").font(Theme.rounded(.title2))
                    if let en = exercise.en {
                        Text(en).font(Theme.rounded(.body, .medium)).foregroundStyle(.secondary)
                    }
                    promptText
                        .font(Theme.rounded(.title, .semibold))
                        .padding(.vertical, 8)
                    WordHelp(exercise: exercise, model: model, hidden: gapWord)
                    VStack(spacing: 12) {
                        ForEach(exercise.options ?? [], id: \.self) { option in
                            OptionButton(text: isEnding ? "-\(option)" : option, selected: selected == option) {
                                selected = option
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
            speaker.say(expected.sentence, recording: content.audioURL(for: exercise.sentence))
        } else {
            let typed = Blank.fill(prompt, with: selected)
            let result = AnswerChecker.check(typed.sentence, accepted: [expected.sentence], lexicon: model.lexicon)
            var lines = result.diagnoses.map(\.message)
            if let explain = exercise.explain { lines.append(explain) }
            model.submit(correct: false, solution: expected.sentence, lines: lines)
        }
    }
}

// MARK: - Sentence builder

struct BuildExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State var picked: [Int] = []

    private var tiles: [String] { exercise.tiles ?? [] }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Build the sentence").font(Theme.rounded(.title2))
                    if let en = exercise.en {
                        Text(en).font(Theme.rounded(.title3, .medium))
                    }
                    WordHelp(exercise: exercise, model: model)
                    FlowLayout(spacing: 8) {
                        ForEach(picked, id: \.self) { index in
                            Button {
                                picked.removeAll { $0 == index }
                                Haptics.tap()
                            } label: {
                                WordTile(text: tiles[index])
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity, minHeight: 110, alignment: .topLeading)
                    .padding(.vertical, 8)
                    .overlay(alignment: .bottom) { Divider() }
                    FlowLayout(spacing: 8) {
                        ForEach(tiles.indices, id: \.self) { index in
                            let used = picked.contains(index)
                            Button {
                                picked.append(index)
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
                model.giveUp(solution: exercise.acceptedAnswers.first)
            }, check: check)
        }
    }

    private func check() {
        let sentence = picked.map { tiles[$0] }.joined(separator: " ")
        let result = AnswerChecker.check(sentence, accepted: exercise.acceptedAnswers, lexicon: model.lexicon)
        let feedback = model.feedback(for: result, exercise: exercise)
        model.submit(correct: result.accepted, solution: feedback.solution, lines: feedback.lines)
        if result.accepted {
            speaker.say(result.closestAnswer, recording: content.audioURL(for: exercise.sentence))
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
                    Text(isListening ? "Type what you hear" : "Write this in Croatian").font(Theme.rounded(.title2))
                    if isListening {
                        ListenButtons { slow in play(slow: slow) }
                    } else if let en = exercise.en {
                        Text(en).font(Theme.rounded(.title3, .medium))
                    }
                    WordHelp(exercise: exercise, model: model, showNew: !isListening)
                    TextField("Type in Croatian", text: $text, axis: .vertical)
                        .font(Theme.rounded(.title3, .medium))
                        .textInputAutocapitalization(.sentences)
                        .autocorrectionDisabled()
                        .focused($focused)
                        .lineLimit(2...5)
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemBackground)))
                        .disabled(model.isShowingFeedback)
                    HStack(spacing: 8) {
                        ForEach(["č", "ć", "š", "ž", "đ"], id: \.self) { letter in
                            Button(letter) { text.append(letter) }
                                .font(Theme.rounded(.title3, .semibold))
                                .frame(width: 44, height: 40)
                                .background(RoundedRectangle(cornerRadius: 10).stroke(Color(.systemGray4), lineWidth: 1.5))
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
                     lines: feedback.lines)
        if result.accepted && !isListening {
            speaker.say(result.closestAnswer, recording: content.audioURL(for: exercise.sentence))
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
                    Text("Say this sentence").font(Theme.rounded(.title2))
                    if let sentence {
                        Button {
                            speaker.say(sentence.hr, recording: content.audioURL(for: sentence.id))
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "speaker.wave.2.fill").foregroundStyle(Theme.sea)
                                Text(sentence.hr).font(Theme.rounded(.title, .semibold)).foregroundStyle(.primary)
                            }
                        }
                        .buttonStyle(.plain)
                        Text(sentence.en).font(Theme.rounded(.body, .medium)).foregroundStyle(.secondary)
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
                                .background(Circle().fill(recognizer.isListening ? Theme.red : Theme.sea))
                                .shadow(color: (recognizer.isListening ? Theme.redDark : Theme.seaDark), radius: 0, x: 0, y: 5)
                        }
                        .buttonStyle(.plain)
                        .disabled(model.isShowingFeedback)
                        Spacer()
                    }
                    .padding(.vertical, 12)
                    Text(statusText)
                        .font(Theme.rounded(.title3, .medium))
                        .foregroundStyle(recognizer.transcript.isEmpty ? Color.secondary : Color.primary)
                    switch recognizer.state {
                    case .denied:
                        Text("Allow microphone and speech recognition for Fleka in Settings.").foregroundStyle(Theme.red)
                    case let .unavailable(message):
                        Text(message).foregroundStyle(Theme.red)
                    default:
                        EmptyView()
                    }
                    if !model.isShowingFeedback {
                        Button("Can't speak right now") {
                            recognizer.stop()
                            model.skip()
                        }
                        .font(Theme.rounded(.subheadline))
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
            model.submit(correct: true, lines: [heard])
        case .almost:
            model.submit(correct: true, solution: score.answer, lines: [heard, "Almost: listen for \(score.missing.joined(separator: ", "))"])
        case .retry:
            model.submit(correct: false, solution: score.answer, lines: [heard, "Missing: \(score.missing.joined(separator: ", "))"])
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
