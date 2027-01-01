import SwiftUI
import FlekaCore

/// "What does this mean?", with a NEW WORD tag when the sentence brings a word you just met, or a tag that says that a mistake
/// brought this question.
struct ExerciseTitle: View {
    let title: String
    var isNew = false
    @Environment(\.comeback) private var comeback

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            switch comeback {
            case .similar?: Tag(text: "One more like it", symbol: "arrow.turn.down.right", color: Theme.orangeText)
            case .again?: Tag(text: "Once more", symbol: "arrow.counterclockwise", color: Theme.orangeText)
            case nil: if isNew { Tag(text: "New word") }
            }
            Text(title)
                .font(Theme.heading(26, relativeTo: .title2))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct ComebackKey: EnvironmentKey {
    static let defaultValue: Comeback? = nil
}

extension EnvironmentValues {
    /// Why the exercise on screen is there, if a mistake brought it.
    var comeback: Comeback? {
        get { self[ComebackKey.self] }
        set { self[ComebackKey.self] = newValue }
    }
}

/// A sentence in a bubble that you can tap word by word, with a speaker before it.
struct SentenceBubble: View {
    let exercise: Exercise
    let text: String
    @ObservedObject var model: LessonModel
    var hidden: String? = nil
    var gap: String? = nil
    var english: String? = nil
    /// A word's meaning was closed.
    var closed: () -> Void = {}
    let play: () -> Void
    @EnvironmentObject var speaker: Speaker

    var body: some View {
        SpeakerLine(cast: model.speaker(for: exercise), mood: model.castMood) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .top, spacing: 6) {
                    SpeakerGlyph(action: play)
                    HintText(text: text, senses: model.sentence(for: exercise)?.senses, vocabulary: model.vocabulary, newWords: model.newWords,
                             only: model.tappable(in: exercise), hidden: hidden, gap: gap, lookUp: { spoken, words in
                                 model.lookUp(words)
                                 speaker.say(spoken, by: model.speaker(for: exercise))
                             }, closed: closed)
                }
                if let english {
                    Text(english).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                }
            }
        }
    }
}

/// The English sentence in a bubble; tap a word for the Croatian one.
struct EnglishBubble: View {
    let exercise: Exercise
    let text: String
    @ObservedObject var model: LessonModel
    var closed: () -> Void = {}
    @EnvironmentObject var speaker: Speaker

