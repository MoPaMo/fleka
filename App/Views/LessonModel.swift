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

    let plan: LessonPlan
    let lexicon: FormLexicon
    let vocabulary: Vocabulary
    private let sentences: [String: Sentence]
    private let points: [String: GrammarPoint]
    /// Words and grammar points known before this lesson.
    private let knownWords: Set<String>
    private let skipWordCards: Bool
    private let knownPoints: Set<String>
    /// Words met and intros read in this lesson.
    @Published private(set) var seenNow: Set<String> = []
    @Published private(set) var introducedNow: Set<String> = []
    /// First-try results per grammar point, booked into FSRS when the lesson ends.
    private(set) var results: [String: PointResult] = [:]
    @Published private(set) var queue: [Exercise]
    @Published private(set) var index = 0
    @Published private(set) var phase: Phase = .answering
    @Published private(set) var combo = 0
    @Published private(set) var bestCombo = 0
    @Published private(set) var xp = 0
    @Published private(set) var firstTryCorrect = 0
    private var missed: Set<String> = []
    let total: Int

    init(plan: LessonPlan, vocabulary: Vocabulary, progress: CourseProgress) {
        self.plan = plan
        self.vocabulary = vocabulary
        knownWords = progress.seenWords
        // CI screenshots launch with -noTip to land straight on an exercise.
        let arguments = ProcessInfo.processInfo.arguments
        let skipIntros = arguments.contains("-noTip") || arguments.contains("-noGrammar")
        skipWordCards = arguments.contains("-noTip")
        let allPoints = plan.chapters.flatMap(\.grammarPoints)
        knownPoints = skipIntros ? Set(allPoints.map(\.id)) : progress.introducedPoints
        var pointLookup: [String: GrammarPoint] = [:]
        for point in allPoints { pointLookup[point.id] = point }
        points = pointLookup
        var forms: [String: [[String]]] = [:]
        for chapter in plan.chapters {
            for (lemma, list) in chapter.forms ?? [:] { forms[lemma] = list }
        }
        lexicon = FormLexicon(forms)
        var lookup: [String: Sentence] = [:]
        for sentence in plan.chapters.flatMap(\.sentences) { lookup[sentence.id] = sentence }
        sentences = lookup
        let playable = plan.exercises.filter { $0.type != nil }
        queue = playable
        total = playable.count
        if playable.isEmpty { phase = .finished }
    }

    var current: Exercise? { index < queue.count ? queue[index] : nil }
    var isShowingFeedback: Bool { if case .feedback = phase { return true }; return false }
    var progress: Double { queue.isEmpty ? 1 : Double(index) / Double(queue.count) }
    var accuracy: Double { total == 0 ? 1 : Double(firstTryCorrect) / Double(total) }

    func sentence(for exercise: Exercise) -> Sentence? { exercise.sentence.flatMap { sentences[$0] } }

    /// A grammar point this exercise uses that you haven't had an intro for yet.
    var pendingIntro: GrammarPoint? {
        guard let exercise = current, !isShowingFeedback else { return nil }
        for id in exercise.points ?? [] where !knownPoints.contains(id) && !introducedNow.contains(id) {
            if let point = points[id], point.intro != nil { return point }
        }
        return nil
    }

    func dismissIntro() {
        if let point = pendingIntro { introducedNow.insert(point.id) }
    }

    /// Words of the coming exercise you have never met: introduced on their own card first,
    /// so no exercise ever asks for a word you haven't seen.
    var pendingWords: [Word] {
        guard !skipWordCards, pendingIntro == nil, let exercise = current, !isShowingFeedback else { return [] }
        return words(for: exercise).filter { !knownWords.contains($0.lemma) && !seenNow.contains($0.lemma) }
    }

    func dismissWords() {
        seenNow.formUnion(pendingWords.map(\.lemma))
    }

    func example(for point: GrammarPoint) -> Sentence? { point.example.flatMap { sentences[$0] } }

    /// Every word of the exercise's sentence with its meaning.
    func words(for exercise: Exercise) -> [Word] {
        guard let sentence = sentence(for: exercise) else { return [] }
        return vocabulary.words(in: sentence.hr)
    }

    /// Words you haven't met before; shown with their meaning.
    func newWords(for exercise: Exercise, excluding hidden: String? = nil) -> [Word] {
        let hiddenLemma = hidden.flatMap { vocabulary.entry($0)?.lemma }
        return words(for: exercise).filter {
            !knownWords.contains($0.lemma) && !seenNow.contains($0.lemma) && $0.lemma != hiddenLemma
        }
    }

    /// Shows the answer and counts the item as missed, so it comes back at the end.
    func giveUp(solution: String?) {
        guard let exercise = current else { return }
        submit(correct: false, solution: solution, lines: exercise.explain.map { [$0] } ?? [])
    }

    /// Records an answer and shows feedback. Missed items come back once at the end.
    func submit(correct: Bool, solution: String? = nil, lines: [String] = []) {
        guard let exercise = current, !isShowingFeedback else { return }
        seenNow.formUnion(words(for: exercise).map(\.lemma))
        if !missed.contains(exercise.id) {
            for point in exercise.points ?? [] {
                var result = results[point] ?? PointResult()
                result.total += 1
                if correct { result.correct += 1 }
                results[point] = result
            }
        }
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
        if let exercise = current { seenNow.formUnion(words(for: exercise).map(\.lemma)) }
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
