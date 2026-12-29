import SwiftUI
import FlekaCore

/// Teaching cards: a pattern to look at, a question, the rule in plain words. A lesson shows one bite's cards
/// at a time; opened from the light bulb or the grammar page, it shows them all.
struct TeachView: View {
    let point: GrammarPoint
    /// The cards of this bite; nil shows every card.
    var bite: LessonModel.Teaching? = nil
    let sentence: (String) -> Sentence?
    /// Opened again from the light bulb: no need to answer the check to move on.
    var isReview = false
    let done: () -> Void
    @State private var page = 0
    @State private var picked: String?
    @AppStorage(Settings.german) private var german = true
    @EnvironmentObject private var store: ProgressStore
    @EnvironmentObject private var content: ContentStore
    @State private var reporting = false

    private var cards: [TeachCard] { bite?.cards ?? point.teach ?? [] }
    private var isLast: Bool { page >= cards.count - 1 }
    private var isFirstBite: Bool { cards.first == point.teach?.first }
    private var tag: String {
        if isReview { return "Grammar" }
        return isFirstBite ? "New grammar" : "One more thing"
    }

    var body: some View {
        let card = cards[min(page, max(cards.count - 1, 0))]
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(alignment: .center) {
                            Tag(text: tag, symbol: "book.fill", color: Theme.blueText)
                            Spacer()
                            if cards.count > 1 {
                                HStack(spacing: 6) {
                                    ForEach(cards.indices, id: \.self) { i in
                                        Capsule().fill(i <= page ? Theme.blue : Theme.stone)
                                            .frame(width: i == page ? 22 : 8, height: 8)
                                    }
                                }
                                .accessibilityElement()
                                .accessibilityLabel("Card \(page + 1) of \(cards.count)")
                            }
                            flag(for: card)
                        }
                        Text(card.title ?? point.title)
                            .font(Theme.heading(26, relativeTo: .title2))
                            .foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        if page == 0, isFirstBite, !isReview, let goal = point.goal {
                            GoalLine(goal: goal)
                        }
                        ForEach(card.text, id: \.self) { line in
                            Text(rich(line, style: .title3)).font(Theme.font(19, .medium, relativeTo: .title3)).foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if let rows = card.table, !rows.isEmpty {
                            TeachTable(rows: rows, header: false)
                        }
                        if let examples = card.examples, !examples.isEmpty {
                            VStack(spacing: 0) {
                                ForEach(Array(examples.enumerated()), id: \.offset) { index, id in
                                    if let example = sentence(id) {
                                        ExampleRow(sentence: example)
                                        if index < examples.count - 1 { Divider().overlay(Theme.line) }
                                    }
                                }
                            }
                            .card(padding: 4)
                        }
                        if german, let compare = card.compare {
                            CompareLine(text: compare)
                        }
                        let more = card.more ?? []
                        // Scrolled to together, so that you see there's more to read.
                        VStack(alignment: .leading, spacing: 24) {
                            if let question = card.question {
                                QuickCheck(question: question, picked: $picked)
                            }
                            if !more.isEmpty { SectionTitle(text: "In detail") }
                        }
                        .id("check")
                        if !more.isEmpty { DetailParts(parts: more) }
                        if isLast, picked != nil || card.question == nil || isReview {
                            GrammarLinks(topics: Array(content.grammar.topics(for: point.id).suffix(3)))
                        }
                    }
                    .padding(20)
                }
                .onChange(of: picked) { _, now in
                    guard now != nil else { return }
                    // The explanation opens below the answers: bring it into view.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                        withAnimation(.easeOut(duration: 0.2)) { proxy.scrollTo("check", anchor: .bottom) }
                    }
                }
            }
            Button(isLast ? (isReview ? "Close" : "Let's practise") : "Continue") { advance() }
                .buttonStyle(ChunkyButtonStyle())
                .disabled(card.question != nil && picked == nil && !isReview)
                .padding(20)
        }
        .background(Theme.bg.ignoresSafeArea())
        .id(page)
        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
        .animation(.easeOut(duration: 0.16), value: page)
        .onAppear {
            // CI screenshots: -teachPage N opens card N, -teachAnswer answers its question.
            let arguments = ProcessInfo.processInfo.arguments
            if let flag = arguments.firstIndex(of: "-teachPage"), flag + 1 < arguments.count,
               let number = Int(arguments[flag + 1]) {
                page = min(max(number, 0), max(cards.count - 1, 0))
            }
            if arguments.contains("-teachAnswer") {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) { picked = cards[page].question?.answer }
            }
        }
    }

    /// Reports a card that's wrong or hard to follow.
    private func flag(for card: TeachCard) -> some View {
        let number = (point.teach?.firstIndex(of: card) ?? page) + 1
        let isReported = store.progress.flags.contains { $0.exercise == "\(point.id).card\(number)" }
        return Button {
            Haptics.tap()
            reporting = true
        } label: {
            Image(systemName: isReported ? "flag.fill" : "flag")
                .font(.system(size: 17, weight: .bold)).foregroundStyle(Theme.muted)
                .frame(width: 44, height: 44)
        }
        .disabled(isReported)
        .accessibilityLabel(isReported ? "Reported" : "Report a wrong explanation")
        .sheet(isPresented: $reporting) {
            FlagSheet(reasons: [.explanation]) { _, note in
                reporting = false
                store.add(flag: ItemFlag(card: card, number: number, of: point, note: note, date: .now, version: SettingsView.version))
                Haptics.success()
            }
            .presentationDetents([.medium, .large])
        }
    }

    private func advance() {
        if isLast {
            done()
        } else {
            picked = nil
            page += 1
            SoundFX.shared.play(.tap)
        }
    }
}