    var body: some View {
        SpeakerLine(cast: model.speaker(for: exercise), mood: model.castMood) {
            if let sentence = model.sentence(for: exercise), sentence.en == text {
                HintText(english: sentence, vocabulary: model.vocabulary, newWords: model.newWords,
                         only: model.tappable(in: exercise), lookUp: { spoken, words in
                             model.lookUp(words)
                             speaker.say(spoken, by: model.speaker(for: exercise))
                         }, closed: closed)
            } else {
                Text(text)
                    .font(Theme.font(19, .medium, relativeTo: .title3))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// A bubble with a big speaker and a slow one, for listening.
struct ListenBubble: View {
    let cast: Cast
    var mood: CastMood = .neutral
    let play: (_ slow: Bool) -> Void

    var body: some View {
        SpeakerLine(cast: cast, mood: mood, height: 160) {
            HStack(spacing: 18) {
                Button { play(false) } label: {
                    Image(systemName: "speaker.wave.3.fill")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 70, height: 60)
                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Theme.blue)
                            .shadow(color: Theme.blueEdge, radius: 0, y: 4))
                }
                .buttonStyle(PressableStyle())
                .accessibilityLabel("Play")
                Button { play(true) } label: {
                    Image(systemName: "tortoise.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Theme.blueText)
                        .frame(width: 50, height: 50)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Play slowly")
            }
        }
    }
}

// MARK: - Pick the form / complete the ending

struct ChoiceExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State var selected: String?

    private var isEnding: Bool { exercise.type == .chips }
    /// EC 1: the whole word is missing, and what counts is hearing it and picking the letters.
    private var isSpelling: Bool {
        exercise.points?.first?.hasPrefix("ec01.") == true && exercise.prompt == Blank.marker
    }
    private var sentence: Sentence? { model.sentence(for: exercise) }

    private var title: String {
        if isSpelling { return Settings.listeningAllowed ? "Listen. How is it spelled?" : "How is it spelled?" }
        return isEnding ? "Complete the word" : "Fill in the gap"
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    ExerciseTitle(title: title, isNew: hasNewWord)
                    SentenceBubble(exercise: exercise, text: exercise.prompt ?? "", model: model, hidden: gapWord,
                                   gap: selected, english: exercise.en) { play() }
                    FlowLayout(spacing: 12, lineSpacing: 12, centered: true) {
                        ForEach(exercise.options ?? [], id: \.self) { option in
                            Button {
                                answer(option)
                            } label: {
                                WordTile(text: isEnding ? "-\(option)" : option, hidden: option == selected && !model.isShowingFeedback,
                                         tint: tint(option))
                            }
                            .accessibilityHint("Answers right away")
                            .buttonStyle(PressableStyle())
                            .accessibilityAddTraits(option == selected ? .isSelected : [])
                        }
                    }
                    .padding(.top, 20)
                    .allowsHitTesting(!model.isShowingFeedback)
                }
                .padding(20)
            }
            CheckBar(model: model, canCheck: selected != nil, autoCheck: true, giveUp: {
                model.giveUp(solution: exercise.answer.map { Blank.fill(exercise.prompt ?? "", with: $0).sentence })
            }, check: check)
        }
        .onAppear {
            if isSpelling && Settings.listeningAllowed { play() }
        }
    }

    /// One tap answers: the word drops into the gap, then it's checked.
    private func answer(_ option: String) {
        guard selected == nil, !model.isShowingFeedback else { return }
        withAnimation(.spring(response: 0.16, dampingFraction: 0.85)) { selected = option }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) { check() }
    }

    private var hasNewWord: Bool {
        !Set(model.words(for: exercise).map(\.lemma)).isDisjoint(with: model.newWords)
    }

    private func tint(_ option: String) -> Color? {
        guard model.isShowingFeedback else { return nil }
        if option == exercise.answer { return Theme.greenText }
        return option == selected ? Theme.redText : nil
    }

    private var gapWord: String? {
        exercise.answer.map { Blank.fill(exercise.prompt ?? "", with: $0).word }
    }

    private func play() {
        let text = exercise.answer.map { Blank.fill(exercise.prompt ?? "", with: $0).sentence } ?? sentence?.hr ?? ""
        if model.isShowingFeedback || isSpelling {
            speaker.say(text, by: model.speaker(for: exercise), recording: content.audioURL(for: exercise.sentence))
        } else {
            // Before answering, read the sentence with a pause where the gap is.
            speaker.say((exercise.prompt ?? "").replacingOccurrences(of: Blank.marker, with: "…"), by: model.speaker(for: exercise))
        }
    }

    private func check() {
        guard let selected, let answer = exercise.answer else { return }
        let prompt = exercise.prompt ?? ""
        let expected = Blank.fill(prompt, with: answer)
        if selected == answer {
            model.submit(correct: true)
            speaker.say(expected.sentence, by: model.speaker(for: exercise), recording: content.audioURL(for: exercise.sentence), delay: 0.35)
        } else {
            let typed = Blank.fill(prompt, with: selected)
            let result = AnswerChecker.check(typed.sentence, accepted: [expected.sentence], lexicon: model.lexicon)
            var lines = result.diagnoses.map(\.message)
            if let explain = exercise.explain { lines.append(explain) }
            model.submit(correct: false, solution: expected.sentence, typed: typed.sentence, lines: lines, picked: selected)
        }
    }
}

// MARK: - What does it mean?

