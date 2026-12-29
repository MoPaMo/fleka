import SwiftUI
import FlekaCore

// MARK: - A game from start to finish

/// Every mini-game runs in here: the level and what it takes, the game itself, then the star and the way on.
struct GameView: View {
    let start: GameStart
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var store: ProgressStore
    @Environment(\.dismiss) private var dismiss
    @State private var phase = Phase.intro
    @State private var number = 1
    @State private var round = 0
    @State private var words: [Word] = []
    @State private var items: [Exercise] = []
    @State private var deck = GameDeck()
    @State private var score = 0
    @State private var missed: [LessonModel.MissedItem] = []
    @State private var outcome: ProgressStore.ActivityOutcome?

    private enum Phase { case intro, playing, done }

    private var game: MiniGame { start.game }
    private var level: GameLevel { game.level(number) }

    private var isReady: Bool {
        switch game {
        case .pairs, .ear: return words.count >= MiniGame.fewestWords
        case .sort: return words.count == MiniGame.sortLength
        case .speed: return items.count >= level.goal
        case .sprint: return items.count == level.goal
        case .lives: return items.count >= level.goal
        case .chat: return deck.chat.count == MiniGame.chatLength
        case .crossword: return deck.puzzle?.entries.count == level.goal
        case .odd: return deck.odd.count >= level.goal
        case .cases: return deck.cases.count >= level.goal
        case .table: return deck.tables.count >= 3
        case .spell, .bubbles: return deck.spell.count >= MiniGame.fewestWords
        }
    }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            switch phase {
            case .intro:
                GameIntro(start: start, level: level, stars: store.progress.stars(start.spot),
                          best: game == .speed ? store.progress.counter("speedBest") : game == .lives ? store.progress.counter("livesBest") : 0,
                          isReady: isReady, play: play) { dismiss() }
            case .playing:
                playing.id(round)
            case .done:
                GameResultView(game: game, level: level, stars: store.progress.stars(start.spot), score: score, outcome: outcome,
                               missed: missed, again: play, next: next) { dismiss() }
            }
        }
        .onAppear(perform: prepare)
    }

    @ViewBuilder private var playing: some View {
        switch game {
        case .pairs, .ear:
            PairsGame(words: words, level: level, game: game, cast: start.cast, close: { dismiss() }, done: finish)
        case .sprint:
            SprintGame(items: items, level: level, lexicon: content.analyzer.lexicon, close: { dismiss() }, done: finish)
        case .speed:
            SpeedRoundView(items: items, level: level, close: { dismiss() }, done: finish)
        case .sort:
            GenderSortView(words: words, close: { dismiss() }, done: finish)
        case .lives:
            LivesGame(items: items, level: level, close: { dismiss() }, done: finish)
        case .chat:
            ChatGame(turns: deck.chat, level: level, cast: start.cast, close: { dismiss() }, done: finish)
        case .crossword:
            if let puzzle = deck.puzzle { CrosswordGame(puzzle: puzzle, level: level, close: { dismiss() }, done: finish) }
        case .odd:
            OddGame(rounds: deck.odd, level: level, close: { dismiss() }, done: finish)
        case .cases:
            CaseGame(cards: deck.cases, level: level, close: { dismiss() }, done: finish)
        case .table:
            TableGame(tables: deck.tables, level: level, close: { dismiss() }, done: finish)
        case .spell:
            SpellGame(words: deck.spell, level: level, close: { dismiss() }, done: finish)
        case .bubbles:
            BubbleGame(words: deck.spell, level: level, close: { dismiss() }, done: finish)
        }
    }

    private func prepare() {
        guard phase == .intro else { return }
        number = store.progress.nextLevel(start.spot)
        load()
        // CI screenshots: -gamePlay starts at once, -gameDone shows the result.
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-gamePlay") {
            play()
        } else if arguments.contains("-gameDone") {
            phase = .playing
            finish(level.goal, [LessonModel.MissedItem(id: "x", question: "I'm reading a book.", answer: "Čitam knjigu.")])
        }
    }

    private func load() {
        let seed = UInt64.random(in: 0...UInt64.max)
        let progress = store.progress
        switch game {
        case .pairs, .ear:
            words = LessonPlanner.gameWords(chapters: content.chapters, chapter: start.chapterID, progress: progress, seed: seed)
        case .sort:
            words = Array(LessonPlanner.sortingWords(chapters: content.chapters, progress: progress, seed: seed).prefix(MiniGame.sortLength))
        case .chat:
            deck.chat = LessonPlanner.chatRound(vocabulary: content.vocabulary, progress: progress, seed: seed)
        case .crossword:
            deck.puzzle = LessonPlanner.crossword(chapters: content.chapters, chapter: start.chapterID, progress: progress,
                                                  vocabulary: content.vocabulary, count: level.goal, seed: seed)
        case .odd:
            deck.odd = LessonPlanner.oddRounds(chapters: content.chapters, chapter: start.chapterID, progress: progress, seed: seed)
        case .cases:
            deck.cases = LessonPlanner.caseCards(chapters: content.chapters, chapter: start.chapterID, progress: progress, seed: seed)
        case .spell, .bubbles:
            let words = LessonPlanner.spellWords(chapters: content.chapters, chapter: start.chapterID, progress: progress, seed: seed)
            deck.spell = game == .bubbles ? words.filter { $0.pieces.count > 1 } : words
        case .table:
            deck.tables = LessonPlanner.formTables(chapters: content.chapters, chapter: start.chapterID, progress: progress, seed: seed)
        case .speed, .lives:
            items = LessonPlanner.speedRound(chapters: content.chapters, chapter: start.chapterID, progress: progress,
                                             vocabulary: content.vocabulary, seed: seed)
        case .sprint:
            items = LessonPlanner.sprint(level: level, chapters: content.chapters, chapter: start.chapterID, progress: progress,
                                         vocabulary: content.vocabulary, seed: seed)
        }
    }

    private func play() {
        load()
        guard isReady else { return }
        round += 1
        phase = .playing
    }

    private func next() {
        number = store.progress.nextLevel(start.spot)
        load()
        phase = .intro
    }

    private func finish(_ score: Int, _ missed: [LessonModel.MissedItem]) {
        guard phase == .playing else { return }  // the last answer and the end of the time can come together
        self.score = score
        self.missed = missed
        outcome = score > 0 ? store.finish(game, level: level, at: start.spot, score: score) : nil
        if score > 0 { SoundFX.shared.play(.finish) }
        phase = .done
    }
}

