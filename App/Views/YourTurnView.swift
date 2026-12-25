import SwiftUI
import FlekaCore

/// The last step of a chapter, and the writing tasks in Practice: you say or write something of your own. With a Gemini key it becomes a short chat, in which
/// every answer is checked and Grandma asks back. Without one, you compare with an example.
struct YourTurnView: View {
    let tasks: [WritingPrompt]
    let chapter: Chapter
    @ObservedObject var model: LessonModel
    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var content: ContentStore
    @EnvironmentObject private var speaker: Speaker
    @State private var task: WritingPrompt?
    @State private var turns: [Turn] = []
    @State private var text = ""
    @State private var spoken = false
    @State private var checking = false
    @State private var failure: String?
    @State private var showExample = false
    @State private var showStart = false
    /// You're having another go at your last answer, which has been counted already.
    @State private var retrying = false

    /// One answer of yours, what was wrong with it, and what Grandma said to it.
    private struct Turn: Identifiable {
        let id: Int
        let text: String
        let result: GradeResult
        let reply: StoryLine?
    }

    private var isOver: Bool { showExample || turns.count >= model.ownAnswers }
    /// Until you start on the next answer, you can put the last one right.
    private var canRetry: Bool {
        !checking && (showExample || (trimmed.isEmpty && turns.last.map { !$0.result.isCorrect } ?? false))
    }
    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Tag(text: "Your turn", symbol: "bubble.left.fill", color: Theme.tealText)
                        if let task { question(task) }
                        ForEach(turns) { turn in
                            OwnAnswer(text: turn.text)
                            if let task { GradeCard(result: turn.result, typed: turn.text, task: task) }
                            if let reply = turn.reply {
                                StoryLineView(line: reply, isCurrent: turn.id == turns.count - 1, done: true, model: model)
                            }
                        }
                        if !isOver {
                            if let start = turns.last?.result.reply?.start, !start.isEmpty { self.start(start) }
                            AnswerField(text: $text, spoken: $spoken, enabled: !checking)
                        }
                        if canRetry { textButton("Try again", action: retry) }
                        if checking { ReadingLine() }
                        if let failure {
                            Label(failure, systemImage: "exclamationmark.triangle.fill")
                                .font(Theme.font(16, .semibold, relativeTo: .subheadline))
                                .foregroundStyle(Theme.redText)
                        }
                        if showExample, let task {
                            OwnAnswer(text: text)
                            ExampleCard(example: task.example)
                        }
                        if GeminiGrader.hasKey {
                            Text("Your answers are sent to Google Gemini, which checks them and speaks for Grandma.")
                                .font(Theme.font(13, .medium, relativeTo: .caption)).foregroundStyle(Theme.muted)
                        }
                        Color.clear.frame(height: 1).id("end")
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .onChange(of: turns.count) { _, _ in scroll(proxy) }
                .onChange(of: showExample) { _, _ in scroll(proxy) }
            }
            buttons
        }
        .onAppear {
            // One you haven't done yet, if there is one.
            if task == nil { task = tasks.first { !store.isWritingDone($0.id) } ?? tasks.randomElement() }
            demo()
        }
        .onDisappear { speaker.stop() }
    }

    private func question(_ task: WritingPrompt) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SpeakerLine(cast: .baka, mood: checking && turns.isEmpty ? .thinking : .neutral) {
                Text(task.task)
                    .font(Theme.font(19, .medium, relativeTo: .title3))
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let hints = task.hint, !hints.isEmpty, turns.isEmpty { HintChips(hints: hints) }
        }
    }

    /// The first words of an answer, if you don't know how to begin.
    @ViewBuilder private func start(_ words: String) -> some View {
        if showStart {
            HintChips(hints: [words.trimmingCharacters(in: CharacterSet(charactersIn: " .…")) + " …"])
        } else {
            textButton("Give me a start") { withAnimation(.easeOut(duration: 0.1)) { showStart = true } }
                .disabled(checking)
        }
    }

    private func textButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title) {
            Haptics.tap()
            action()
        }
        .font(Theme.font(15, .bold, relativeTo: .subheadline))
        .foregroundStyle(Theme.blueText)
        .frame(minHeight: 44)
    }

    private var buttons: some View {
        VStack(spacing: 12) {
            if isOver {
                Button("Finish") { model.finishYourTurn() }
                    .buttonStyle(ChunkyButtonStyle())
            } else if GeminiGrader.hasKey {
                Button("Check") { Task { await check() } }
                    .buttonStyle(ChunkyButtonStyle())
                    .disabled(trimmed.isEmpty || checking)
                if !turns.isEmpty || retrying {
                    Button("Enough for today") { model.finishYourTurn() }
                        .buttonStyle(OutlineButtonStyle(text: Theme.inkSoft))
                        .disabled(checking)
                } else if failure != nil {
                    Button("Compare with the example", action: compare)
                        .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
                        .disabled(trimmed.isEmpty || checking)
                }
            } else {
                Button("Compare with the example", action: compare)
                    .buttonStyle(ChunkyButtonStyle())
                    .disabled(trimmed.isEmpty)
            }
        }
        .padding(20)
        .background(Theme.bg)
    }

    private func check() async {
        guard let task else { return }
        let answer = trimmed
        let earlier = turns.compactMap { turn in turn.reply.map { Chat.Exchange(you: turn.result.corrected, grandma: $0.hr) } }
        checking = true
        failure = nil
        defer { checking = false }
        do {
            // You answer the chapter's task first, then Grandma.
            let result = try await GeminiGrader.grade(answer, task: earlier.isEmpty ? task.task : "Answer Grandma's last question.",
                                                      chapter: chapter.number,
                                                      chat: Chat.after(answer: turns.count + 1, chapter: chapter.number), earlier: earlier,
                                                      words: Grading.words(store.progress.seenWords, vocabulary: model.vocabulary))
            let reply = result.reply.map { StoryLine(id: "reply\(turns.count)", hr: $0.hr, en: $0.en, who: "baka") }
            turns.append(Turn(id: turns.count, text: answer, result: result, reply: reply))
            count(xp: result.isCorrect ? 5 : 3)
            store.fileWriting(result.errors, prompt: task.id, analyzer: content.analyzer)
            store.markWritingDone(task.id)
            text = ""
            spoken = false
            showStart = false
            SoundFX.shared.play(result.isCorrect ? .correct : .wrong)
            if result.isCorrect { Haptics.success() }
            AccessibilityNotification.Announcement(result.isCorrect ? "Correct" : "\(result.errors.count) things to fix").post()
            if let reply { speaker.say(reply.hr, by: .baka, delay: 0.8) }
        } catch {
            failure = (error as? GraderError)?.errorDescription ?? error.localizedDescription
        }
    }

    private func compare() {
        guard let task else { return }
        failure = nil
        showExample = true
        count(xp: 2)
        store.markWritingDone(task.id)
    }

    /// XP for a new answer, not for another go at the same one.
    private func count(xp: Int) {
        if !retrying { model.addOwnAnswer(xp: xp, spoken: spoken) }
        retrying = false
    }

    /// Takes your last answer back into the field, and what Grandma said to it off the screen.
    private func retry() {
        speaker.stop()
        failure = nil
        showStart = false
        retrying = true
        if showExample { showExample = false } else if let last = turns.popLast() { text = last.text }
    }

    /// Keeps the newest answer in view, once as it comes in and again when the layout has settled.
    private func scroll(_ proxy: ScrollViewProxy) {
        for delay in [0.1, 0.5] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.easeInOut(duration: 0.3)) { proxy.scrollTo("end", anchor: .bottom) }
            }
        }
    }

    /// CI screenshots: -turnDemo shows an answer with a mistake and what Grandma says to it.
    private func demo() {
        guard ProcessInfo.processInfo.arguments.contains("-turnDemo"), turns.isEmpty else { return }
        let result = GradeResult(isCorrect: false, corrected: "Živim u Berlinu. Sada sam u kuhinji.",
                                 errors: [.init(wrong: "kuhinja", right: "kuhinji", category: "case",
                                                explanation: "Where you are takes DL: u kuhinji.")],
                                 reply: .init(hr: "Ah, Berlin! Što kuhaš danas?", en: "Ah, Berlin! What are you cooking today?", start: "Danas kuham"))
        turns = [Turn(id: 0, text: "Živim u Berlinu. Sada sam u kuhinja.", result: result,
                      reply: StoryLine(id: "reply0", hr: "Ah, Berlin! Što kuhaš danas?", en: "Ah, Berlin! What are you cooking today?", who: "baka"))]
    }
}

