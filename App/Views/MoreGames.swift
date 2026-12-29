import SwiftUI
import FlekaCore

/// What one of the newer games is played with.
struct GameDeck {
    var odd: [OddRound] = []
    var cases: [CaseCard] = []
    var tables: [FormTable] = []
    var chat: [TextChat.Turn] = []
    var puzzle: Crossword?
    var spell: [SpellWord] = []
}

private extension View {
    /// Calls `action` when the clock runs out; a paused clock doesn't.
    func whenTimeIsUp(_ clock: Countdown, _ action: @escaping () -> Void) -> some View {
        task(id: clock) {
            guard !clock.isPaused else { return }
            try? await Task.sleep(for: .seconds(clock.left(at: .now)))
            if !Task.isCancelled { action() }
        }
    }
}

@MainActor private func later(_ seconds: Double, _ action: @escaping @MainActor () -> Void) {
    Task { @MainActor in
        try? await Task.sleep(for: .seconds(seconds))
        action()
    }
}

@MainActor private func sound(_ right: Bool) {
    SoundFX.shared.play(right ? .correct : .wrong)
    if right { Haptics.tap() } else { Haptics.error() }
}

// MARK: - Odd one out

struct OddGame: View {
    let rounds: [OddRound]
    let level: GameLevel
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    @State private var index = 0
    @State private var score = 0
    @State private var picked: Int?
    @State private var missed: [LessonModel.MissedItem] = []
    @State private var clock: Countdown

    init(rounds: [OddRound], level: GameLevel, close: @escaping () -> Void, done: @escaping (Int, [LessonModel.MissedItem]) -> Void) {
        self.rounds = rounds
        self.level = level
        self.close = close
        self.done = done
        _clock = State(initialValue: Countdown(seconds: TimeInterval(level.seconds ?? 40), from: .now))
    }

    var body: some View {
        let round = rounds[index % rounds.count]
        VStack(spacing: 0) {
            GameBar(clock: clock, score: score, level: level, color: MiniGame.odd.color) {
                if score > 0 { finish() } else { close() }
            }
            Spacer()
            Text("Which one doesn't belong?").font(Theme.heading(24, relativeTo: .title2)).foregroundStyle(Theme.ink)
            Text(picked.map { $0 == round.odd ? " " : "The others are \(round.group)" } ?? " ")
                .font(Theme.font(17, .bold, relativeTo: .headline)).foregroundStyle(Theme.redText)
                .padding(.top, 8)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                ForEach(round.words.indices, id: \.self) { number in
                    let word = round.words[number]
                    OptionButton(text: picked == nil ? word.name : "\(word.name)\n\(word.brief)", look: look(number, round)) {
                        pick(number, round)
                    }
                }
            }
            .padding(20)
            .allowsHitTesting(picked == nil)
            Spacer()
        }
        .whenTimeIsUp(clock) { finish() }
    }

    private func look(_ number: Int, _ round: OddRound) -> OptionButton.Look {
        guard let picked else { return .idle }
        if number == round.odd { return .correct }
        return number == picked ? .wrong : .idle
    }

    private func pick(_ number: Int, _ round: OddRound) {
        guard picked == nil else { return }
        picked = number
        let right = number == round.odd
        sound(right)
        if right {
            score += 1
        } else {
            clock.pause(at: .now)
            let odd = round.words[round.odd]
            missed.append(LessonModel.MissedItem(id: "\(round.id)", question: round.words.map(\.name).joined(separator: ", "),
                                                 answer: "\(odd.name) (\(odd.brief)): the others are \(round.group)"))
        }
        later(right ? 0.35 : 1.8) {
            if score >= level.goal { return finish() }
            picked = nil
            index += 1
            clock.resume(at: .now)
        }
    }

    private func finish() { done(score, missed) }
}

// MARK: - Case buckets

struct CaseGame: View {
    let cards: [CaseCard]
    let level: GameLevel
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    @State private var index = 0
    @State private var score = 0
    @State private var picked: GrammarCase?
    @State private var missed: [LessonModel.MissedItem] = []
    @State private var clock: Countdown

    init(cards: [CaseCard], level: GameLevel, close: @escaping () -> Void, done: @escaping (Int, [LessonModel.MissedItem]) -> Void) {
        self.cards = cards
        self.level = level
        self.close = close
        self.done = done
        _clock = State(initialValue: Countdown(seconds: TimeInterval(level.seconds ?? 30), from: .now))
    }

