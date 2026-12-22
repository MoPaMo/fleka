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
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 12) {
                        Mascot().frame(width: 52, height: 52)
                        Text(isReview ? "GRAMMAR" : "NEW GRAMMAR")
                            .font(Theme.rounded(.caption, .heavy)).foregroundStyle(.white)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(Capsule().fill(Theme.seaFill))
                        Spacer()
                        HStack(spacing: 6) {
                            ForEach(cards.indices, id: \.self) { i in
                                Capsule().fill(i <= page ? Theme.sea : Theme.locked)
                                    .frame(width: i == page ? 22 : 8, height: 8)
                            }
                        }
                    }
                    Text(card.title ?? point.title).font(Theme.display(26, relativeTo: .title2)).foregroundStyle(Theme.ink)
                    ForEach(card.text, id: \.self) { line in
                        Text(rich(line, style: .title3)).font(Theme.rounded(.title3, .medium)).foregroundStyle(Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let rows = card.table, !rows.isEmpty {
                        TeachTable(rows: rows, header: false)
                    }
                    ForEach(card.examples ?? [], id: \.self) { id in
                        if let example = sentence(id) {
                            ExampleRow(sentence: example)
                        }
                    }
                    if let question = card.question {
                        QuickCheck(question: question, picked: $picked)
                    }
                }
                .padding(20)
            }
            Button(isLast ? (isReview ? "Close" : "Let's practise") : "Next") { advance() }
                .buttonStyle(ChunkyButtonStyle())
                .disabled(card.question != nil && picked == nil && !isReview)
                .padding(20)
        }
        .background(Theme.sand.ignoresSafeArea())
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
                            .font(Theme.rounded(.body, header && r == 0 ? .heavy : (c == 0 ? .semibold : .medium)))
                            .foregroundStyle(header && r == 0 ? Theme.inkSoft : Theme.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if r < rows.count - 1 {
                    Divider().gridCellUnsizedAxes(.horizontal)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.paper))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 1.5))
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
                Image(systemName: "speaker.wave.2.fill").foregroundStyle(Theme.sea)
                VStack(alignment: .leading, spacing: 2) {
                    Text(sentence.hr).font(Theme.rounded(.title3, .semibold)).foregroundStyle(Theme.ink)
                    Text(sentence.en).font(Theme.rounded(.subheadline, .regular)).foregroundStyle(Theme.inkSoft)
                }
                Spacer(minLength: 0)
            }
        }
        .buttonStyle(.plain)
    }
}

/// The question at the end of a teaching card: answer it, see why, move on.
struct QuickCheck: View {
    let question: TeachQuestion
    @Binding var picked: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("QUICK CHECK").font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.violet)
            Text(rich(question.prompt, style: .title3, weight: .semibold)).font(Theme.rounded(.title3, .semibold)).foregroundStyle(Theme.ink)
            if let en = question.en {
                Text(en).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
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
                Label {
                    Text(rich(question.explain, style: .subheadline)).font(Theme.rounded(.subheadline, .medium))
                } icon: {
                    Image(systemName: picked == question.answer ? "checkmark.circle.fill" : "info.circle.fill")
                        .foregroundStyle(picked == question.answer ? Theme.green : Theme.flame)
                }
                .transition(.opacity)
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.paper))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.violet.opacity(0.5), lineWidth: 2))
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
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 12) {
                        Mascot().frame(width: 52, height: 52)
                        Text(words.count == 1 ? "NEW WORD" : "NEW WORDS").font(Theme.rounded(.caption, .heavy)).foregroundStyle(.white)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(Capsule().fill(Theme.lavenderFill))
                    }
                    ForEach(words, id: \.lemma) { word in
                        Button {
                            speaker.say(word.lemma)
                        } label: {
                            HStack(spacing: 16) {
                                Image(systemName: "speaker.wave.2.fill").font(.title2).foregroundStyle(Theme.violet)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(word.lemma).font(Theme.display(34, relativeTo: .largeTitle)).foregroundStyle(Theme.ink)
                                    Text(word.en).font(Theme.rounded(.title3, .medium)).foregroundStyle(Theme.inkSoft)
                                }
                                Spacer()
                            }
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.violet.opacity(0.12)))
                        }
                        .buttonStyle(.plain)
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
                } label: {
                    Label("Show word meanings", systemImage: "lightbulb")
                        .font(Theme.rounded(.subheadline, .semibold))
                }
            }
        }
    }
}

struct WordChip: View {
    let word: Word

    var body: some View {
        HStack(spacing: 6) {
            Text(word.lemma).font(Theme.rounded(.subheadline, .bold))
            Text(word.en).font(Theme.rounded(.subheadline, .regular)).foregroundStyle(Theme.inkSoft)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Theme.paper))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.line, lineWidth: 1))
    }
}
