import FlekaCore
import Foundation

/// A mini-game about to be played: which one, with whom, and where its stars are kept.
struct GameStart: Identifiable, Equatable {
    let game: MiniGame
    let cast: Cast
    /// "ec10-2" by the path, the game's name in Practice.
    let spot: String
    /// The chapter whose words and rules come first.
    var chapterID: String?
    var id: String { spot }

    /// From Practice, with everything you've covered so far.
    static func practice(_ game: MiniGame) -> GameStart { GameStart(game: game, cast: game.host, spot: game.rawValue) }
}

/// What's on screen above the tabs: a lesson, a mini-game, and which tab is selected.
@MainActor
final class AppRouter: ObservableObject {
    enum Tab: Hashable { case journey, practice, quests, me }

    @Published var tab: Tab = .journey
    @Published var lesson: LessonPlan?
    @Published var game: GameStart?
}
