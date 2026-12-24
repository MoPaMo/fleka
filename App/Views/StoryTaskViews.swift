import SwiftUI
import FlekaCore

/// What comes after a story's last line.
enum StoryTask: Identifiable {
    case gaps(StoryGaps)
    case order(StoryOrder)

    var id: String {
        switch self {
        case .gaps: return "story.gaps"
        case .order: return "story.order"
        }
    }
}

/// The frame of a story task: what to do, the thing itself, and how it went.
private struct StoryCard<Content: View>: View {
    let title: String
    /// nil while you're still at it.
    let right: Bool?
    var solution: String? = nil
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title).font(Theme.font(19, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            content()
            if let right {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: right ? "checkmark.circle.fill" : "info.circle.fill")
                        .font(.title3)
                        .foregroundStyle(right ? Theme.greenText : Theme.orangeText)
                    Text(right ? "Right." : solution ?? "Not quite.")
                        .font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(border: Theme.teal.opacity(0.6))
    }
}

struct StoryEndingCard: View {
    let ending: StoryLine.Ending
    let picked: String?
    let answer: (String) -> Void

    var body: some View {
        StoryCard(title: "How does the line end?", right: picked.map { $0 == ending.answer }, solution: "It ends: \(ending.answer)") {
            ForEach(ending.options, id: \.self) { option in
                OptionButton(text: option, look: look(option)) {
                    if picked == nil { answer(option) }
                }
                .accessibilityHint("Answers right away")
            }
        }
    }

    private func look(_ option: String) -> OptionButton.Look {
        guard let picked else { return .idle }
        if option == ending.answer { return .correct }
        return option == picked ? .wrong : .idle
    }
}

/// The words of the line as tiles; one tap answers.
struct StoryTapCard: View {
    let line: String
    let tap: StoryLine.Tap
    let finish: (Bool) -> Void
    @State private var picked: Int?

    private var words: [String] { line.split { !$0.isLetter }.map(String.init) }

    var body: some View {
        StoryCard(title: "Tap the word that means “\(tap.en)”", right: picked.map { words[$0] == tap.answer },
                  solution: "It's “\(tap.answer)”.") {
            FlowLayout(spacing: 10, lineSpacing: 10) {
                ForEach(words.indices, id: \.self) { index in
                    Button {
                        guard picked == nil else { return }
                        picked = index
                        finish(words[index] == tap.answer)
                    } label: {
                        WordTile(text: words[index], tint: tint(index))
                    }
                    .buttonStyle(PressableStyle())
                }
            }
        }
    }

    private func tint(_ index: Int) -> Color? {
        guard let picked else { return nil }
        if words[index] == tap.answer { return Theme.greenText }
        return index == picked ? Theme.redText : nil
    }
}

struct StoryBuildCard: View {
    let en: String
    /// Who says it; nil when it's the narrator.
    let name: String?
    let build: StoryLine.Build
    let finish: (Bool) -> Void
    /// Tiles in the order you took them.
    @State private var taken: [Int] = []
    @State private var right: Bool?

    var body: some View {
        StoryCard(title: name.map { "What does \($0 == "Baka" ? "Grandma" : $0) say?" } ?? "Say it in Croatian", right: right,
                  solution: "It's: \(build.accept.first ?? "")") {
            Text(en).font(Theme.font(17, .medium, relativeTo: .body)).foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(taken, id: \.self) { index in
                    Button { if right == nil { taken.removeAll { $0 == index } } } label: {
                        WordTile(text: build.tiles[index])
                    }
                    .buttonStyle(PressableStyle())
                    .accessibilityHint("Takes the word back")
                }
            }
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            Divider()
            if right == nil {
                FlowLayout(spacing: 8, lineSpacing: 8) {
                    ForEach(build.tiles.indices, id: \.self) { index in
                        Button { if !taken.contains(index) { taken.append(index) } } label: {
                            WordTile(text: build.tiles[index], hidden: taken.contains(index))
                        }
                        .buttonStyle(PressableStyle())
                    }
                }
                Button("Check") {
                    let correct = build.accepts(taken.map { build.tiles[$0] })
                    right = correct
                    finish(correct)
                }
                .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
                .disabled(taken.isEmpty)
            }
        }
    }
}

