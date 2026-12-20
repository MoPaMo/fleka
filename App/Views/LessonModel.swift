import Foundation
import FlekaCore

/// Runs one lesson: the exercise queue, combo, XP, and retries of missed items.
@MainActor
final class LessonModel: ObservableObject {
    struct Feedback: Equatable {
        let correct: Bool
        let title: String
        let solution: String?
        let lines: [String]
    }

    enum Phase: Equatable {
        case answering
        case feedback(Feedback)
        case finished
    }

    let chapter: Chapter
    let lexicon: FormLexicon
    @Published private(set) var queue: [Exercise]
    @Published private(set) var index = 0
    @Published private(set) var phase: Phase = .answering
    @Published private(set) var combo = 0
    @Published private(set) var bestCombo = 0
    @Published private(set) var xp = 0
    @Published private(set) var firstTryCorrect = 0
    private var missed: Set<String> = []
    let total: Int

    init(chapter: Chapter) {
        self.chapter = chapter
        lexicon = chapter.lexicon
        let playable = chapter.exercises.filter { $0.type != nil }
        queue = playable
        total = playable.count
        if playable.isEmpty { phase = .finished }
    }

    var current: Exercise? { index < queue.count ? queue[index] : nil }
    var isShowingFeedback: Bool { if case .feedback = phase { return true }; return false }
    var progress: Double { queue.isEmpty ? 1 : Double(index) / Double(queue.count) }
    var accuracy: Double { total == 0 ? 1 : Double(firstTryCorrect) / Double(total) }

    func sentence(for exercise: Exercise) -> Sentence? { chapter.sentence(exercise.sentence) }

    /// Records an answer and shows feedback. Missed items come back once at the end.
    func submit(correct: Bool, solution: String? = nil, lines: [String] = []) {
        guard let exercise = current, !isShowingFeedback else { return }
        if correct {
            combo += 1
            bestCombo = max(bestCombo, combo)
            xp += 10 + min(combo, 5) * 2
            if !missed.contains(exercise.id) { firstTryCorrect += 1 }
            Haptics.success()
        } else {
            combo = 0
            if !missed.contains(exercise.id) {
                missed.insert(exercise.id)
                queue.append(exercise)
            }
            Haptics.error()
        }
        let title = correct ? Theme.praise(combo: combo) : "Netočno"
        phase = .feedback(Feedback(correct: correct, title: title, solution: solution, lines: lines))
    }

    /// Moves on without scoring, e.g. when the learner can't speak right now.
    func skip() {
        index += 1
        phase = index >= queue.count ? .finished : .answering
    }

    func next() {
        index += 1
        phase = index >= queue.count ? .finished : .answering
    }

    /// Feedback lines for a typed or built answer.
    func feedback(for result: CheckResult, exercise: Exercise) -> (solution: String?, lines: [String]) {
        if result.accepted {
            let notes = result.flags.map { flag -> String in
                switch flag {
                case let .missingDiacritics(_, expected): return "Watch the diacritics: \(expected)"
                case let .cSwap(_, expected): return "č and ć are different letters: \(expected)"
                case let .typo(_, expected): return "Small typo: \(expected)"
                }
            }
            return (notes.isEmpty ? nil : result.closestAnswer, notes)
        }
        var lines = result.diagnoses.map(\.message)
        if result.wordOrderOnly {
            lines.append("Right words, wrong order. Little words like sam, je, mu and se go second.")
        }
        if let explain = exercise.explain { lines.append(explain) }
        return (result.closestAnswer, lines)
    }
}