    private var buckets: [GrammarCase] {
        let used = Set(cards.map(\.answer))
        return GrammarCase.allCases.filter(used.contains)
    }

    var body: some View {
        let card = cards[index % cards.count]
        VStack(spacing: 0) {
            GameBar(clock: clock, score: score, level: level, color: MiniGame.cases.color) {
                if score > 0 { finish() } else { close() }
            }
            Spacer()
            Text("Which case? (singular)").font(Theme.heading(24, relativeTo: .title2)).foregroundStyle(Theme.ink)
            VStack(spacing: 6) {
                Text(card.form).font(Theme.heading(46, relativeTo: .largeTitle)).foregroundStyle(Theme.ink)
                Text(card.en).font(Theme.rounded(.title3, .medium)).foregroundStyle(Theme.inkSoft)
            }
            .padding(.vertical, 30)
            .frame(maxWidth: .infinity)
            .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Theme.line, lineWidth: 2.5))
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .id(card.id)
            .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            Spacer()
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                ForEach(buckets, id: \.self) { bucket in
                    OptionButton(text: "\(bucket.title)\n\(bucket.hint)", look: look(bucket, card)) { pick(bucket, card) }
                }
            }
            .padding(20)
            .allowsHitTesting(picked == nil)
        }
        .animation(.easeOut(duration: 0.13), value: index)
        .whenTimeIsUp(clock) { finish() }
    }

    private func look(_ bucket: GrammarCase, _ card: CaseCard) -> OptionButton.Look {
        guard let picked else { return .idle }
        if bucket == card.answer { return .correct }
        return bucket == picked ? .wrong : .idle
    }

    private func pick(_ bucket: GrammarCase, _ card: CaseCard) {
        guard picked == nil else { return }
        picked = bucket
        let right = bucket == card.answer
        sound(right)
        if right {
            score += 1
        } else {
            clock.pause(at: .now)
            missed.append(LessonModel.MissedItem(id: "\(card.id)", question: "\(card.form) (\(card.en))",
                                                 answer: "\(card.answer.title), from \(card.lemma)"))
        }
        later(right ? 0.2 : 1.4) {
            if score >= level.goal { return finish() }
            picked = nil
            index += 1
            clock.resume(at: .now)
        }
    }

    private func finish() { done(score, missed) }
}

// MARK: - Fill the table

/// Tap the form that goes in the marked row. A wrong one costs three seconds.
struct TableGame: View {
    let tables: [FormTable]
    let level: GameLevel
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    @State private var index = 0
    @State private var score = 0
    @State private var row = 0
    /// Which tile stands in which row.
    @State private var placed: [Int: Int] = [:]
    @State private var order: [Int]
    @State private var wrong: Int?
    @State private var missed: [LessonModel.MissedItem] = []
    @State private var clock: Countdown

    init(tables: [FormTable], level: GameLevel, close: @escaping () -> Void, done: @escaping (Int, [LessonModel.MissedItem]) -> Void) {
        self.tables = tables
        self.level = level
        self.close = close
        self.done = done
        _order = State(initialValue: Array(tables[0].rows.indices).shuffled())
        _clock = State(initialValue: Countdown(seconds: TimeInterval(level.seconds ?? 45), from: .now))
    }

    private var table: FormTable { tables[index % tables.count] }

    var body: some View {
        VStack(spacing: 0) {
            GameBar(clock: clock, score: score, level: level, color: MiniGame.table.color) {
                if score > 0 { finish() } else { close() }
            }
            ScrollView {
                VStack(spacing: 8) {
                    Text(table.lemma).font(Theme.heading(34, relativeTo: .largeTitle)).foregroundStyle(Theme.ink)
                    Text(table.en).font(Theme.rounded(.body, .medium)).foregroundStyle(Theme.inkSoft).padding(.bottom, 8)
                    ForEach(table.rows.indices, id: \.self) { number in rowView(number) }
                }
                .padding(20)
            }
            FlowLayout(spacing: 10, centered: true) {
                ForEach(order, id: \.self) { tile in
                    if table.rows.indices.contains(tile) {
                        Button { place(tile) } label: {
                            WordTile(text: table.rows[tile].form, hidden: placed.values.contains(tile),
                                     tint: wrong == tile ? Theme.redText : nil)
                        }
                        .buttonStyle(.plain)
                        .disabled(placed.values.contains(tile))
                    }
                }
            }
            .padding(20)
        }
        .whenTimeIsUp(clock) { finish() }
    }

