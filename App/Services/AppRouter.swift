import Foundation

/// What's on screen above the tabs: a lesson, a mini-game, and which tab is selected.
@MainActor
final class AppRouter: ObservableObject {
    enum Tab: Hashable { case journey, practice, quests, me }
    enum Game: String, Identifiable { case speed, sort; var id: String { rawValue } }

    @Published var tab: Tab = .journey
    @Published var lesson: LessonPlan?
    @Published var game: Game?
}
