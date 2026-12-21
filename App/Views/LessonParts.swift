import SwiftUI
import FlekaCore

/// A grammar point's short intro, shown inside the lesson right before its first exercise.
struct IntroCard: View {
    let point: GrammarPoint
    let example: Sentence?
    let done: () -> Void
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var content: ContentStore

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 12) {
                        Mascot().frame(width: 56, height: 56)
                        Text("NEW").font(Theme.rounded(.caption, .heavy)).foregroundStyle(.white)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(Capsule().fill(Theme.sea))
                    }
                    Text(point.title).font(Theme.rounded(.title2))
                    ForEach(point.intro ?? [], id: \.self) { line in
                        Text(line).font(Theme.rounded(.title3, .medium))
                    }
                    if let rows = point.table, !rows.isEmpty {
                        Grid(alignment: .leading, horizontalSpacing: 24, verticalSpacing: 10) {
                            ForEach(rows.indices, id: \.self) { row in
                                GridRow {
                                    ForEach(rows[row].indices, id: \.self) { column in
                                        Text(rows[row][column])
                                            .font(Theme.rounded(.title3, column == rows[row].count - 1 ? .bold : .medium))
                                            .foregroundStyle(column == rows[row].count - 1 ? Theme.sea : Color.primary)
                                    }
                                }
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.secondarySystemBackground)))
                    }
                    if let example {
                        Button {
                            speaker.say(example.hr, recording: content.audioURL(for: example.id))
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "speaker.wave.2.fill").foregroundStyle(Theme.sea)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(example.hr).font(Theme.rounded(.title3, .semibold)).foregroundStyle(.primary)
                                    Text(example.en).font(Theme.rounded(.subheadline, .regular)).foregroundStyle(.secondary)
                                }
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
            Button("Got it", action: done)
                .buttonStyle(ChunkyButtonStyle(fill: Theme.green, edge: Theme.greenDark))
                .padding(20)
        }
    }
}

/// New words, each with its meaning and sound, shown before the first exercise that uses them.
struct NewWordsCard: View {
    let words: [Word]
    let done: () -> Void
    @EnvironmentObject var speaker: Speaker

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 12) {
                        Mascot().frame(width: 56, height: 56)
                        Text(words.count == 1 ? "NEW WORD" : "NEW WORDS").font(Theme.rounded(.caption, .heavy)).foregroundStyle(.white)
                            .padding(.horizontal, 10).padding(.vertical, 5)
                            .background(Capsule().fill(Theme.sea))
                    }
                    ForEach(words, id: \.lemma) { word in
                        Button {
                            speaker.say(word.lemma)
                        } label: {
                            HStack(spacing: 16) {
                                Image(systemName: "speaker.wave.2.fill").font(.title2).foregroundStyle(Theme.sea)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(word.lemma).font(Theme.rounded(.largeTitle)).foregroundStyle(.primary)
                                    Text(word.en).font(Theme.rounded(.title3, .medium)).foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 16).fill(Color(.secondarySystemBackground)))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(20)
            }
            Button("Continue", action: done)
                .buttonStyle(ChunkyButtonStyle(fill: Theme.green, edge: Theme.greenDark))
                .padding(20)
        }
        .onAppear {
            if let first = words.first { speaker.say(first.lemma) }
        }
    }
}

/// New words with their meaning, plus a hint button that shows every word of the sentence.
struct WordHelp: View {
    let exercise: Exercise
    @ObservedObject var model: LessonModel
    /// A word that is the answer itself, so it isn't given away (the gap in pick-the-form).
    var hidden: String? = nil
    /// Show the new words? Off for dictation, where spelling is the point.
    var showNew = true
    @State private var showAll = false

    var body: some View {
        let new = showNew ? model.newWords(for: exercise, excluding: hidden) : []
        let all = model.words(for: exercise).filter { word in
            guard let hidden, let lemma = model.vocabulary.entry(hidden)?.lemma else { return true }
            return word.lemma != lemma
        }
        VStack(alignment: .leading, spacing: 10) {
            if !new.isEmpty {
                Text(new.count == 1 ? "New word" : "New words")
                    .font(Theme.rounded(.caption, .heavy))
                    .foregroundStyle(Theme.sea)
                FlowLayout(spacing: 8) {
                    ForEach(new, id: \.lemma) { word in
                        WordChip(word: word, highlighted: true)
                    }
                }
            }
            if showAll {
                FlowLayout(spacing: 8) {
                    ForEach(all, id: \.lemma) { word in
                        WordChip(word: word, highlighted: false)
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
    let highlighted: Bool

    var body: some View {
        HStack(spacing: 6) {
            Text(word.lemma).font(Theme.rounded(.subheadline, .bold))
            Text(word.en).font(Theme.rounded(.subheadline, .regular)).foregroundStyle(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(highlighted ? Theme.sea.opacity(0.12) : Color(.secondarySystemBackground))
        )
    }
}