/// "What does this mean?", or a question about the sentence ("Who is Ana waiting for?"). In a `heard` item you only hear
/// the sentence; its text comes with the result.
struct MeaningExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State var selected: String?

    private var sentence: Sentence? { model.sentence(for: exercise) }
    private var isListening: Bool { exercise.type == .heard }

    private var title: String {
        switch exercise.type {
        case .ask?: return exercise.en ?? ""
        case .heard?: return "Listen. What does it mean?"
        default: return "What does this mean?"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    ExerciseTitle(title: title, isNew: hasNewWord)
                    if isListening && !model.isShowingFeedback {
                        ListenBubble(cast: model.speaker(for: exercise), mood: model.castMood) { slow in play(slow: slow) }
                    } else {
                        SentenceBubble(exercise: exercise, text: exercise.prompt ?? sentence?.hr ?? "", model: model) { play() }
                    }
                    VStack(spacing: 12) {
                        ForEach(exercise.options ?? [], id: \.self) { option in
                            OptionButton(text: option, look: look(option)) {
                                answer(option)
                            }
                            .accessibilityHint("Answers right away")
                        }
                    }
                    .allowsHitTesting(!model.isShowingFeedback)
                    if isListening { CantListenButton(model: model) }
                }
                .padding(20)
            }
            CheckBar(model: model, canCheck: selected != nil, autoCheck: true, giveUp: {
                model.giveUp(solution: exercise.answer)
            }, check: check)
        }
        .onAppear { play() }
    }

    /// One tap answers.
    private func answer(_ option: String) {
        guard selected == nil, !model.isShowingFeedback else { return }
        withAnimation(.easeOut(duration: 0.1)) { selected = option }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { check() }
    }

    private var hasNewWord: Bool {
        !Set(model.words(for: exercise).map(\.lemma)).isDisjoint(with: model.newWords)
    }

    private func play(slow: Bool = false) {
        guard let sentence else { return }
        speaker.say(sentence.hr, by: model.speaker(for: exercise), recording: content.audioURL(for: sentence.id), slow: slow)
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
        let why = exercise.explain.map { [$0] } ?? []
        if selected == exercise.answer {
            // After a question, the reason is worth reading either way.
            model.submit(correct: true, lines: exercise.type == .ask ? why : [])
        } else {
            model.submit(correct: false, solution: exercise.answer, lines: why, picked: selected)
        }
    }
}

// MARK: - Which one says it?