/// Tap a word to put it in the next gap; tap a filled gap to take it out.
struct StoryGapsCard: View {
    let gaps: StoryGaps
    let finish: (Bool) -> Void
    /// The bank word in each gap.
    @State private var filled: [Int: Int] = [:]
    @State private var right: Bool?

    var body: some View {
        StoryCard(title: "Fill the gaps", right: right,
                  solution: gaps.sentences.map { "\($0.before) \($0.answer)\($0.after)".trimmingCharacters(in: .whitespaces) }
                      .joined(separator: " ")) {
            ForEach(gaps.sentences.indices, id: \.self) { gap in
                sentence(gap)
            }
            if right == nil {
                Divider()
                FlowLayout(spacing: 8, lineSpacing: 8) {
                    ForEach(gaps.bank.indices, id: \.self) { index in
                        Button { put(index) } label: {
                            WordTile(text: gaps.bank[index], hidden: filled.values.contains(index))
                        }
                        .buttonStyle(PressableStyle())
                    }
                }
                Button("Check") {
                    let correct = gaps.sentences.indices.allSatisfy { gap in filled[gap].map { gaps.bank[$0] } == gaps.sentences[gap].answer }
                    right = correct
                    finish(correct)
                }
                .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
                .disabled(filled.count < gaps.sentences.count)
            }
        }
    }

    private func sentence(_ gap: Int) -> some View {
        let item = gaps.sentences[gap]
        // Punctuation stays against the gap; further words wrap on their own.
        let tail = item.after.hasPrefix(" ") || item.after.isEmpty ? "" : String(item.after.prefix { $0 != " " })
        let after = item.after.dropFirst(tail.count).split(separator: " ").map(String.init)
        let before = item.before.split(separator: " ").map(String.init)
        return FlowLayout(spacing: 6, lineSpacing: 6) {
            ForEach(before.indices, id: \.self) { word(before[$0]) }
            HStack(alignment: .firstTextBaseline, spacing: 1) {
                blank(gap)
                if !tail.isEmpty { word(tail) }
            }
            ForEach(after.indices, id: \.self) { word(after[$0]) }
        }
    }

    private func word(_ text: String) -> some View {
        Text(text).font(Theme.font(19, .semibold, relativeTo: .title3)).foregroundStyle(Theme.ink).padding(.vertical, 8)
    }

    private func blank(_ gap: Int) -> some View {
        Button {
            if right == nil { filled[gap] = nil }
        } label: {
            if let index = filled[gap] {
                WordTile(text: gaps.bank[index],
                         tint: right == nil ? nil : (gaps.bank[index] == gaps.sentences[gap].answer ? Theme.greenText : Theme.redText))
            } else {
                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.stone).frame(width: 72, height: 40)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(filled[gap].map { gaps.bank[$0] } ?? "Gap")
    }

    private func put(_ index: Int) {
        guard !filled.values.contains(index), let gap = gaps.sentences.indices.first(where: { filled[$0] == nil }) else { return }
        filled[gap] = index
    }
}

/// Tap the sentences in the story's order; tap a numbered one to take it back.
struct StoryOrderCard: View {
    let order: StoryOrder
    let finish: (Bool) -> Void
    @State private var taken: [String] = []
    @State private var right: Bool?

    var body: some View {
        StoryCard(title: "Put these in the story's order", right: right,
                  solution: order.events.enumerated().map { "\($0.offset + 1). \($0.element)" }.joined(separator: "\n")) {
            ForEach(order.shown, id: \.self) { event in
                let place = taken.firstIndex(of: event)
                OptionButton(text: place.map { "\($0 + 1). \(event)" } ?? event, look: look(event)) {
                    guard right == nil else { return }
                    if let place { taken.remove(at: place) } else { taken.append(event) }
                }
            }
            if right == nil {
                Button("Check") {
                    let correct = taken == order.events
                    right = correct
                    finish(correct)
                }
                .buttonStyle(OutlineButtonStyle(text: Theme.blueText))
                .disabled(taken.count < order.shown.count)
            }
        }
    }

    private func look(_ event: String) -> OptionButton.Look {
        guard let place = taken.firstIndex(of: event) else { return .idle }
        guard right != nil else { return .selected }
        return order.events.indices.contains(place) && order.events[place] == event ? .correct : .wrong
    }
}