    private func rowView(_ number: Int) -> some View {
        let isNext = number == row && placed[number] == nil
        return Button {
            if placed[number] == nil { row = number }
        } label: {
            HStack {
                Text(table.rows[number].label).capsLabel(isNext ? Theme.blueText : Theme.muted, size: 15)
                    .frame(width: 96, alignment: .leading)
                Text(placed[number].map { table.rows[$0].form } ?? " ")
                    .font(Theme.font(21, .bold, relativeTo: .title3)).foregroundStyle(Theme.greenText)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(isNext ? Theme.blue : Theme.line, lineWidth: isNext ? 3 : 2))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(table.rows[number].label), \(placed[number].map { table.rows[$0].form } ?? "empty")")
    }

    private func place(_ tile: Int) {
        // Between two tables there's nothing to place.
        guard score < level.goal, placed.count < table.rows.count, placed[row] == nil else { return }
        // Two rows can have the same form: either tile will do.
        guard table.rows[tile].form == table.rows[row].form else {
            sound(false)
            clock.spend(3)
            wrong = tile
            let id = "\(table.lemma)-\(row)"
            if !missed.contains(where: { $0.id == id }) {
                missed.append(LessonModel.MissedItem(id: id, question: "\(table.lemma), \(table.rows[row].label)",
                                                     answer: table.rows[row].form))
            }
            later(0.4) { wrong = nil }
            return
        }
        sound(true)
        placed[row] = tile
        score += 1
        if score >= level.goal { return finish() }
        if let next = table.rows.indices.first(where: { placed[$0] == nil }) {
            row = next
        } else {
            later(0.5) { nextTable() }
        }
    }

    private func nextTable() {
        index += 1
        placed = [:]
        row = 0
        order = Array(table.rows.indices).shuffled()
    }

    private func finish() { done(score, missed) }
}

// MARK: - Three lives

struct LivesGame: View {
    let items: [Exercise]
    let level: GameLevel
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    @State private var index = 0
    @State private var score = 0
    @State private var hearts = MiniGame.hearts
    @State private var picked: String?
    @State private var verdict: Bool?
    @State private var missed: [LessonModel.MissedItem] = []

    var body: some View {
        let item = items[min(index, items.count - 1)]
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                CloseButton(label: "End the game") { if score > 0 { finish() } else { close() } }
                QuestBar(value: Double(score) / Double(max(1, level.goal)), color: MiniGame.lives.color, height: 16)
                    .accessibilityLabel("\(score) of \(level.goal)")
                HStack(spacing: 3) {
                    ForEach(1...MiniGame.hearts, id: \.self) { number in
                        Image(systemName: number <= hearts ? "heart.fill" : "heart")
                            .foregroundStyle(number <= hearts ? Theme.red : Theme.muted)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(hearts) lives left")
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            Text("\(score) right").font(Theme.rounded(.subheadline, .heavy)).foregroundStyle(Theme.greenText).padding(.top, 10)
            ScrollView {
                SpeedItemView(exercise: item, picked: picked) { choice in answer(choice, item) }
                    .padding(20)
                    .id(index)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            }
            .allowsHitTesting(verdict == nil)
            if verdict == false {
                VStack(alignment: .leading, spacing: 8) {
                    Text("The right answer").capsLabel(Theme.redText, size: 14)
                    Text(SpeedItemView.solution(item) ?? "").font(Theme.font(20, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    Button("Continue", action: advance).buttonStyle(ChunkyButtonStyle(.danger)).padding(.top, 8)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(Theme.redTint.ignoresSafeArea(edges: .bottom))
                .transition(.move(edge: .bottom))
            }
        }
        .animation(.easeOut(duration: 0.13), value: index)
    }

    private func answer(_ choice: String, _ item: Exercise) {
        guard verdict == nil else { return }
        picked = choice
        let right = SpeedItemView.isCorrect(choice, item: item)
        verdict = right
        sound(right)
        if right {
            score += 1
            later(0.25) { advance() }
        } else {
            hearts -= 1
            missed.append(LessonModel.MissedItem(id: item.id + "#\(index)", question: item.en ?? "",
                                                 answer: SpeedItemView.solution(item) ?? ""))
        }
    }

    private func advance() {
        guard verdict != nil else { return }
        if hearts == 0 || index + 1 >= items.count { return finish() }
        verdict = nil
        picked = nil
        index += 1
    }

    private func finish() { done(score, missed) }
}

// MARK: - Text back

/// A character writes, you pick the reply. From level 2 there's no English under their messages.
struct ChatGame: View {
    let turns: [TextChat.Turn]
    let level: GameLevel
    let cast: Cast
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    @State private var index = 0
    @State private var score = 0
    /// What you sent, one for every message you've answered.
    @State private var sent: [String] = []
    @State private var options: [String]
    @State private var typing = true
    @State private var missed: [LessonModel.MissedItem] = []
    @EnvironmentObject private var speaker: Speaker

    init(turns: [TextChat.Turn], level: GameLevel, cast: Cast, close: @escaping () -> Void,
         done: @escaping (Int, [LessonModel.MissedItem]) -> Void) {
        self.turns = turns
        self.level = level
        self.cast = cast
        self.close = close
        self.done = done
        _options = State(initialValue: ([turns[0].reply] + turns[0].wrong).shuffled())
    }

    private var answered: Bool { sent.count > index }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                CloseButton(label: "End the game", action: close)
                LessonProgressBar(value: Double(sent.count) / Double(turns.count))
                Text(cast.name).font(Theme.font(17, .heavy, relativeTo: .headline)).foregroundStyle(Theme.ink)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(0...index, id: \.self) { number in exchange(number) }
                        Color.clear.frame(height: 1).id("end")
                    }
                    .padding(20)
                }
                .onChange(of: sent.count) { withAnimation { proxy.scrollTo("end") } }
                .onChange(of: typing) { withAnimation { proxy.scrollTo("end") } }
            }
            footer
        }
        .task(id: index) {
            typing = true
            try? await Task.sleep(for: .seconds(0.6))
            if Task.isCancelled { return }
            typing = false
        }
    }