/// The English, and Croatian sentences that are an ending or a word apart.
struct SentenceChoiceExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State var selected: String?

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    ExerciseTitle(title: "How do you say this?")
                    EnglishBubble(exercise: exercise, text: exercise.en ?? "", model: model)
                    VStack(spacing: 12) {
                        ForEach(exercise.options ?? [], id: \.self) { option in
                            OptionButton(text: option, look: look(option)) { answer(option) }
                                .accessibilityHint("Answers right away")
                        }
                    }
                    .allowsHitTesting(!model.isShowingFeedback)
                }
                .padding(20)
            }
            CheckBar(model: model, canCheck: selected != nil, autoCheck: true, giveUp: {
                model.giveUp(solution: exercise.answer)
            }, check: check)
        }
    }

    /// One tap answers.
    private func answer(_ option: String) {
        guard selected == nil, !model.isShowingFeedback else { return }
        withAnimation(.easeOut(duration: 0.1)) { selected = option }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { check() }
    }

    private func look(_ option: String) -> OptionButton.Look {
        if model.isShowingFeedback {
            if option == exercise.answer { return .correct }
            return option == selected ? .wrong : .idle
        }
        return option == selected ? .selected : .idle
    }

    private func check() {
        guard let selected, let answer = exercise.answer else { return }
        if selected == answer {
            model.submit(correct: true)
            speaker.say(answer, by: model.speaker(for: exercise), recording: content.audioURL(for: exercise.sentence), delay: 0.35)
        } else {
            let result = AnswerChecker.check(selected, accepted: [answer], lexicon: model.lexicon)
            model.submit(correct: false, solution: answer, typed: selected,
                         lines: result.diagnoses.map(\.message) + [exercise.explain].compactMap { $0 }, picked: selected, result: result)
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
                VStack(alignment: .leading, spacing: 22) {
                    ExerciseTitle(title: listening ? "Tap what you hear" : "Write this in Croatian")
                    if listening {
                        ListenBubble(cast: model.speaker(for: exercise), mood: model.castMood) { slow in play(slow: slow) }
                    } else if let en = exercise.en {
                        EnglishBubble(exercise: exercise, text: en, model: model)
                    }
                    TileBuilder(tiles: tiles, picked: $picked)
                    if listening { CantListenButton(model: model) }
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
        speaker.say(sentence.hr, by: model.speaker(for: exercise), recording: content.audioURL(for: sentence.id), slow: slow)
    }

    private func check() {
        let built = picked.map { tiles[$0] }.joined(separator: " ")
        let result = AnswerChecker.check(built, accepted: exercise.acceptedAnswers, lexicon: model.lexicon)
        let feedback = model.feedback(for: result, exercise: exercise)
        model.submit(correct: result.accepted, solution: feedback.solution, typed: built, lines: feedback.lines,
                     result: result)
        if result.accepted {
            speaker.say(result.closestAnswer, by: model.speaker(for: exercise), recording: content.audioURL(for: exercise.sentence), delay: 0.35)
        }
    }
}

/// Tiles to put a sentence together. The ones you pick move up to two ruled lines, and a tap there puts them back.
struct TileBuilder: View {
    let tiles: [String]
    @Binding var picked: [Int]

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            answerLines
            FlowLayout(spacing: 10, lineSpacing: 12, centered: true) {
                ForEach(tiles.indices, id: \.self) { index in
                    let used = picked.contains(index)
                    Button {
                        picked.append(index)
                        Haptics.tap()
                        SoundFX.shared.play(.tap)
                    } label: {
                        WordTile(text: tiles[index], hidden: used)
                    }
                    .buttonStyle(PressableStyle())
                    .disabled(used)
                }
            }
            .padding(.top, 8)
        }
    }

    /// The tiles you've picked, sitting on two ruled lines.
    private var answerLines: some View {
        FlowLayout(spacing: 8, lineSpacing: 10) {
            ForEach(picked, id: \.self) { index in
                Button {
                    picked.removeAll { $0 == index }
                    Haptics.tap()
                    SoundFX.shared.play(.tap)
                } label: {
                    WordTile(text: tiles[index])
                }
                .buttonStyle(PressableStyle())
            }
        }
        .frame(maxWidth: .infinity, minHeight: 124, alignment: .topLeading)
        .background(alignment: .top) {
            VStack(spacing: 0) {
                Spacer().frame(height: 58)
                Rectangle().fill(Theme.line).frame(height: 2)
                Spacer().frame(height: 60)
                Rectangle().fill(Theme.line).frame(height: 2)
            }
        }
        .accessibilityLabel(picked.isEmpty ? "Your answer, empty" : "Your answer: " + picked.map { tiles[$0] }.joined(separator: " "))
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
                VStack(alignment: .leading, spacing: 20) {
                    ExerciseTitle(title: isListening ? "Type what you hear" : "Write this in Croatian")
                    if isListening {
                        ListenBubble(cast: model.speaker(for: exercise), mood: model.castMood) { slow in play(slow: slow) }
                    } else if let en = exercise.en {
                        // The bubble may take the keyboard away; closing it brings it back.
                        EnglishBubble(exercise: exercise, text: en, model: model) {
                            if !model.isShowingFeedback { focused = true }
                        }
                    }
                    TextField("Type in Croatian", text: $text, axis: .vertical)
                        .font(Theme.font(19, .medium, relativeTo: .title3))
                        .foregroundStyle(Theme.ink)
                        .textInputAutocapitalization(.sentences)
                        .autocorrectionDisabled()
                        .focused($focused)
                        .lineLimit(3...6)
                        .padding(16)
                        .frame(minHeight: 120, alignment: .topLeading)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.surface))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(focused ? Theme.blue : Theme.line, lineWidth: 2))
                        .disabled(model.isShowingFeedback)
                    DiacriticKeys { letter in
                        text.append(letter)
                        SoundFX.shared.play(.tap)
                    }
                    .disabled(model.isShowingFeedback)
                    if isListening { CantListenButton(model: model) }
                }
                .padding(20)
            }
            CheckBar(model: model, canCheck: !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, giveUp: {
                focused = false
                model.giveUp(solution: isListening ? sentence?.hr : exercise.acceptedAnswers.first)
            }, check: check)
        }
        .environment(\.typedText, text)  // typing closes a word hint
        .onAppear {
            if isListening { play(slow: false) }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { focused = true }
        }
    }

    private func play(slow: Bool) {
        guard let sentence else { return }
        speaker.say(sentence.hr, by: model.speaker(for: exercise), recording: content.audioURL(for: sentence.id), slow: slow)
    }

    private func check() {
        focused = false
        let result = AnswerChecker.check(text, accepted: exercise.acceptedAnswers, lexicon: model.lexicon)
        let feedback = model.feedback(for: result, exercise: exercise)
        model.submit(correct: result.accepted, solution: feedback.solution ?? (result.accepted ? nil : result.closestAnswer),
                     typed: text, lines: feedback.lines, result: result)
        if result.accepted && !isListening {
            speaker.say(result.closestAnswer, by: model.speaker(for: exercise), recording: content.audioURL(for: exercise.sentence), delay: 0.35)
        }
    }
}

