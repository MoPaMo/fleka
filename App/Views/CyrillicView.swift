import SwiftUI
import FlekaCore

/// Which round to play: a letter group, or all letters.
private struct CyrillicChoice: Identifiable {
    let group: Int?
    var id: Int { group ?? 0 }
}

/// The letter groups of Serbian Cyrillic, each a short round.
struct CyrillicListView: View {
    @EnvironmentObject var store: ProgressStore
    @Environment(\.dismiss) private var dismiss
    @State private var choice: CyrillicChoice?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(Cyrillic.groups) { group in
                        row(group.title, letters: group.letters.map(\.cyr).joined(separator: " "),
                            done: store.isCyrillicDone(group.id)) { choice = CyrillicChoice(group: group.id) }
                    }
                    row("All thirty", letters: "Words with every letter", done: false) { choice = CyrillicChoice(group: nil) }
                    Text("The words are the course's Croatian ones, so you'll read лијепо where Belgrade writes лепо.")
                        .font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
            .navigationTitle("Cyrillic")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .fullScreenCover(item: $choice) { CyrillicRoundView(group: $0.group) }
    }

    private func row(_ title: String, letters: String, done: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title).font(Theme.heading(20, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    Text(letters).font(Theme.font(19, .bold, relativeTo: .body)).foregroundStyle(Theme.inkSoft)
                }
                Spacer(minLength: 0)
                Image(systemName: done ? "checkmark.circle.fill" : "chevron.right")
                    .font(.system(size: done ? 26 : 15, weight: .heavy))
                    .foregroundStyle(done ? Theme.green : Theme.muted)
                    .accessibilityLabel(done ? "Done" : "")
            }
            .card()
        }
        .buttonStyle(PressableStyle())
    }
}

/// The new letters on one screen, then one question at a time. A missed one comes back at the end.
struct CyrillicRoundView: View {
    let group: Int?

    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var speaker: Speaker
    @Environment(\.dismiss) private var dismiss

    @State private var steps: [Cyrillic.Step] = []
    @State private var examples: [String: Cyrillic.Item] = [:]
    @State private var index = 0
    @State private var meeting = true
    @State private var typed = ""
    @State private var picked: [Int] = []
    /// Set once you've answered: whether it was right.
    @State private var result: Bool?
    @State private var right = 0
    @State private var total = 0
    @State private var earned: Int?
    @FocusState private var typing: Bool