    @ViewBuilder private func exchange(_ number: Int) -> some View {
        let turn = turns[number]
        if number == index && typing {
            bubble("…", note: nil, mine: false, fill: Theme.stone)
        } else {
            Button { speaker.say(turn.message) } label: {
                bubble(turn.message, note: level.number == 1 || number < sent.count ? turn.en : nil, mine: false, fill: Theme.stone)
            }
            .buttonStyle(.plain)
        }
        if number < sent.count {
            let right = sent[number] == turn.reply
            bubble(sent[number], note: nil, mine: true, fill: right ? Theme.greenTint : Theme.redTint)
            if !right { bubble(turn.reply, note: turn.why, mine: true, fill: Theme.greenTint) }
        }
    }

    private func bubble(_ text: String, note: String?, mine: Bool, fill: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(text).font(Theme.font(19, .semibold, relativeTo: .title3)).foregroundStyle(Theme.ink)
            if let note { Text(note).font(Theme.rounded(.footnote, .medium)).foregroundStyle(Theme.inkSoft) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(fill))
        .frame(maxWidth: .infinity, alignment: mine ? .trailing : .leading)
        .padding(mine ? .leading : .trailing, 44)
    }

    @ViewBuilder private var footer: some View {
        if answered {
            Button("Continue", action: advance).buttonStyle(ChunkyButtonStyle()).padding(20)
        } else {
            VStack(spacing: 10) {
                ForEach(options, id: \.self) { option in
                    OptionButton(text: option, look: .idle) { send(option) }
                }
            }
            .padding(20)
            .opacity(typing ? 0 : 1)
            .allowsHitTesting(!typing)
        }
    }

    private func send(_ option: String) {
        guard !answered else { return }
        let turn = turns[index]
        let right = option == turn.reply
        sound(right)
        if right {
            score += 1
        } else {
            missed.append(LessonModel.MissedItem(id: "chat\(index)", question: turn.message, answer: turn.reply))
        }
        sent.append(option)
    }

    private func advance() {
        guard answered else { return }
        if index + 1 >= turns.count { return done(score, missed) }
        index += 1
        typing = true
        options = ([turns[index].reply] + turns[index].wrong).shuffled()
    }
}

// MARK: - Mini crossword

struct CrosswordGame: View {
    let puzzle: Crossword
    let level: GameLevel
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    @State private var selected = 0
    @State private var solved: Set<Int> = []
    /// Letters of the word you're on that aren't checked yet.
    @State private var typed: [Crossword.Cell: Character] = [:]
    @State private var isWrong = false
    @State private var clock: Countdown

