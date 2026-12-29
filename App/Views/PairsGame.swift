import SwiftUI
import FlekaCore

/// Match words to their meanings against the clock. As pairs go, new ones come in. By ear, the words are only spoken.
struct PairsGame: View {
    let level: GameLevel
    let game: MiniGame
    let cast: Cast
    let close: () -> Void
    let done: (Int, [LessonModel.MissedItem]) -> Void
    @EnvironmentObject private var speaker: Speaker
    @State private var board: PairsBoard
    @State private var clock: Countdown
    /// The tiles of a wrong pair, red for a moment.
    @State private var wrongWord: Int?
    @State private var wrongMeaning: Int?

    init(words: [Word], level: GameLevel, game: MiniGame, cast: Cast, close: @escaping () -> Void,
         done: @escaping (Int, [LessonModel.MissedItem]) -> Void) {
        self.level = level
        self.game = game
        self.cast = cast
        self.close = close
        self.done = done
        // By ear takes longer, so there's less on the board.
        _board = State(initialValue: PairsBoard(deck: words, goal: level.goal, rows: game == .ear ? 4 : 5, seed: .random(in: 0...UInt64.max)))
        _clock = State(initialValue: Countdown(seconds: TimeInterval(level.seconds ?? 90), from: .now))
    }

    private var byEar: Bool { game == .ear }

    var body: some View {
        VStack(spacing: 0) {
            GameBar(clock: clock, score: board.matched, level: level, color: game.color) {
                if board.matched > 0 { finish() } else { close() }
            }
            Text(byEar ? "Tap what you hear" : "Tap the matching pairs")
                .font(Theme.heading(24, relativeTo: .title2))
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 18)
                .padding(.horizontal, 20)
            Spacer(minLength: 12)
            VStack(spacing: 14) {
                ForEach(0..<board.rows, id: \.self) { row in
                    HStack(spacing: 14) {
                        wordCell(row)
                        meaningCell(row)
                    }
                    .frame(minHeight: 64, maxHeight: 96)
                }
            }
            .padding(.horizontal, 20)
            Spacer(minLength: 12)
        }
        .task(id: clock) {
            try? await Task.sleep(for: .seconds(clock.left(at: .now)))
            if !Task.isCancelled { finish() }
        }
    }

    private func wordCell(_ row: Int) -> some View {
        cell(board.words[row]) { tile in
            let hidden = byEar && !tile.isMatched
            OptionButton(text: hidden ? "Play word \(row + 1)" : tile.word.name, symbol: hidden ? "speaker.wave.2.fill" : nil,
                         look: look(tile, picked: board.pickedWord == row, wrong: wrongWord), fills: true) {
                react(to: board.tapWord(row))
                DispatchQueue.main.async { speaker.say(tile.word.name, by: byEar ? cast : nil) }
            }
        }
    }

    private func meaningCell(_ row: Int) -> some View {
        cell(board.meanings[row]) { tile in
            // Words a picture shows clearly are matched to it, without the detour through English.
            OptionButton(text: tile.word.brief, picture: tile.word.clearPicture,
                         look: look(tile, picked: board.pickedMeaning == row, wrong: wrongMeaning), fills: true) {
                react(to: board.tapMeaning(row))
            }
        }
    }

    /// Keeps its place while it's empty. A matched tile fades until the next ones come in.
    private func cell<Button: View>(_ tile: PairsBoard.Tile?, @ViewBuilder button: (PairsBoard.Tile) -> Button) -> some View {
        ZStack {
            Color.clear
            if let tile {
                button(tile)
                    .disabled(tile.isMatched)
                    .opacity(tile.isMatched ? 0.4 : 1)
                    .id(tile.id)
                    .transition(.asymmetric(insertion: .scale(scale: 0.85).combined(with: .opacity), removal: .opacity))
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func look(_ tile: PairsBoard.Tile, picked: Bool, wrong: Int?) -> OptionButton.Look {
        if tile.isMatched { return .correct }
        if tile.id == wrong { return .wrong }
        return picked ? .selected : .idle
    }

    private func react(to outcome: PairsBoard.Outcome) {
        switch outcome {
        case .ignored:
            break
        case .picked:
            Haptics.tap()
        case .matched:
            SoundFX.shared.play(.match)
            Haptics.success()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                if board.isDone { finish() } else { withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) { board.deal() } }
            }
        case let .missed(word, meaning):
            SoundFX.shared.play(.wrong)
            Haptics.error()
            wrongWord = board.words.compactMap { $0 }.first { $0.word == word }?.id
            wrongMeaning = board.meanings.compactMap { $0 }.first { $0.word == meaning }?.id
            let shown = (wrongWord, wrongMeaning)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                if shown == (wrongWord, wrongMeaning) { (wrongWord, wrongMeaning) = (nil, nil) }
            }
        }
    }

    private func finish() {
        done(board.matched, board.missed.map { LessonModel.MissedItem(id: $0.lemma, question: $0.brief, answer: $0.entry) })
    }
}