// MARK: - Looks

extension MiniGame {
    var symbol: String {
        switch self {
        case .pairs: return "rectangle.grid.2x2.fill"
        case .speed: return "stopwatch.fill"
        case .sprint: return "flag.checkered"
        case .ear: return "headphones"
        case .sort: return "square.stack.3d.up.fill"
        case .chat: return "bubble.left.and.bubble.right.fill"
        case .crossword: return "squareshape.split.3x3"
        case .odd: return "questionmark.diamond.fill"
        case .table: return "tablecells.fill"
        case .lives: return "heart.fill"
        case .cases: return "tray.2.fill"
        case .spell: return "circle.grid.3x3.fill"
        case .bubbles: return "bubbles.and.sparkles.fill"
        }
    }

    var color: Color {
        switch self {
        case .pairs: return Theme.purple
        case .speed: return Theme.gold
        case .sprint: return Theme.green
        case .ear: return Theme.blue
        case .sort: return Theme.red
        case .chat: return Theme.teal
        case .crossword: return Theme.orange
        case .odd: return Theme.purple
        case .table: return Theme.blue
        case .lives: return Theme.red
        case .cases: return Theme.green
        case .spell: return Theme.blue
        case .bubbles: return Theme.purple
        }
    }

    var edge: Color {
        switch self {
        case .pairs: return Theme.purpleEdge
        case .speed: return Theme.goldEdge
        case .sprint: return Theme.greenEdge
        case .ear: return Theme.blueEdge
        case .sort: return Theme.redEdge
        case .chat: return Theme.tealEdge
        case .crossword: return Theme.orangeEdge
        case .odd: return Theme.purpleEdge
        case .table: return Theme.blueEdge
        case .lives: return Theme.redEdge
        case .cases: return Theme.greenEdge
        case .spell: return Theme.blueEdge
        case .bubbles: return Theme.purpleEdge
        }
    }

    /// Its colour as text on the page.
    var textColor: Color {
        switch self {
        case .pairs: return Theme.purpleText
        case .speed: return Theme.goldText
        case .sprint: return Theme.greenText
        case .ear: return Theme.blueText
        case .sort: return Theme.redText
        case .chat: return Theme.tealText
        case .crossword: return Theme.orangeText
        case .odd: return Theme.purpleText
        case .table: return Theme.blueText
        case .lives: return Theme.redText
        case .cases: return Theme.greenText
        case .spell: return Theme.blueText
        case .bubbles: return Theme.purpleText
        }
    }

