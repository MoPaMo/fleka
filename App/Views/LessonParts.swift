import SwiftUI
import FlekaCore

/// A grammar point's teaching cards: the rule in plain words, the pattern, the trap, a quick check.
struct TeachView: View {
    let point: GrammarPoint
    let sentence: (String) -> Sentence?
    /// Opened again from the light bulb: no need to answer the check to move on.
    var isReview = false
    let done: () -> Void
    @State private var page = 0
    @State private var picked: String?

    private var cards: [TeachCard] { point.teach ?? [] }
    private var isLast: Bool { page >= cards.count - 1 }

    var body: some View {
        let card = cards[min(page, max(cards.count - 1, 0))]
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .center) {
                        Tag(text: isReview ? "Grammar" : "New grammar", symbol: "book.fill", color: Theme.blueText)
                        Spacer()
                        HStack(spacing: 6) {
                            ForEach(cards.indices, id: \.self) { i in
                                Capsule().fill(i <= page ? Theme.blue : Theme.stone)
                                    .frame(width: i == page ? 22 : 8, height: 8)
                            }
                        }
                        .accessibilityElement()
                        .accessibilityLabel("Card \(page + 1) of \(cards.count)")
                    }
                    Text(card.title ?? point.title)
                        .font(Theme.heading(26, relativeTo: .title2))
                        .foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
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
                    if let question = card.question {
                        QuickCheck(question: question, picked: $picked)
                    }
                }
                .padding(20)
            }
            Button(isLast ? (isReview ? "Close" : "Let's practise") : "Continue") { advance() }
                .buttonStyle(ChunkyButtonStyle())
                .disabled(card.question != nil && picked == nil && !isReview)
                .padding(20)
        }
        .background(Theme.bg.ignoresSafeArea())
        .id(page)
        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
        .animation(.easeInOut(duration: 0.25), value: page)
        .onAppear {
            // CI screenshots: -teachPage N opens card N.
            let arguments = ProcessInfo.processInfo.arguments
            if let flag = arguments.firstIndex(of: "-teachPage"), flag + 1 < arguments.count,
               let number = Int(arguments[flag + 1]) {
                page = min(max(number, 0), max(cards.count - 1, 0))
            }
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

/// A small table; cells may use **bold** to colour the ending that matters.
struct TeachTable: View {
    let rows: [[String]]
    var header = false

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: 18, verticalSpacing: 10) {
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
                    Rectangle().fill(Theme.line).frame(height: 2).gridCellUnsizedAxes(.horizontal)
                }
            }
        }
        .card()
    }
}

/// A sentence you can tap to hear.
struct ExampleRow: View {
    let sentence: Sentence
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore

    var body: some View {
        Button {
            speaker.say(sentence.hr, recording: content.audioURL(for: sentence.id))
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "speaker.wave.2.fill").font(.title3).foregroundStyle(Theme.blueText)
                VStack(alignment: .leading, spacing: 2) {
                    Text(sentence.hr).font(Theme.font(19, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    Text(sentence.en).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                }
                Spacer(minLength: 0)
            }
            .padding(12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// The question at the end of a teaching card: answer it, see why, move on.
struct QuickCheck: View {
    let question: TeachQuestion
    @Binding var picked: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Tag(text: "Quick check", symbol: "questionmark", color: Theme.purpleText)
            Text(rich(question.prompt, style: .title3, weight: .semibold))
                .font(Theme.font(19, .semibold, relativeTo: .title3)).foregroundStyle(Theme.ink)
            if let en = question.en {
                Text(en).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
            }
            ForEach(question.options, id: \.self) { option in
                OptionButton(text: option, look: look(option)) {
                    guard picked == nil else { return }
                    picked = option
                    SoundFX.shared.play(option == question.answer ? .correct : .wrong)
                    if option == question.answer { Haptics.success() } else { Haptics.error() }
                }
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
        .animation(.easeInOut(duration: 0.2), value: picked)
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
                                speaker.say(word.lemma)
                            } label: {
                                HStack(spacing: 16) {
                                    Image(systemName: "speaker.wave.2.fill").font(.title2).foregroundStyle(Theme.blueText)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(word.lemma).font(Theme.heading(28, relativeTo: .title)).foregroundStyle(Theme.purpleText)
                                        Text(word.en).font(Theme.font(18, .medium, relativeTo: .title3)).foregroundStyle(Theme.inkSoft)
                                    }
                                    Spacer()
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
            if let first = words.first { speaker.say(first.lemma) }
        }
    }
}

/// A hint button that shows what each word of the sentence means.
struct WordHelp: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    /// A word that is the answer itself, so it isn't given away.
    var hidden: String? = nil
    @State private var showAll = false

    var body: some View {
        let hiddenLemma = hidden.flatMap { model.vocabulary.entry($0)?.lemma }
        let all = model.words(for: exercise).filter { $0.lemma != hiddenLemma }
        VStack(alignment: .leading, spacing: 10) {
            if showAll {
                FlowLayout(spacing: 8) {
                    ForEach(all, id: \.lemma) { word in
                        WordChip(word: word)
                    }
                }
            } else if !all.isEmpty && !model.isShowingFeedback {
                Button {
                    showAll = true
                    model.countHint()
                } label: {
                    Label("Word hints", systemImage: "lightbulb.fill")
                        .capsLabel(Theme.blueText, size: 14)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(Capsule().strokeBorder(Theme.line, lineWidth: 2))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

struct WordChip: View {
    let word: Word

    var body: some View {
        HStack(spacing: 6) {
            Text(word.lemma).font(Theme.font(16, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
            Text(word.en).font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.surface))
    }
}