/// What this step is for: "Say what you're reading, drinking or cooking."
struct GoalLine: View {
    let goal: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "target").font(.system(size: 15, weight: .heavy)).foregroundStyle(Theme.orangeText)
            Text(goal).font(Theme.font(16, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Goal: \(goal)")
    }
}

/// How German does the same thing, with a small DE badge.
struct CompareLine: View {
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("DE").font(Theme.font(12, .heavy, relativeTo: .caption)).foregroundStyle(Theme.onLight)
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Theme.gold))
            Text(rich(text, accent: Theme.ink, style: .subheadline))
                .font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("In German: \(text.replacingOccurrences(of: "*", with: ""))")
    }
}

/// "In detail": what's worth knowing beyond the rule, one heading after the other.
struct DetailParts: View {
    let parts: [TeachCard.Detail]

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            ForEach(parts.indices, id: \.self) { index in
                VStack(alignment: .leading, spacing: 10) {
                    Text(parts[index].title).font(Theme.font(18, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(parts[index].text ?? [], id: \.self) { line in
                        Text(rich(line)).font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let rows = parts[index].table, !rows.isEmpty {
                        TeachTable(rows: rows, header: parts[index].head ?? false)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A small table; cells may use **bold** to colour the ending that matters.
struct TeachTable: View {
    let rows: [[String]]
    var header = false

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 8) {
            ForEach(rows.indices, id: \.self) { r in
                GridRow {
                    ForEach(rows[r].indices, id: \.self) { c in
                        Text(rich(rows[r][c], style: .body))
                            .font(Theme.font(17, header && r == 0 ? .heavy : (c == 0 ? .bold : .medium), relativeTo: .body))
                            .foregroundStyle(header && r == 0 ? Theme.inkSoft : Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if r < rows.count - 1 {
                    // Runs past the last column; the card's edge cuts it off.
                    Rectangle().fill(Theme.line).frame(height: 2).padding(.trailing, -600).gridCellUnsizedAxes(.horizontal)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipped()
        .card()
    }
}

/// A sentence you can tap to hear.
struct ExampleRow: View {
    let sentence: Sentence
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore
    @Environment(\.dynamicTypeSize) private var typeSize

    /// A single word and its meaning share one line.
    private var isShort: Bool { sentence.hr.count + sentence.en.count <= 22 && !typeSize.isAccessibilitySize }

    var body: some View {
        Button {
            speaker.say(sentence.hr, recording: content.audioURL(for: sentence.id))
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "speaker.wave.2.fill").font(.title3).foregroundStyle(Theme.blueText)
                if isShort {
                    Text(sentence.hr).font(Theme.font(19, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    Spacer(minLength: 8)
                    Text(sentence.en).font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                } else {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(sentence.hr).font(Theme.font(19, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                        Text(sentence.en).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    }
                    Spacer(minLength: 0)
                }
            }
            .padding(isShort ? 10 : 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// The question at the end of a teaching card: answer it, see why, move on.
struct QuickCheck: View {
    let question: TeachQuestion
    @Binding var picked: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Short answers stand side by side, so the pattern above them stays in view.
    private var isRow: Bool {
        let limit = [2: 14, 3: 7][question.options.count] ?? 0
        return question.options.allSatisfy { $0.count <= limit } && !typeSize.isAccessibilitySize
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "questionmark")
                    .font(.system(size: 15, weight: .heavy))
                    .foregroundStyle(.white)
                    .frame(width: 30, height: 30)
                    .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Theme.purpleText))
                    .accessibilityLabel("Quick check")
                VStack(alignment: .leading, spacing: 4) {
                    Text(rich(question.prompt, style: .title3, weight: .semibold))
                        .font(Theme.font(19, .semibold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    if let en = question.en {
                        Text(en).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.top, 3)
            }
            if isRow {
                HStack(spacing: 12) { options }
            } else {
                VStack(spacing: 10) { options }
            }
            if let picked {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: picked == question.answer ? "checkmark.circle.fill" : "info.circle.fill")
                        .font(.title3)
                        .foregroundStyle(picked == question.answer ? Theme.greenText : Theme.orangeText)
                    Text(rich(question.explain, style: .subheadline))
                        .font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .transition(.opacity)
            }
        }
        .card(border: Theme.purple.opacity(0.6))
        .animation(.easeOut(duration: 0.12), value: picked)
    }

    private var options: some View {
        ForEach(question.options, id: \.self) { option in
            OptionButton(text: option, look: look(option)) {
                guard picked == nil else { return }
                picked = option
                SoundFX.shared.play(option == question.answer ? .correct : .wrong)
                if option == question.answer { Haptics.success() } else { Haptics.error() }
            }
        }
    }

    private func look(_ option: String) -> OptionButton.Look {
        guard let picked else { return .idle }
        if option == question.answer { return .correct }
        return option == picked ? .wrong : .idle
    }
}

/// New words, each with its meaning and sound, before the first exercise that uses them.
struct NewWordsCard: View {
    let words: [Word]
    let done: () -> Void
    @EnvironmentObject var speaker: Speaker

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Tag(text: words.count == 1 ? "New word" : "New words")
                    SpeakerLine(cast: .fleka, height: 140) {
                        Text(words.count == 1 ? "Here's a word you'll need." : "Here are \(words.count) words you'll need.")
                            .font(Theme.font(19, .medium, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    }
                    VStack(spacing: 14) {
                        ForEach(words, id: \.lemma) { word in
                            Button {
                                speaker.say(word.spoken)
                            } label: {
                                HStack(spacing: 16) {
                                    Image(systemName: "speaker.wave.2.fill").font(.title2).foregroundStyle(Theme.blueText)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(word.marked).font(Theme.heading(word.entry.count > 16 ? 23 : 28, relativeTo: .title))
                                            .foregroundStyle(Theme.purpleText)
                                            .fixedSize(horizontal: false, vertical: true)
                                        Text(word.en).font(Theme.font(18, .medium, relativeTo: .title3)).foregroundStyle(Theme.inkSoft)
                                        if word.stress != nil {
                                            Text("Stress the underlined letter.").font(Theme.font(14, .medium, relativeTo: .caption))
                                                .foregroundStyle(Theme.muted)
                                        }
                                    }
                                    Spacer(minLength: 0)
                                    if let picture = word.pic { PictureView(name: picture, size: 60) }
                                }
                                .card()
                            }
                            .buttonStyle(PressableStyle())
                        }
                    }
                }
                .padding(20)
            }
            Button("Continue", action: done)
                .buttonStyle(ChunkyButtonStyle())
                .padding(20)
        }
        .onAppear {
            if let first = words.first { speaker.say(first.spoken) }
        }
    }
}

extension Word {
    /// The entry with the stressed letter underlined, where it isn't in the first syllable.
    var marked: AttributedString {
        var text = AttributedString(entry)
        guard let stress, stress < entry.count else { return text }
        let start = text.index(text.startIndex, offsetByCharacters: stress)
        text[start..<text.index(afterCharacter: start)][AttributeScopes.SwiftUIAttributes.UnderlineStyleAttribute.self] = .single
        return text
    }

    /// The entry read aloud: "pisati (piše)" becomes "pisati, piše".
    var spoken: String { entry.replacingOccurrences(of: " (", with: ", ").replacingOccurrences(of: ")", with: "") }
}