    /// Text on its colour.
    var onColor: Color {
        switch self {
        case .speed, .chat: return Theme.onLight
        case .sprint, .cases: return Theme.onGreen
        case .ear, .table, .spell: return Theme.onBlue
        case .pairs, .sort, .crossword, .odd, .lives, .bubbles: return .white
        }
    }
}

// MARK: - Before the game

private struct GameIntro: View {
    let start: GameStart
    let level: GameLevel
    let stars: Int
    /// The speed round's record; 0 if there is none.
    let best: Int
    let isReady: Bool
    let play: () -> Void
    let close: () -> Void

    var body: some View {
        let game = start.game
        VStack(spacing: 0) {
            ZStack {
                Text(game.title).font(Theme.heading(20, relativeTo: .headline)).foregroundStyle(Theme.muted)
                    .accessibilityAddTraits(.isHeader)
                HStack {
                    CloseButton(label: "Close", action: close)
                    Spacer()
                }
            }
            Spacer(minLength: 12)
            StarArc(stars: stars)
            CharacterView(cast: start.cast, idle: true)
                .characterFrame(start.cast, height: start.cast == .fleka ? 160 : 210)
            Text(game.rule(level))
                .font(Theme.heading(22, relativeTo: .title3))
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 34)
            if best > 0 {
                Label("Your best: \(best)", systemImage: "trophy.fill").capsLabel(Theme.goldText, size: 15).padding(.top, 10)
            }
            HStack(spacing: 0) {
                fact("Level", "\(level.number) of \(MiniGame.levels)")
                Rectangle().fill(Theme.line).frame(width: 2)
                fact("Earn up to", "\(level.xp(for: level.goal)) XP")
            }
            .fixedSize(horizontal: false, vertical: true)
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Theme.line, lineWidth: 2))
            .padding(.top, 24)
            Spacer(minLength: 12)
            if !isReady {
                Text("Come back when you've met a few more words.")
                    .font(Theme.font(16, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.redText)
                    .padding(.bottom, 12)
            }
            Button("Play", action: play)
                .buttonStyle(ChunkyButtonStyle(fill: game.color, edge: game.edge, text: game.onColor))
                .disabled(!isReady)
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 24)
    }

    private func fact(_ title: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(title).capsLabel(Theme.muted, size: 13)
            Text(value).font(Theme.heading(20, relativeTo: .title3)).foregroundStyle(start.game.textColor)
        }
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// Three big stars in an arc: gold for every level passed. `pops` lets the newest one jump.
struct StarArc: View {
    let stars: Int
    var pops = false
    @State private var landed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 14) {
            ForEach(1...MiniGame.levels, id: \.self) { number in
                let isNew = pops && number == stars && !reduceMotion
                Image(systemName: "star.fill")
                    .font(.system(size: 42, weight: .black))
                    .foregroundStyle(number <= stars && (landed || !isNew) ? Theme.gold : Theme.stone)
                    .scaleEffect(isNew && !landed ? 0.4 : 1)
                    .rotationEffect(.degrees(Double(number - 2) * 14))
                    .offset(y: number == 2 ? -12 : 0)
            }
        }
        .padding(.top, 12)
        .padding(.bottom, 10)
        .onAppear {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.5).delay(0.35)) { landed = true }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(stars) of \(MiniGame.levels) stars")
    }
}

// MARK: - During the game

struct CloseButton: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark").font(.system(size: 22, weight: .bold)).foregroundStyle(Theme.muted)
                .frame(width: 32, height: 32)
        }
        .accessibilityLabel(label)
    }
}