    init(puzzle: Crossword, level: GameLevel, close: @escaping () -> Void, done: @escaping (Int, [LessonModel.MissedItem]) -> Void) {
        self.puzzle = puzzle
        self.level = level
        self.close = close
        self.done = done
        _clock = State(initialValue: Countdown(seconds: TimeInterval(level.seconds ?? 120), from: .now))
    }

    private var entry: Crossword.Entry { puzzle.entries[selected] }

    private var locked: Set<Crossword.Cell> {
        Set(puzzle.entries.filter { solved.contains($0.id) }.flatMap(\.cells))
    }

    var body: some View {
        VStack(spacing: 10) {
            GameBar(clock: clock, score: solved.count, level: level, color: MiniGame.crossword.color) {
                if !solved.isEmpty { finish() } else { close() }
            }
            GeometryReader { geo in
                let size = min(40, (geo.size.width - 24) / CGFloat(puzzle.columns), geo.size.height / CGFloat(puzzle.rows))
                grid(size).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            VStack(spacing: 4) {
                Text(entry.clue).font(Theme.font(20, .bold, relativeTo: .title3)).foregroundStyle(Theme.ink)
                Text(entry.en).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 20)
            keyboard
        }
        .padding(.bottom, 8)
        .whenTimeIsUp(clock) { finish() }
    }

    private func grid(_ size: CGFloat) -> some View {
        let letters = puzzle.letters
        let done = locked
        let current = Set(entry.cells)
        return VStack(spacing: 0) {
            ForEach(0..<puzzle.rows, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(0..<puzzle.columns, id: \.self) { column in
                        let cell = Crossword.Cell(row: row, column: column)
                        if let letter = letters[cell] {
                            let shown = done.contains(cell) ? letter : typed[cell]
                            Button { select(cell) } label: {
                                Text(shown.map { String($0).uppercased() } ?? " ")
                                    .font(.system(size: size * 0.55, weight: .heavy, design: .rounded))
                                    .foregroundStyle(done.contains(cell) ? Theme.greenText : isWrong && current.contains(cell) ? Theme.redText : Theme.ink)
                                    .frame(width: size - 3, height: size - 3)
                                    .background(RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .fill(current.contains(cell) ? Theme.blue.opacity(0.18) : Theme.bg))
                                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous)
                                        .strokeBorder(current.contains(cell) ? Theme.blue : Theme.line, lineWidth: 2))
                                    .frame(width: size, height: size)
                            }
                            .buttonStyle(.plain)
                        } else {
                            Color.clear.frame(width: size, height: size)
                        }
                    }
                }
            }
        }
    }

    private var keyboard: some View {
        let keys = Crossword.alphabet
        return VStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 4) {
                    ForEach(keys[(row * 9)..<min(keys.count, row * 9 + 9)], id: \.self) { letter in
                        key { type(letter) } label: { Text(String(letter)) }
                    }
                }
            }
            key(delete) { Image(systemName: "delete.left.fill").accessibilityLabel("Delete") }
                .frame(width: 110)
        }
        .padding(.horizontal, 12)
    }

    private func key<Label: View>(_ action: @escaping () -> Void, @ViewBuilder label: () -> Label) -> some View {
        Button(action: action) {
            label()
                .font(Theme.font(20, .bold, relativeTo: .title3))
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, minHeight: 42)
                .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Theme.stone))
        }
        .buttonStyle(.plain)
    }

    private func select(_ cell: Crossword.Cell) {
        let here = puzzle.entries.filter { $0.cells.contains(cell) }
        // A second tap on a crossing turns to the other word.
        let next = here.first { $0.id != selected && entry.cells.contains(cell) } ?? (entry.cells.contains(cell) ? nil : here.first)
        if let next { switchTo(next.id) }
    }

    private func switchTo(_ id: Int) {
        typed = [:]
        isWrong = false
        selected = id
    }

    private func type(_ letter: Character) {
        let done = locked
        guard !isWrong, !solved.contains(selected),
              let cell = entry.cells.first(where: { !done.contains($0) && typed[$0] == nil }) else { return }
        typed[cell] = letter
        SoundFX.shared.play(.tap)
        if entry.cells.allSatisfy({ done.contains($0) || typed[$0] != nil }) { check() }
    }

    private func delete() {
        if let cell = entry.cells.last(where: { typed[$0] != nil }) { typed[cell] = nil }
    }

    private func check() {
        let done = locked
        let right = zip(entry.cells, entry.answer).allSatisfy { done.contains($0) || typed[$0] == $1 }
        sound(right)
        guard right else {
            isWrong = true
            let word = selected
            later(0.6) {
                if word == selected {
                    typed = [:]
                    isWrong = false
                }
            }
            return
        }
        solved.insert(selected)
        // The crossings may have finished another word.
        for other in puzzle.entries where other.cells.allSatisfy(locked.contains) { solved.insert(other.id) }
        typed = [:]
        if solved.count >= puzzle.entries.count { return finish() }
        if let next = puzzle.entries.first(where: { !solved.contains($0.id) }) { switchTo(next.id) }
    }

    private func finish() {
        let missed = puzzle.entries.filter { !solved.contains($0.id) }.map {
            LessonModel.MissedItem(id: "word\($0.id)", question: $0.clue, answer: $0.answer)
        }
        done(solved.count, missed)
    }
}

