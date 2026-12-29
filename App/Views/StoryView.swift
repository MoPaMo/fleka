import SwiftUI
import FlekaCore

/// A chapter's story, line by line: each line is read aloud, you tap words you don't know, and now and then
/// there is a question about what just happened.
struct StoryView: View {
    let story: Story
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @AppStorage(Settings.storyPictures) private var showsPictures = false
    /// What you picked for a question or a line's ending, by line.
    @State private var answers: [String: String] = [:]
    /// Lines and closing tasks you're through with.
    @State private var done: Set<String> = []

    private var shown: [StoryLine] { Array(story.lines.prefix(model.storyLine + 1)) }
    private var current: StoryLine? { model.storyLine < story.lines.count ? story.lines[model.storyLine] : nil }
    private var isLast: Bool { model.storyLine >= story.steps - 1 }
    private var closing: [StoryTask] { [story.gaps.map(StoryTask.gaps), story.order.map(StoryTask.order)].compactMap { $0 } }
    private var reached: [StoryTask] { Array(closing.prefix(max(0, model.storyLine - story.lines.count + 1))) }
    private var waiting: Bool {
        if let current { return current.hasTask && !done.contains(current.id) }
        return reached.last.map { !done.contains($0.id) } ?? false
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        Tag(text: "Story", symbol: "book.fill", color: Theme.tealText)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(story.title).font(Theme.heading(28, relativeTo: .title)).foregroundStyle(Theme.ink)
                            Text(story.en).font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.inkSoft)
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityAddTraits(.isHeader)
                        if showsPictures, let scene = story.scene { StoryPicture(name: scene) }
                        ForEach(shown) { line in
                            VStack(alignment: .leading, spacing: 16) {
                                StoryLineView(line: line, isCurrent: line == current, done: done.contains(line.id), model: model)
                                task(on: line)
                            }
                            .id(line.id)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                        ForEach(reached) { task in
                            Group {
                                switch task {
                                case let .gaps(gaps): StoryGapsCard(gaps: gaps) { finish(task.id, right: $0) }
                                case let .order(order): StoryOrderCard(order: order) { finish(task.id, right: $0) }
                                }
                            }
                            .id(task.id)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                        if showsPictures, isLast, !waiting, let ending = story.ending {
                            StoryPicture(name: ending)
                                .transition(.scale(scale: 0.94).combined(with: .opacity))
                        }
                        Color.clear.frame(height: 1).id("end")
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .onChange(of: model.storyLine) { _, _ in
                    say(current)
                    scroll(proxy)
                }
                .onChange(of: done) { _, _ in
                    // Now that the whole line is on screen, hear it.
                    if current?.build != nil || current?.ending != nil { say(current) }
                    scroll(proxy)
                }
            }
            Button(isLast ? "Finish" : "Continue") {
                withAnimation(.spring(response: 0.26, dampingFraction: 0.9)) { model.nextStoryLine() }
            }
            .buttonStyle(ChunkyButtonStyle())
            .disabled(waiting)
            .padding(20)
        }
        .onAppear {
            // CI screenshots: -storyLine N shows the first N lines, with their questions answered.
            let arguments = ProcessInfo.processInfo.arguments
            if let flag = arguments.firstIndex(of: "-storyLine"), flag + 1 < arguments.count, let count = Int(arguments[flag + 1]) {
                for line in story.lines.prefix(count) {
                    answers[line.id] = line.ask?.answer ?? line.ending?.answer
                    done.insert(line.id)
                }
                for _ in 0..<min(count, story.steps - 1) { model.nextStoryLine() }
            } else {
                say(current)
            }
        }
        .onDisappear { speaker.stop() }
    }

    @ViewBuilder
    private func task(on line: StoryLine) -> some View {
        if let ask = line.ask {
            StoryQuestion(question: ask, picked: answers[line.id]) { option in
                answers[line.id] = option
                finish(line.id, right: option == ask.answer)
            }
        } else if let ending = line.ending {
            StoryEndingCard(ending: ending, picked: answers[line.id]) { option in
                answers[line.id] = option
                finish(line.id, right: option == ending.answer)
            }
        } else if let tap = line.tap {
            StoryTapCard(line: line.hr, tap: tap) { finish(line.id, right: $0) }
        } else if let build = line.build {
            StoryBuildCard(en: line.en, name: Cast(who: line.who) == nil ? nil : line.who?.capitalized, build: build) {
                finish(line.id, right: $0)
            }
        }
    }

    private func finish(_ id: String, right: Bool) {
        model.answerStory(id, right: right)
        _ = withAnimation(.easeOut(duration: 0.12)) { done.insert(id) }
    }

    /// Reads a line aloud, as far as it may be heard yet: nothing you have to build, and no ending you have to pick.
    private func say(_ line: StoryLine?) {
        guard let line else { speaker.stop(); return }
        let open = done.contains(line.id)
        if line.build != nil, !open { speaker.stop(); return }
        speaker.say(open ? line.hr : line.ending?.start ?? line.hr, by: Cast(who: line.who), delay: 0.25)
    }

    /// Keeps the newest line in view: once as it slides in, and again when the layout has settled.
    private func scroll(_ proxy: ScrollViewProxy) {
        for delay in [0.1, 0.5] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.easeInOut(duration: 0.3)) { proxy.scrollTo("end", anchor: .bottom) }
            }
        }
    }
}