// MARK: - Type the missing word

/// The sentence with a gap, and the word to start from: "Which form of brat fits?"
struct FillExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State private var text = ""
    @FocusState private var focused: Bool

    private var prompt: String { exercise.prompt ?? "" }
    private var word: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ExerciseTitle(title: "Type the missing word")
                    SentenceBubble(exercise: exercise, text: prompt, model: model, hidden: exercise.answer, gap: word.isEmpty ? nil : word,
                                   english: exercise.en, closed: { if !model.isShowingFeedback { focused = true } }) { play() }
                    if let hint = exercise.hint {
                        Text(rich("Which form of **\(hint)** fits?"))
                            .font(Theme.font(17, .medium, relativeTo: .body))
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    WordField(text: $text, focused: $focused) { if word.isEmpty { focused = true } else { check() } }
                        .disabled(model.isShowingFeedback)
                }
                .padding(20)
            }
            CheckBar(model: model, canCheck: !word.isEmpty, giveUp: {
                focused = false
                model.giveUp(solution: exercise.acceptedAnswers.first)
            }, check: check)
        }
        .environment(\.typedText, text)  // typing closes a word hint
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { focused = true }
        }
    }

    private func play() {
        if model.isShowingFeedback {
            speaker.say(exercise.acceptedAnswers.first ?? "", by: model.speaker(for: exercise), recording: content.audioURL(for: exercise.sentence))
        } else {
            speaker.say(prompt.replacingOccurrences(of: Blank.marker, with: "…"), by: model.speaker(for: exercise))
        }
    }

    private func check() {
        focused = false
        // The whole sentence is fine too.
        let whole = AnswerChecker.check(word, accepted: exercise.acceptedAnswers, lexicon: model.lexicon)
        let typed = whole.accepted ? word : Blank.fill(prompt, with: word).sentence
        let result = whole.accepted ? whole : AnswerChecker.check(typed, accepted: exercise.acceptedAnswers, lexicon: model.lexicon)
        let feedback = model.feedback(for: result, exercise: exercise)
        model.submit(correct: result.accepted, solution: feedback.solution, typed: typed, lines: feedback.lines, result: result)
        if result.accepted {
            speaker.say(result.closestAnswer, by: model.speaker(for: exercise), recording: content.audioURL(for: exercise.sentence), delay: 0.35)
        }
    }
}

/// One line for one word, with the hooked letters below. Return checks.
struct WordField: View {
    @Binding var text: String
    var focused: FocusState<Bool>.Binding
    let submit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            TextField("Type the word", text: $text)
                .font(Theme.font(19, .medium, relativeTo: .title3))
                .foregroundStyle(Theme.ink)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .focused(focused)
                .onSubmit(submit)
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.surface))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(focused.wrappedValue ? Theme.blue : Theme.line, lineWidth: 2))
            DiacriticKeys { letter in
                text.append(letter)
                SoundFX.shared.play(.tap)
            }
        }
    }
}