// MARK: - Spell it and Bubbles

/// The picture and the English of the word to build.
private struct SpellPrompt: View {
    let word: SpellWord

    var body: some View {
        VStack(spacing: 10) {
            if let picture = word.picture { PictureView(name: picture, size: 96) }
            Text(word.prompt).font(Theme.heading(26, relativeTo: .title2)).foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 24)
    }
}

/// Tap the letters of the word in order. A wrong one costs two seconds.
struct SpellGame: View {
    let words: [SpellWord]
    let level: GameLevel
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    @EnvironmentObject private var speaker: Speaker
    @State private var index = 0
    @State private var score = 0
    @State private var typed = 0
    @State private var keys: [Character]
    @State private var wrong: Character?
    @State private var missed: [LessonModel.MissedItem] = []
    @State private var clock: Countdown

    init(words: [SpellWord], level: GameLevel, close: @escaping () -> Void, done: @escaping (Int, [LessonModel.MissedItem]) -> Void) {
        self.words = words
        self.level = level
        self.close = close
        self.done = done
        _keys = State(initialValue: words[0].grid(seed: .random(in: 0...UInt64.max)))
        _clock = State(initialValue: Countdown(seconds: TimeInterval(level.seconds ?? 45), from: .now))
    }

    private var word: SpellWord { words[index % words.count] }

    var body: some View {
        let letters = Array(word.answer)
        VStack(spacing: 0) {
            GameBar(clock: clock, score: score, level: level, color: MiniGame.spell.color) {
                if score > 0 { finish() } else { close() }
            }
            Spacer(minLength: 8)
            SpellPrompt(word: word)
            Text(letters.indices.map { $0 < typed ? String(letters[$0]) : "_" }.joined(separator: " "))
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .foregroundStyle(typed == letters.count ? Theme.greenText : Theme.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
                .padding(20)
                .accessibilityLabel("\(typed) of \(letters.count) letters")
            Spacer(minLength: 8)
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(88), spacing: 16), count: 3), spacing: 14) {
                ForEach(keys, id: \.self) { key in
                    Button { tap(key) } label: {
                        Text(String(key))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(wrong == key ? Theme.redText : Theme.ink)
                            .frame(width: 84, height: 84)
                            .background(Circle().fill(wrong == key ? Theme.redTint : Theme.bg))
                            .overlay(Circle().strokeBorder(wrong == key ? Theme.red : Theme.line, lineWidth: 2.5))
                            .contentShape(Circle())
                    }
                    .buttonStyle(PressableStyle())
                }
            }
            .padding(.bottom, 24)
        }
        .whenTimeIsUp(clock) { finish() }
    }

    private func tap(_ key: Character) {
        let letters = Array(word.answer)
        guard typed < letters.count, score < level.goal else { return }
        guard key == letters[typed] else {
            sound(false)
            clock.spend(2)
            wrong = key
            if !missed.contains(where: { $0.id == word.answer }) {
                missed.append(LessonModel.MissedItem(id: word.answer, question: word.prompt, answer: word.answer))
            }
            later(0.35) { wrong = nil }
            return
        }
        typed += 1
        if typed < letters.count { return Haptics.tap() }
        score += 1
        sound(true)
        speaker.say(word.answer)
        if score >= level.goal { return finish() }
        later(0.45) {
            index += 1
            typed = 0
            keys = word.grid(seed: .random(in: 0...UInt64.max))
        }
    }

    private func finish() { done(score, missed) }
}