    private var letters: [Cyrillic.Letter] { Cyrillic.groups.first { $0.id == group }?.letters ?? [] }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark").font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.muted)
                }
                .accessibilityLabel("Close")
                LessonProgressBar(value: Double(right) / Double(max(1, total)))
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)

            if let earned {
                finished(earned)
            } else if meeting && !letters.isEmpty {
                meet
            } else if index < steps.count {
                question(steps[index])
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .onAppear(perform: load)
    }

    private func load() {
        guard steps.isEmpty else { return }
        let words = content.chapters.flatMap { $0.words ?? [] }
        let seen = store.progress.seenWords
        var random = SystemRandomNumberGenerator()
        steps = Cyrillic.round(group: group, words: words, seen: seen, using: &random)
        total = steps.count
        meeting = group != nil

        // An example word for each new letter: one you've met if possible, and short, with only letters you'll know by then.
        let known = Set(Cyrillic.groups.filter { $0.id <= (group ?? 0) }.flatMap(\.letters).flatMap { Array($0.cyr) })
        let items = Cyrillic.items(words).sorted {
            (seen.contains($0.lemma) ? 0 : 1, $0.latin.count, $0.latin) < (seen.contains($1.lemma) ? 0 : 1, $1.latin.count, $1.latin)
        }
        for letter in letters {
            let has = items.filter { $0.cyr.lowercased().contains(letter.cyr) && $0.latin.count > 2 }
            examples[letter.cyr] = has.first { $0.cyr.lowercased().allSatisfy(known.contains) } ?? has.first
        }
    }

    // MARK: - Meet the letters

    private var meet: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(letters.enumerated()), id: \.element.id) { position, letter in
                        Button {
                            if let example = examples[letter.cyr] { speaker.say(example.latin) }
                        } label: {
                            letterRow(letter)
                        }
                        .buttonStyle(.plain)
                        if position < letters.count - 1 { Divider().overlay(Theme.line) }
                    }
                }
                .card(padding: 2)
                .padding(20)
            }
            Button("Start") { meeting = false }
                .buttonStyle(ChunkyButtonStyle())
                .padding(20)
        }
    }

    private func letterRow(_ letter: Cyrillic.Letter) -> some View {
        HStack(spacing: 16) {
            Text("\(letter.capital) \(letter.cyr)")
                .font(Theme.heading(30, relativeTo: .title)).foregroundStyle(Theme.ink)
                .frame(width: 80, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text("\(letter.latin) · \(letter.note)")
                    .font(Theme.font(17, .bold, relativeTo: .body)).foregroundStyle(Theme.ink)
                if let example = examples[letter.cyr] {
                    Text("\(example.cyr) = \(example.latin)")
                        .font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "speaker.wave.2.fill").foregroundStyle(Theme.blueText)
        }
        .padding(14)
        .contentShape(Rectangle())
    }

    // MARK: - Questions

    @ViewBuilder
    private func question(_ step: Cyrillic.Step) -> some View {
        switch step {
        case let .letter(letter, options): letterQuestion(letter, options)
        case let .read(item): readQuestion(item)
        case let .write(item, tiles): writeQuestion(item, tiles)
        }
    }

    private func prompt(_ text: String) -> some View {
        Text(text).font(Theme.heading(22, relativeTo: .title2)).foregroundStyle(Theme.ink)
    }

    private func letterQuestion(_ letter: Cyrillic.Letter, _ options: [String]) -> some View {
        VStack(spacing: 20) {
            Spacer()
            prompt("Which letter is this?")
            Text("\(letter.capital) \(letter.cyr)").font(Theme.heading(72, relativeTo: .largeTitle)).foregroundStyle(Theme.ink)
            Spacer()
            if let result {
                feedback(result, "\(letter.cyr) is \(letter.latin) · \(letter.note)")
            } else {
                VStack(spacing: 14) {
                    ForEach(options, id: \.self) { option in
                        Button(option) { answer(option == letter.latin) }
                            .buttonStyle(OutlineButtonStyle(text: Theme.ink))
                            .textCase(nil)
                    }
                }
                .padding(20)
            }
        }
    }

    private func readQuestion(_ item: Cyrillic.Item) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 18) {
                    prompt("Type it in Latin letters")
                    Text(item.cyr).font(Theme.heading(44, relativeTo: .largeTitle)).foregroundStyle(Theme.ink)
                        .minimumScaleFactor(0.5).lineLimit(1)
                    TextField("", text: $typed)
                        .font(Theme.font(22, .bold, relativeTo: .title2))
                        .multilineTextAlignment(.center)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .focused($typing)
                        .disabled(result != nil)
                        .onSubmit { check(item) }
                        .card()
                    if result == nil {
                        DiacriticKeys { typed.append($0) }
                    }
                }
                .padding(20)
            }
            if let result {
                feedback(result, "\(item.cyr) = \(item.latin) · \(item.en)")
            } else {
                Button("Check") { check(item) }
                    .buttonStyle(ChunkyButtonStyle())
                    .disabled(typed.trimmingCharacters(in: .whitespaces).isEmpty)
                    .padding(20)
            }
        }
        .onAppear { typing = true }
    }

    private func writeQuestion(_ item: Cyrillic.Item, _ tiles: [String]) -> some View {
        let built = picked.map { tiles[$0] }.joined()
        return VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 18) {
                    prompt("Write it in Cyrillic")
                    VStack(spacing: 4) {
                        Text(item.latin).font(Theme.heading(36, relativeTo: .largeTitle)).foregroundStyle(Theme.ink)
                        Text(item.en).font(Theme.font(16, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    }
                    // Tap what you've built to take the last letter back.
                    Button {
                        if result == nil && !picked.isEmpty { picked.removeLast() }
                    } label: {
                        Text(built.isEmpty ? " " : built)
                            .font(Theme.heading(32, relativeTo: .title)).foregroundStyle(Theme.ink)
                            .frame(maxWidth: .infinity)
                            .overlay(alignment: .trailing) {
                                Image(systemName: "delete.left").foregroundStyle(Theme.muted)
                                    .opacity(built.isEmpty || result != nil ? 0 : 1)
                            }
                            .card()
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Your word: \(built). Delete the last letter.")
                    FlowLayout(spacing: 10, centered: true) {
                        ForEach(Array(tiles.enumerated()), id: \.offset) { position, tile in
                            Button(tile) {
                                Haptics.tap()
                                picked.append(position)
                            }
                            .font(Theme.font(24, .bold, relativeTo: .title2))
                            .foregroundStyle(Theme.ink)
                            .frame(width: 52, height: 52)
                            .background(
                                RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Theme.bg)
                                    .shadow(color: Theme.line, radius: 0, y: 2)
                            )
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.line, lineWidth: 2))
                            .buttonStyle(PressableStyle())
                            .opacity(picked.contains(position) ? 0.25 : 1)
                            .disabled(picked.contains(position) || result != nil)
                        }
                    }
                }
                .padding(20)
            }
            if let result {
                feedback(result, "\(item.latin) = \(item.cyr.lowercased())")
            } else {
                Button("Check") { answer(built == item.cyr.lowercased(), say: item.latin) }
                    .buttonStyle(ChunkyButtonStyle())
                    .disabled(picked.isEmpty)
                    .padding(20)
            }
        }
    }

    private func feedback(_ correct: Bool, _ text: String) -> some View {
        VStack(spacing: 12) {
            Text(correct ? "Correct!" : "Not quite")
                .font(Theme.font(20, .heavy, relativeTo: .title3))
                .foregroundStyle(correct ? Theme.greenText : Theme.redText)
            Text(text)
                .font(Theme.font(17, .bold, relativeTo: .body)).foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Button("Continue") { advance() }
                .buttonStyle(ChunkyButtonStyle(correct ? .primary : .danger))
        }
        .padding(20)
    }

    private func check(_ item: Cyrillic.Item) {
        guard result == nil, !typed.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        typing = false
        answer(item.isRead(as: typed), say: item.latin)
    }

    private func answer(_ correct: Bool, say word: String? = nil) {
        result = correct
        if correct { right += 1 }
        SoundFX.shared.play(correct ? .correct : .wrong)
        if let word { speaker.say(word, delay: 0.5) }
    }

    private func advance() {
        if result == false { steps.append(steps[index]) }
        typed = ""
        picked = []
        result = nil
        index += 1
        if index == steps.count { finish() }
    }

    // MARK: - End

    private func finish() {
        if let group { store.markCyrillicDone(group) }
        let xp = max(1, total / 4)
        _ = store.finishActivity(.reading, score: right, xp: xp)
        SoundFX.shared.play(.finish)
        earned = xp
    }

    private func finished(_ xp: Int) -> some View {
        VStack(spacing: 16) {
            Spacer()
            Mascot(mood: .happy).frame(width: 160, height: 160)
            Text("Bravo!").font(Theme.heading(34, relativeTo: .largeTitle)).foregroundStyle(Theme.ink)
            Text("+\(xp) XP").font(Theme.font(20, .heavy, relativeTo: .title3)).foregroundStyle(Theme.goldText)
            Spacer()
            Button("Done") { dismiss() }
                .buttonStyle(ChunkyButtonStyle())
                .padding(20)
        }
    }
}