/// Where a story starts, or how it turned out: transparent, so it stands on the page. tools/art/draw_scenes.py draws them.
struct StoryPicture: View {
    let name: String
    @EnvironmentObject private var content: ContentStore

    var body: some View {
        if let image = content.picture(name) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 560)
                .accessibilityHidden(true)
        }
    }
}

/// One line of a story: who says it, the words to tap, and the English behind a button.
struct StoryLineView: View {
    let line: StoryLine
    let isCurrent: Bool
    /// Whether the line's own task is behind you, so nothing of it has to stay hidden.
    let done: Bool
    @ObservedObject var model: LessonModel
    @EnvironmentObject var speaker: Speaker
    @State private var showEnglish = false
    @State private var showText = false

    private var cast: Cast? { Cast(who: line.who) }
    /// Heard, not yet read.
    private var listening: Bool { line.listen == true && !done && !showText }
    /// Part of the line is still yours to find out.
    private var holding: Bool { !done && (line.build != nil || line.ending != nil || line.tap != nil) }

    var body: some View {
        if let cast {
            HStack(alignment: .bottom, spacing: 2) {
                CharacterView(cast: cast, talking: isCurrent && speaker.isSpeaking)
                    .characterFrame(cast, height: 92)
                SpeechBubble { words }
                    .padding(.bottom, 18)
                Spacer(minLength: 0)
            }
        } else {
            words
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.surface))
        }
    }

    @ViewBuilder
    private var words: some View {
        if listening {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 10) {
                    SpeakerGlyph(size: 30) { speaker.say(line.hr, by: cast) }
                    Text("Listen").font(Theme.font(19, .bold, relativeTo: .title3)).foregroundStyle(Theme.blueText)
                }
                Button("Show the text") { showText = true }
                    .font(Theme.font(14, .bold, relativeTo: .footnote))
                    .foregroundStyle(Theme.inkSoft)
                    .buttonStyle(.plain)
            }
        } else if holding {
            // No word hints and no English while they would give the answer away.
            HStack(alignment: .top, spacing: 6) {
                if line.build == nil {
                    SpeakerGlyph(size: 20) { speaker.say(line.ending?.start ?? line.hr, by: cast) }
                }
                Text(line.build != nil ? "…" : line.ending.map { "\($0.start) …" } ?? line.hr)
                    .font(Theme.font(19, .semibold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .top, spacing: 6) {
                    SpeakerGlyph(size: 20) { speaker.say(line.hr, by: cast) }
                    HintText(text: line.hr, senses: line.senses, vocabulary: model.vocabulary, newWords: model.newWords) { spoken, words in
                        model.lookUp(words)
                        speaker.say(spoken, by: cast)
                    }
                }
                if showEnglish {
                    Text(line.en).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Button("English") {
                        withAnimation(.easeOut(duration: 0.1)) { showEnglish = true }
                        Haptics.tap()
                    }
                    .font(Theme.font(14, .bold, relativeTo: .footnote))
                    .foregroundStyle(Theme.blueText)
                    .buttonStyle(.plain)
                    .accessibilityHint("Shows the translation")
                }
            }
        }
    }
}

/// A question about the story; one tap answers.
struct StoryQuestion: View {
    let question: TeachQuestion
    let picked: String?
    let answer: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(question.prompt).font(Theme.font(19, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            ForEach(question.options, id: \.self) { option in
                OptionButton(text: option, look: look(option)) {
                    if picked == nil { withAnimation(.easeOut(duration: 0.12)) { answer(option) } }
                }
                .accessibilityHint("Answers right away")
            }
            if let picked, !question.explain.isEmpty {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: picked == question.answer ? "checkmark.circle.fill" : "info.circle.fill")
                        .font(.title3)
                        .foregroundStyle(picked == question.answer ? Theme.greenText : Theme.orangeText)
                    Text(rich(question.explain, style: .subheadline))
                        .font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .card(border: Theme.teal.opacity(0.6))
    }

    private func look(_ option: String) -> OptionButton.Look {
        guard let picked else { return .idle }
        if option == question.answer { return .correct }
        return option == picked ? .wrong : .idle
    }
}