/// č ć š ž đ, for keyboards without Croatian letters.
struct DiacriticKeys: View {
    let type: (String) -> Void

    var body: some View {
        HStack(spacing: 8) {
            ForEach(["č", "ć", "š", "ž", "đ"], id: \.self) { letter in
                Button(letter) {
                    Haptics.tap()
                    type(letter)
                }
                    .font(Theme.font(19, .bold, relativeTo: .title3))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 48, height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.bg)
                            .shadow(color: Theme.line, radius: 0, y: 2)
                    )
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.line, lineWidth: 2))
                    .buttonStyle(PressableStyle())
            }
        }
    }
}

// MARK: - Speaking

/// A sentence to read aloud, or, in a `say` item, to say with only the English to go by.
struct SpeakExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @StateObject var recognizer = SpeechRecognizer()

    private var sentence: Sentence? { model.sentence(for: exercise) }
    private var isUnaided: Bool { exercise.type == .say }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    ExerciseTitle(title: isUnaided ? "Say it in Croatian" : "Speak this sentence")
                    Group {
                        if isUnaided, let en = exercise.en {
                            EnglishBubble(exercise: exercise, text: en, model: model)
                        } else if let sentence {
                            SentenceBubble(exercise: exercise, text: sentence.hr, model: model, english: sentence.en) {
                                speaker.say(sentence.hr, by: model.speaker(for: exercise), recording: content.audioURL(for: sentence.id))
                            }
                        }
                    }
                    .allowsHitTesting(!recognizer.isListening)  // the voice would cut off the microphone
                    Group {
                        if recognizer.isListening {
                            Button { recognizer.finish() } label: {
                                Label("Done", systemImage: "stop.fill")
                            }
                            .buttonStyle(ChunkyButtonStyle(.danger, height: 64))
                        } else {
                            Button {
                                speaker.stop()  // a sentence still on its way would cut off the microphone
                                Task { await recognizer.start() }
                            } label: {
                                Label(recognizer.transcript.isEmpty ? "Tap to speak" : "Say it again", systemImage: "mic.fill")
                            }
                            .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
                            .frame(minHeight: 64)
                        }
                    }
                    .disabled(model.isShowingFeedback)
                    .padding(.top, 8)
                    if !recognizer.transcript.isEmpty || recognizer.isListening {
                        Text(recognizer.transcript.isEmpty ? "Listening…" : recognizer.transcript)
                            .font(Theme.font(19, .medium, relativeTo: .title3))
                            .foregroundStyle(recognizer.transcript.isEmpty ? Theme.inkSoft : Theme.ink)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    switch recognizer.state {
                    case .denied:
                        Text("Allow microphone and speech recognition for Fleka in Settings.").foregroundStyle(Theme.redText)
                    case let .unavailable(message):
                        Text(message).foregroundStyle(Theme.redText)
                    default:
                        EmptyView()
                    }
                    if !model.isShowingFeedback {
                        Button {
                            recognizer.stop()
                            Settings.pauseSpeaking()
                            model.skipAll([.speak, .say])
                        } label: {
                            Text("Can't speak now").capsLabel(Theme.blueText, size: 15)
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityHint("Skips speaking exercises for an hour")
                    }
                }
                .padding(20)
            }
            CheckBar(model: model, canCheck: !recognizer.transcript.isEmpty && !recognizer.isListening, giveUp: isUnaided ? giveUp : nil) {
                recognizer.stop()  // lets go of the microphone, so the voice can answer
                if isUnaided { checkUnaided() } else { check() }
            }
        }
        .onDisappear { recognizer.stop() }
    }

    /// Nothing was there to read, so every word counts, and any way to say it does. You see and hear the usual one either way.
    private func checkUnaided() {
        let answers = exercise.acceptedAnswers
        let said = SpeechMatcher.spelled(recognizer.transcript, like: answers)
        let result = AnswerChecker.check(said, accepted: answers, lexicon: model.lexicon)
        let isRight = result.accepted
        if isRight || SpeechMatcher.best(transcript: said, answers: answers).verdict != .retry { model.countSpoken() }
        let heard = "We heard: \(recognizer.transcript)"
        model.submit(correct: isRight, solution: answers.first, typed: said,
                     lines: isRight ? [heard] : [heard] + result.spokenRemarks + [exercise.explain].compactMap { $0 })
        playAnswer()
    }

    private func giveUp() {
        recognizer.stop()
        model.giveUp(solution: exercise.acceptedAnswers.first)
        playAnswer()
    }

    private func playAnswer() {
        speaker.say(exercise.acceptedAnswers.first ?? "", by: model.speaker(for: exercise), recording: content.audioURL(for: exercise.sentence), delay: 0.5)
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
            model.submit(correct: false, solution: score.answer, lines: [heard, "Missing: \(score.missing.joined(separator: ", "))"],
                         picked: recognizer.transcript)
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
                VStack(alignment: .leading, spacing: 22) {
                    ExerciseTitle(title: "Tap the matching pairs")
                    // Row by row, so both columns keep the same height.
                    VStack(spacing: 14) {
                        ForEach(Array(zip(left, right)), id: \.0) { word, meaning in
                            HStack(spacing: 14) {
                                OptionButton(text: word, look: look(word, picked: pickedLeft), fills: true) { tapLeft(word) }
                                    .disabled(matched.contains(word))
                                    .opacity(matched.contains(word) ? 0.45 : 1)
                                OptionButton(text: meaning, picture: picture(for: meaning), look: look(meaning, picked: pickedRight), fills: true) { tapRight(meaning) }
                                    .disabled(matched.contains(meaning))
                                    .opacity(matched.contains(meaning) ? 0.45 : 1)
                            }
                            .fixedSize(horizontal: false, vertical: true)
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

    /// Words a picture shows clearly are matched to it, without the detour through English.
    private func picture(for meaning: String) -> String? {
        pairs.first { $0[1] == meaning }.flatMap { model.vocabulary.entry($0[0])?.clearPicture }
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
        Haptics.tap()
        tryMatch()
        DispatchQueue.main.async { speaker.say(word) }
    }

    private func tapRight(_ meaning: String) {
        pickedRight = meaning
        Haptics.tap()
        SoundFX.shared.play(.tap)
        tryMatch()
    }

    private func tryMatch() {
        guard let word = pickedLeft, let meaning = pickedRight else { return }
        pickedLeft = nil
        pickedRight = nil
        if pairs.contains(where: { $0[0] == word && $0[1] == meaning }) {
            withAnimation(.easeOut(duration: 0.12)) {
                matched.insert(word)
                matched.insert(meaning)
            }
            SoundFX.shared.play(.match)
            Haptics.success()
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

/// Tap the wrong word and type it right. Now and then nothing is wrong, and that's the answer.
struct SpotExercise: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @State private var selected: Int?
    @State private var text = ""
    @FocusState private var focused: Bool

    private var tokens: [String] { exercise.tiles ?? [] }
    private var correctSentence: String { exercise.acceptedAnswers.first ?? "" }
    private var word: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var canCheck: Bool {
        guard let selected, !word.isEmpty else { return false }
        return word.lowercased() != tokens[selected].lowercased()
    }
    private var wasRight: Bool {
        if case let .feedback(feedback) = model.phase { return feedback.correct }
        return false
    }

    /// Where the wrong word is, if there is one, and what it should be.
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
                VStack(alignment: .leading, spacing: 22) {
                    ExerciseTitle(title: "Is there a mistake?")
                    if let en = exercise.en {
                        EnglishBubble(exercise: exercise, text: en, model: model) {
                            if selected != nil && !model.isShowingFeedback { focused = true }
                        }
                    }
                    Text("Tap a wrong word to correct it.").capsLabel(Theme.inkSoft, size: 14)
                    FlowLayout(spacing: 10, lineSpacing: 12, centered: true) {
                        ForEach(tokens.indices, id: \.self) { index in
                            Button { select(index) } label: {
                                WordTile(text: shown(index), tint: tint(index))
                            }
                            .accessibilityHint("Opens a field to correct it")
                            .buttonStyle(PressableStyle())
                            .accessibilityAddTraits(selected == index ? .isSelected : [])
                        }
                    }
                    .padding(.vertical, 6)
                    if !model.isShowingFeedback {
                        if selected != nil {
                            WordField(text: $text, focused: $focused) { if canCheck { check() } else { focused = true } }
                        }
                        Button("There's no mistake", action: approve)
                            .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .allowsHitTesting(!model.isShowingFeedback)
            }
            CheckBar(model: model, canCheck: canCheck, giveUp: {
                focused = false
                model.giveUp(solution: correctSentence, line: correction)
            }, check: check)
        }
        .environment(\.typedText, text)  // typing closes a word hint
    }

    /// Opens a word for correction, with its letters already there. Another tap closes it.
    private func select(_ index: Int) {
        guard !model.isShowingFeedback else { return }
        Haptics.tap()
        SoundFX.shared.play(.tap)
        if selected == index {
            focused = false
            selected = nil
        } else {
            text = tokens[index]
            selected = index
            // The field has to be there before it can have the keyboard.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { focused = true }
        }
    }

    /// The sentence shows your correction, until it turns out wrong.
    private func shown(_ index: Int) -> String {
        index == selected && !word.isEmpty && (wasRight || !model.isShowingFeedback) ? word : tokens[index]
    }

    private func tint(_ index: Int) -> Color? {
        guard model.isShowingFeedback else { return index == selected ? Theme.blueText : nil }
        if index == wrongIndex { return wasRight ? Theme.greenText : Theme.redText }
        return index == selected ? Theme.inkSoft : nil
    }

    private func check() {
        guard let selected, canCheck else { return }
        focused = false
        var words = tokens
        words[selected] = word
        let typed = words.joined(separator: " ")
        guard wrongIndex != nil else { return miss(typed: typed) }
        let result = AnswerChecker.check(typed, accepted: exercise.acceptedAnswers, lexicon: model.lexicon)
        guard result.accepted || selected == wrongIndex else { return miss(typed: typed) }
        let feedback = model.feedback(for: result, exercise: exercise)
        let why = result.accepted ? exercise.explain.map { [$0] } ?? [] : []  // a wrong answer brings it along
        model.submit(correct: result.accepted, solution: feedback.solution ?? correctSentence, typed: typed, lines: feedback.lines + why,
                     result: result)
        if result.accepted { play(result.closestAnswer) }
    }

    private func approve() {
        focused = false
        guard wrongIndex == nil else { return miss(typed: nil) }
        selected = nil
        model.submit(correct: true)
        play(correctSentence)
    }

    private var correction: String {
        guard let index = wrongIndex, let right = rightWord else { return "Nothing was wrong here." }
        return "**\(tokens[index])** should be **\(right)**."
    }

    /// You overlooked the mistake, or saw one that isn't there.
    private func miss(typed: String?) {
        model.submit(correct: false, solution: correctSentence, typed: typed, lines: [correction, exercise.explain].compactMap { $0 })
    }

    private func play(_ sentence: String) {
        speaker.say(sentence, by: model.speaker(for: exercise), recording: content.audioURL(for: exercise.sentence), delay: 0.35)
    }
}

/// "Can't listen now": skips listening exercises for an hour.
struct CantListenButton: View {
    @ObservedObject var model: LessonModel

    var body: some View {
        if !model.isShowingFeedback {
            Button {
                Settings.pauseListening()
                model.skipAll([.hear, .heard, .listen])
            } label: {
                Text("Can't listen now").capsLabel(Theme.blueText, size: 15)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
            .accessibilityHint("Skips listening exercises for an hour")
        }
    }
}

struct UnsupportedExercise: View {
    @ObservedObject var model: LessonModel

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("This exercise type arrives in a later build.").font(Theme.rounded(.title3)).foregroundStyle(Theme.ink)
            Button("Skip") { model.skip() }
                .buttonStyle(ChunkyButtonStyle())
            Spacer()
        }
        .padding(24)
    }
}