/// What you said or wrote, in a bubble on your side.
struct OwnAnswer: View {
    let text: String

    var body: some View {
        Text(text)
            .font(Theme.font(19, .medium, relativeTo: .title3))
            .foregroundStyle(Theme.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.blueTint))
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.leading, 40)
            .accessibilityLabel("You: \(text)")
    }
}

/// Where you answer in your own words: typed, or said and then put right by hand if the microphone misheard.
struct AnswerField: View {
    @Binding var text: String
    /// Set once the microphone has put something in.
    @Binding var spoken: Bool
    var enabled = true
    @StateObject private var recognizer = SpeechRecognizer()
    /// What was there when you started to speak.
    @State private var before = ""
    @FocusState private var focused: Bool

    private var speaking: Bool { Settings.flag(Settings.speaking) }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField(speaking ? "Say it or write it" : "Write in Croatian", text: $text, axis: .vertical)
                .font(Theme.font(19, .medium, relativeTo: .title3))
                .foregroundStyle(Theme.ink)
                .textInputAutocapitalization(.sentences)
                .autocorrectionDisabled()
                .focused($focused)
                .lineLimit(3...8)
                .padding(16)
                .frame(minHeight: 120, alignment: .topLeading)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.surface))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(focused ? Theme.blue : Theme.line, lineWidth: 2))
                .disabled(!enabled || recognizer.isListening)
            HStack(spacing: 8) {
                DiacriticKeys { letter in text.append(letter) }
                    .disabled(!enabled || recognizer.isListening)
                Spacer(minLength: 0)
                if speaking { microphone }
            }
            switch recognizer.state {
            case .listening:
                Text("Listening… tap the button when you're done.").foregroundStyle(Theme.inkSoft)
            case .denied:
                Text("Allow microphone and speech recognition for Fleka in Settings.").foregroundStyle(Theme.redText)
            case let .unavailable(message):
                Text(message).foregroundStyle(Theme.redText)
            case .idle:
                EmptyView()
            }
        }
        .font(Theme.font(15, .medium, relativeTo: .subheadline))
        .onChange(of: recognizer.transcript) { _, heard in
            guard !heard.isEmpty else { return }
            text = before + heard
            spoken = true
        }
        .onChange(of: enabled) { _, on in
            guard !on else { return }
            focused = false
            recognizer.stop()  // lets go of the microphone, so the voice can answer
        }
        .onDisappear { recognizer.stop() }
    }

    private var microphone: some View {
        Button {
            Haptics.tap()
            if recognizer.isListening {
                recognizer.finish()
            } else {
                focused = false
                before = text.isEmpty ? "" : text + " "
                Task { await recognizer.start() }
            }
        } label: {
            Image(systemName: recognizer.isListening ? "stop.fill" : "mic.fill")
                .font(.system(size: 20, weight: .heavy))
                .foregroundStyle(.white)
                .frame(width: 52, height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(recognizer.isListening ? Theme.red : Theme.blue)
                        .shadow(color: recognizer.isListening ? Theme.redEdge : Theme.blueEdge, radius: 0, y: 2)
                )
        }
        .buttonStyle(PressableStyle())
        .disabled(!enabled)
        .accessibilityLabel(recognizer.isListening ? "Done speaking" : "Speak")
    }
}

/// Words and patterns to use in an answer.
struct HintChips: View {
    let hints: [String]

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(hints, id: \.self) { hint in
                Text(hint)
                    .font(Theme.font(15, .bold, relativeTo: .subheadline))
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(Capsule().fill(Theme.blueTint))
                    .foregroundStyle(Theme.blueText)
            }
        }
    }
}

struct ReadingLine: View {
    var body: some View {
        HStack(spacing: 10) {
            ProgressView()
            Text("Fleka is reading your answer…").font(Theme.font(16, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
        }
    }
}

/// One good answer to compare with; a tap reads it aloud.
struct ExampleCard: View {
    let example: String
    @EnvironmentObject private var speaker: Speaker

    var body: some View {
        Button {
            speaker.say(example)
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                Label("One way to say it", systemImage: "speaker.wave.2.fill")
                    .capsLabel(Theme.blueText, size: 13)
                Text(example).font(Theme.font(19, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
            }
            .card()
        }
        .buttonStyle(.plain)
    }
}