/// The word in pieces, drifting about: tap them in order. From level 3 one of them doesn't belong.
struct BubbleGame: View {
    let words: [SpellWord]
    let level: GameLevel
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    @EnvironmentObject private var speaker: Speaker
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0
    @State private var score = 0
    /// Which bubbles have been used, in order.
    @State private var used: [Int] = []
    @State private var bubbles: [String]
    @State private var wrong: Int?
    @State private var missed: [LessonModel.MissedItem] = []
    @State private var clock: Countdown

    init(words: [SpellWord], level: GameLevel, close: @escaping () -> Void, done: @escaping (Int, [LessonModel.MissedItem]) -> Void) {
        self.words = words
        self.level = level
        self.close = close
        self.done = done
        _bubbles = State(initialValue: Self.bubbles(0, words, level))
        _clock = State(initialValue: Countdown(seconds: TimeInterval(level.seconds ?? 40), from: .now))
    }

    private static func bubbles(_ index: Int, _ words: [SpellWord], _ level: GameLevel) -> [String] {
        let pieces = words[index % words.count].pieces
        var all = pieces
        if level.number == MiniGame.levels,
           let extra = words.shuffled().lazy.flatMap(\.pieces).first(where: { !pieces.contains($0) }) {
            all.append(extra)
        }
        return all.shuffled()
    }

    private var word: SpellWord { words[index % words.count] }

    var body: some View {
        let built = used.map { bubbles[$0] }.joined()
        VStack(spacing: 0) {
            GameBar(clock: clock, score: score, level: level, color: MiniGame.bubbles.color) {
                if score > 0 { finish() } else { close() }
            }
            SpellPrompt(word: word).padding(.top, 20)
            TimelineView(.animation(paused: reduceMotion)) { context in
                GeometryReader { geo in
                    let time = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
                    ForEach(bubbles.indices, id: \.self) { number in
                        if !used.contains(number) { bubble(number).position(place(number, in: geo.size, at: time)) }
                    }
                }
            }
            Text(built + String(repeating: "_", count: max(0, word.answer.count - built.count)))
                .font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundStyle(built == word.answer ? Theme.greenText : Theme.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, minHeight: 68)
                .overlay(Capsule().strokeBorder(Theme.line, lineWidth: 2.5))
                .padding(20)
        }
        .whenTimeIsUp(clock) { finish() }
    }

    private func bubble(_ number: Int) -> some View {
        Button { tap(number) } label: {
            Text(bubbles[number])
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .frame(width: 96, height: 96)
                .background(Circle().fill(wrong == number ? Theme.red : MiniGame.bubbles.color))
                .contentShape(Circle())
        }
        .buttonStyle(PressableStyle())
    }

    /// Three to a row, the rows staggered, each bobbing in its own time.
    private func place(_ number: Int, in size: CGSize, at time: TimeInterval) -> CGPoint {
        let rows = (bubbles.count + 2) / 3
        let row = number / 3
        let inRow = min(3, bubbles.count - row * 3)
        let x = size.width * (CGFloat(number % 3) + 0.5) / CGFloat(inRow)
        let y = size.height * (CGFloat(row) + 0.5) / CGFloat(rows) + (number % 2 == 0 ? -18 : 18)
        return CGPoint(x: x + CGFloat(sin(time * 0.9 + Double(number) * 2)) * 8,
                       y: y + CGFloat(sin(time * 1.3 + Double(number))) * 14)
    }

    private func tap(_ number: Int) {
        guard score < level.goal else { return }
        let next = used.map { bubbles[$0] }.joined() + bubbles[number]
        guard word.answer.hasPrefix(next) else {
            sound(false)
            clock.spend(2)
            wrong = number
            if !missed.contains(where: { $0.id == word.answer }) {
                missed.append(LessonModel.MissedItem(id: word.answer, question: word.prompt, answer: word.answer))
            }
            later(0.35) { wrong = nil }
            return
        }
        used.append(number)
        if next != word.answer { return Haptics.tap() }
        score += 1
        sound(true)
        speaker.say(word.answer)
        if score >= level.goal { return finish() }
        later(0.45) {
            index += 1
            used = []
            bubbles = Self.bubbles(index, words, level)
        }
    }

    private func finish() { done(score, missed) }
}