/// The way out, how far you are with the XP on the way, and the time left.
struct GameBar: View {
    let clock: Countdown
    let score: Int
    let level: GameLevel
    let color: Color
    let close: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            CloseButton(label: "End the game", action: close)
            QuestBar(value: Double(score) / Double(max(1, level.goal)), color: color, height: 16)
                .overlay { marks }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(score) of \(level.goal)")
            TimelineView(.periodic(from: .now, by: 0.2)) { context in
                let left = Int(clock.left(at: context.date).rounded(.up))
                HStack(spacing: 5) {
                    Image(systemName: clock.isPaused ? "pause.fill" : "clock.fill")
                    Text(String(format: "%d:%02d", left / 60, left % 60)).monospacedDigit()
                }
                .font(Theme.font(17, .heavy, relativeTo: .headline))
                .foregroundStyle(left <= 10 ? Theme.redText : Theme.ink)
                .frame(minWidth: 68, alignment: .trailing)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(left) seconds left")
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    private var marks: some View {
        GeometryReader { geo in
            ForEach(level.milestones.indices, id: \.self) { index in
                let share = CGFloat(index + 1) / CGFloat(level.milestones.count)
                let reached = score * level.milestones.count >= level.goal * (index + 1)
                Text("\(level.milestones[index])")
                    .font(.system(size: 13, weight: .heavy, design: .rounded))
                    .foregroundStyle(reached ? Color.white : Theme.inkSoft)
                    .frame(width: 26, height: 26)
                    .background(Circle().fill(reached ? color : Theme.stone))
                    .position(x: min(geo.size.width * share, geo.size.width - 13), y: geo.size.height / 2)
            }
        }
    }
}

// MARK: - After the game

struct GameResultView: View {
    let game: MiniGame
    let level: GameLevel
    let stars: Int
    let score: Int
    let outcome: ProgressStore.ActivityOutcome?
    let missed: [LessonModel.MissedItem]
    let again: () -> Void
    let next: () -> Void
    let done: () -> Void

    private var won: Bool { score >= level.goal }

    private var caption: String {
        let unit = switch game {
        case .pairs, .ear: "pairs"
        case .speed, .sprint, .lives: "right"
        case .sort, .cases: "sorted"
        case .chat: "replies"
        case .crossword, .spell, .bubbles: "words"
        case .odd: "found"
        case .table: "forms placed"
        }
        if won { return "\(score) \(unit)" }
        let missing = level.goal - score
        return "\(score) of \(level.goal) \(unit). \(missing) more for the star."
    }

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: 18) {
                    StarArc(stars: stars, pops: outcome?.newStar == true).padding(.top, 20)
                    Mascot(mood: won ? .cheer : score > 0 ? .happy : .oops).frame(height: 160)
                    VStack(spacing: 6) {
                        Text(won ? "Bravo!" : score > 0 ? "Skoro!" : "Time's up")
                            .font(Theme.heading(32, relativeTo: .largeTitle)).foregroundStyle(Theme.goldText)
                        Text(caption).font(Theme.font(19, .medium, relativeTo: .title3)).foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.center)
                    }
                    .accessibilityElement(children: .combine)
                    if let outcome {
                        HStack(spacing: 12) {
                            BigStat(title: "Total XP", value: "\(outcome.xp)", icon: "bolt.fill", color: Theme.gold, text: Theme.goldText)
                            if outcome.best > 0 {
                                BigStat(title: outcome.newBest ? "New best" : "Best", value: "\(outcome.best)", icon: "trophy.fill",
                                        color: outcome.newBest ? Theme.orange : Theme.blue,
                                        text: outcome.newBest ? Theme.orangeText : Theme.blueText)
                            }
                        }
                        if outcome.streakExtended {
                            Label("\(outcome.streak) day streak!", systemImage: "flame.fill")
                                .font(Theme.font(20, .heavy, relativeTo: .title3)).foregroundStyle(Theme.orangeText)
                        }
                        if outcome.levelAfter.number > outcome.levelBefore.number {
                            LevelUpCard(level: outcome.levelAfter)
                        }
                        if !outcome.unlocks.isEmpty { UnlockList(unlocks: outcome.unlocks) }
                    } else {
                        Text("Get at least one right to count it for your streak.")
                            .font(Theme.font(16, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                            .multilineTextAlignment(.center)
                    }
                    if !missed.isEmpty { MissedList(items: missed) }
                }
                .padding(24)
            }
            if won { ConfettiView() }
        }
        .safeAreaInset(edge: .bottom) {
            HStack(spacing: 12) {
                if won && level.number == MiniGame.levels {
                    Button("Play again", action: again).buttonStyle(OutlineButtonStyle())
                    Button("Done", action: done).buttonStyle(ChunkyButtonStyle())
                } else {
                    Button("Done", action: done).buttonStyle(OutlineButtonStyle())
                    Button(won ? "Next level" : "Try again", action: won ? next : again).buttonStyle(ChunkyButtonStyle())
                }
            }
            .padding(20)
            .background(Theme.bg)
        }
    }
}
