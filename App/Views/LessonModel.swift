import Foundation
import SwiftUI
import FlekaCore

/// Runs one lesson: teaching cards, new words, the exercise queue, combo, XP and retries.
@MainActor
final class LessonModel: ObservableObject {
    struct Feedback: Equatable {
        let correct: Bool
        let title: String
        /// The right answer, with the words that differ from yours highlighted.
        let solution: AttributedString?
        let lines: [String]
    }

    enum Phase: Equatable {
        case answering
        case feedback(Feedback)
        case finished
    }

    /// Something you got wrong, for the review list on the finish screen.
    struct MissedItem: Identifiable, Equatable {
        let id: String
        let question: String
        let answer: String
    }

    let plan: LessonPlan
    let lexicon: FormLexicon
    let vocabulary: Vocabulary
    private let sentences: [String: Sentence]
    private let points: [String: GrammarPoint]
    private let knownWords: Set<String>
    private let knownPoints: Set<String>
    private let skipWordCards: Bool

    @Published private(set) var queue: [Exercise]
    @Published private(set) var index = 0
    @Published private(set) var phase: Phase = .answering
    @Published private(set) var combo = 0
    @Published private(set) var bestCombo = 0
    @Published private(set) var xp = 0
    @Published private(set) var firstTryCorrect = 0
    /// Set for a moment when the combo reaches 3, 5, 10, ... so the view can celebrate.
    @Published var comboBanner: Int?
    @Published private(set) var seenNow: Set<String> = []
    @Published private(set) var introducedNow: Set<String> = []
    private(set) var spoken = 0
    @Published private(set) var missedItems: [MissedItem] = []
    private var missed: Set<String> = []
    private var rightFirstTime: Set<String> = []
    private var attempts: [Attempt] = []
    private let analyzer: ErrorAnalyzer
    private var shownAt = Date()
    private var usedHint = false
    /// The rule and your last errors, shown before weak-spot practice.
    @Published private(set) var showsReminder = false
    let total: Int
    /// Your last answer, for the flag report, and the items flagged in this lesson.
    private(set) var lastAnswer: String?
    private var comboBefore = 0
    @Published private(set) var flagged: Set<String> = []
    let startedAt = Date()

    init(plan: LessonPlan, vocabulary: Vocabulary, progress: CourseProgress) {
        self.plan = plan
        self.vocabulary = vocabulary
        knownWords = progress.seenWords
        // CI screenshots: -noTip lands straight on an exercise, -noGrammar on the word cards.
        let arguments = ProcessInfo.processInfo.arguments
        let skipTeaching = arguments.contains("-noTip") || arguments.contains("-noGrammar")
        skipWordCards = arguments.contains("-noTip")
        let allPoints = plan.chapters.flatMap(\.grammarPoints)
        var known = skipTeaching ? Set(allPoints.map(\.id)) : progress.introducedPoints
        // CI screenshots: -knowEarlier treats the chapter's earlier points as taught, so the step's own cards show.
        if arguments.contains("-knowEarlier"), let step = plan.step, let chapter = plan.chapters.first {
            let steps = LessonPlanner.steps(for: chapter)
            if step < steps.count, case let .learn(point) = steps[step] {
                known.formUnion(chapter.grammarPoints.map(\.id).filter { $0 != point.id })
            }
        }
        knownPoints = known
        var pointLookup: [String: GrammarPoint] = [:]
        for point in allPoints { pointLookup[point.id] = point }
        points = pointLookup
        var forms: [String: [[String]]] = [:]
        for chapter in plan.chapters {
            for (lemma, list) in chapter.forms ?? [:] { forms[lemma] = list }
        }
        lexicon = FormLexicon(forms)
        analyzer = ErrorAnalyzer(lexicon: lexicon, vocabulary: vocabulary)
        var lookup: [String: Sentence] = [:]
        for sentence in plan.chapters.flatMap(\.sentences) { lookup[sentence.id] = sentence }
        sentences = lookup
        var playable = plan.exercises.filter { $0.type != nil }
        // CI screenshots: -jumpTo <kind> starts with the first exercise of that kind.
        if let flag = arguments.firstIndex(of: "-jumpTo"), flag + 1 < arguments.count,
           let found = playable.firstIndex(where: { $0.kind == arguments[flag + 1] }) {
            playable.insert(playable.remove(at: found), at: 0)
        }
        queue = playable
        total = playable.count
        if playable.isEmpty { phase = .finished }
        showsReminder = plan.spotKey != nil && !playable.isEmpty && !arguments.contains("-noTip")
        if arguments.contains("-finishNow"), total > 0 {
            xp = 14
            bestCombo = 7
            firstTryCorrect = total
            index = queue.count
            if arguments.contains("-celebrate") {
                firstTryCorrect = max(0, total - 2)
                missed = ["a", "b"]
                missedItems = [MissedItem(id: "a", question: "My sister is eating an apple.", answer: "Sestra jede jabuku."),
                               MissedItem(id: "b", question: "I'm not tired.", answer: "Nisam umoran.")]
            }
            phase = .finished
        } else if arguments.contains("-showFeedback"), let exercise = current {
            var solution = exercise.acceptedAnswers.first
            if let answer = exercise.answer, let prompt = exercise.prompt, prompt.contains(Blank.marker) {
                solution = Blank.fill(prompt, with: answer).sentence
            }
            submit(correct: false, solution: solution, typed: "Sestra jede jabuka.",
                   lines: exercise.explain.map { [$0] } ?? [])
        } else if arguments.contains("-showCorrect"), current != nil {
            submit(correct: true, solution: nil, typed: "", lines: [])
        }
    }

    var current: Exercise? { index < queue.count ? queue[index] : nil }

    /// The speaker's face: pleased after a right answer, sorry after a wrong one.
    var castMood: CastMood {
        if case let .feedback(feedback) = phase { return feedback.correct ? .happy : .sad }
        return .neutral
    }
    var isShowingFeedback: Bool { if case .feedback = phase { return true }; return false }
    var progress: Double { queue.isEmpty ? 1 : Double(index) / Double(queue.count) }
    /// Out of the items you answered; skipped and flagged ones don't count.
    var accuracy: Double {
        let answered = firstTryCorrect + missed.count
        return answered == 0 ? 1 : Double(firstTryCorrect) / Double(answered)
    }
    var isPerfect: Bool { missed.isEmpty && firstTryCorrect > 0 }
    var perfectBonus: Int { isPerfect ? 5 : 0 }
    /// Words met for the first time in this lesson, shown in purple.
    var newWords: Set<String> { seenNow.subtracting(knownWords) }

    /// How long the lesson took, as "3:35".
    func elapsedText(now: Date = .now) -> String {
        let arguments = ProcessInfo.processInfo.arguments
        let seconds = arguments.contains("-finishNow") ? 215 : max(0, Int(now.timeIntervalSince(startedAt)))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }

    func sentence(for exercise: Exercise) -> Sentence? { exercise.sentence.flatMap { sentences[$0] } }
    func sentence(id: String?) -> Sentence? { id.flatMap { sentences[$0] } }

    // MARK: - Teaching and new words

    /// A grammar point this exercise uses that you haven't been taught yet.
    var pendingTeach: GrammarPoint? {
        guard let exercise = current, !isShowingFeedback else { return nil }
        for id in exercise.points ?? [] where !knownPoints.contains(id) && !introducedNow.contains(id) {
            if let point = points[id], !(point.teach ?? []).isEmpty { return point }
        }
        return nil
    }

    func finishTeaching() {
        if let point = pendingTeach { introducedNow.insert(point.id) }
        shownAt = Date()
    }

    /// The grammar point behind the current exercise, for the light-bulb button.
    var currentPoint: GrammarPoint? {
        guard let id = current?.points?.first else { return nil }
        return points[id]
    }

    /// Words of the coming exercise you have never met: each gets a card first.
    var pendingWords: [Word] {
        guard !skipWordCards, pendingTeach == nil, let exercise = current, !isShowingFeedback else { return [] }
        return words(for: exercise).filter { !knownWords.contains($0.lemma) && !seenNow.contains($0.lemma) }
    }

    func dismissWords() {
        seenNow.formUnion(pendingWords.map(\.lemma))
        shownAt = Date()
    }

    func finishReminder() {
        showsReminder = false
        shownAt = Date()
    }

    /// You looked up the words of this sentence.
    func countHint() { usedHint = true }

    func words(for exercise: Exercise) -> [Word] {
        if let pairs = exercise.pairs {
            return pairs.compactMap { pair in pair.first.flatMap { vocabulary.entry($0) } }
        }
        return vocabulary.words(of: exercise)
    }

    // MARK: - Answers

    /// Shows the answer and counts the item as missed, so it comes back at the end.
    func giveUp(solution: String?) {
        guard let exercise = current else { return }
        submit(correct: false, solution: solution, typed: nil, lines: exercise.explain.map { [$0] } ?? [], gaveUp: true)
    }

    /// Records an answer and shows feedback. Missed items come back once at the end.
    /// `picked` is the option you chose and `result` the check of a whole sentence, for the error log.
    func submit(correct: Bool, solution: String? = nil, typed: String? = nil, lines: [String] = [],
                picked: String? = nil, result: CheckResult? = nil, gaveUp: Bool = false) {
        guard let exercise = current, !isShowingFeedback else { return }
        seenNow.formUnion(words(for: exercise).map(\.lemma))
        let firstTry = !missed.contains(exercise.id)
        if firstTry && !rightFirstTime.contains(exercise.id) {
            // Cap the time, so a phone left on the table doesn't count as thinking.
            var attempt = Attempt(exercise: exercise, right: correct, seconds: min(300, Int(Date().timeIntervalSince(shownAt))),
                                  hint: usedHint)
            if correct {
                attempt.findings = analyzer.slips(in: result)
                attempt.tested = analyzer.tested(exercise)
            } else {
                attempt.findings = analyzer.findings(for: exercise, typed: picked ?? typed, result: result, gaveUp: gaveUp,
                                                     known: knownPoints.union(introducedNow))
            }
            attempts.append(attempt)
        }
        lastAnswer = gaveUp ? nil : picked ?? typed
        comboBefore = combo
        if correct {
            combo += 1
            bestCombo = max(bestCombo, combo)
            xp += combo >= 5 ? 2 : 1
            if firstTry {
                firstTryCorrect += 1
                rightFirstTime.insert(exercise.id)
            }
            if [3, 5, 10, 15, 20, 30].contains(combo) {
                comboBanner = combo
                SoundFX.shared.play(.combo)
                Haptics.success()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { Haptics.heavy() }
            } else {
                SoundFX.shared.play(.correct)
                Haptics.success()
            }
        } else {
            combo = 0
            if firstTry {
                missed.insert(exercise.id)
                queue.append(exercise)
                if let answer = solution ?? exercise.acceptedAnswers.first {
                    let question = exercise.en ?? sentence(for: exercise)?.en ?? exercise.prompt ?? ""
                    missedItems.append(MissedItem(id: exercise.id, question: question, answer: answer))
                }
            }
            SoundFX.shared.play(.wrong)
            Haptics.error()
        }
        let title = correct ? Theme.praise(combo: combo) : "Not quite"
        let shown = solution.map { highlight($0, against: typed) }
        phase = .feedback(Feedback(correct: correct, title: title, solution: shown, lines: lines))
    }

    // MARK: - Flags

    private var wasRight: Bool { if case let .feedback(feedback) = phase { return feedback.correct }; return true }
    /// You gave an answer and it was turned down.
    var canContest: Bool { !wasRight && lastAnswer != nil }
    var isCurrentFlagged: Bool { current.map { flagged.contains($0.id) } ?? false }

    /// Takes the current item out of this lesson's results: a doubtful item is no evidence against you.
    func flagCurrent(_ reason: ItemFlag.Reason, note: String) -> ItemFlag? {
        guard let exercise = current, !flagged.contains(exercise.id) else { return nil }
        let flag = ItemFlag(exercise: exercise, sentence: sentence(for: exercise), reason: reason, note: note,
                            typed: lastAnswer, date: .now, version: SettingsView.version)
        flagged.insert(exercise.id)
        // A doubtful sentence takes all its items with it, a rejected answer only this one.
        func doubtful(_ item: Exercise) -> Bool {
            item.id == exercise.id || (reason != .answer && item.sentence != nil && item.sentence == exercise.sentence)
        }
        let out = Set(queue.filter(doubtful).map(\.id))
        attempts.removeAll { doubtful($0.exercise) }
        firstTryCorrect -= rightFirstTime.intersection(out).count
        rightFirstTime.subtract(out)
        missed.subtract(out)
        missedItems.removeAll { out.contains($0.id) }
        queue = Array(queue[...index]) + queue[(index + 1)...].filter { !doubtful($0) }
        if !wasRight { combo = comboBefore }
        return flag
    }

    /// Counts a sentence said out loud, for the speaking quest.
    func countSpoken() { spoken += 1 }

    /// Moves on without scoring, e.g. when you can't speak right now.
    func skip() {
        if let exercise = current { seenNow.formUnion(words(for: exercise).map(\.lemma)) }
        index += 1
        shownAt = Date()
        usedHint = false
        phase = index >= queue.count ? .finished : .answering
    }

    /// "Can't listen now" / "Can't speak now": skips this item and every later one of those kinds.
    func skipAll(_ kinds: Set<ExerciseKind>) {
        guard index < queue.count else { return }
        let later = queue[(index + 1)...].filter { !($0.type.map(kinds.contains) ?? false) }
        queue = Array(queue[...index]) + later
        skip()
    }

    func next() {
        index += 1
        shownAt = Date()
        usedHint = false
        phase = index >= queue.count ? .finished : .answering
    }

    var summary: LessonSummary {
        var summary = LessonSummary(chapterID: plan.chapterID, step: plan.step, xp: xp + perfectBonus,
                      results: Blame.results(attempts),
                      seen: seenNow, introduced: introducedNow, bestCombo: bestCombo, accuracy: accuracy,
                      isReview: plan.kind != .lesson, spoken: spoken, missed: missed, correct: rightFirstTime,
                      perfect: isPerfect, chapterSteps: plan.chapterSteps)
        summary.attempts = attempts
        return summary
    }

    /// Feedback for a typed or built answer.
    func feedback(for result: CheckResult, exercise: Exercise) -> (solution: String?, lines: [String]) {
        if result.accepted {
            let notes = result.flags.map { flag -> String in
                switch flag {
                case let .missingDiacritics(_, expected): return "Watch the letters with hooks: \(expected)"
                case let .cSwap(_, expected): return "č and ć are different letters: \(expected)"
                case let .typo(_, expected): return "Small typo: \(expected)"
                case let .wordOrder(expected): return "Correct! The usual order is: \(expected)"
                }
            }
            return (notes.isEmpty ? nil : result.closestAnswer, notes)
        }
        var lines = result.diagnoses.map(\.message)
        if result.wordOrderOnly {
            lines.append("Right words, wrong order. Little words like se and je go second.")
        }
        if let explain = exercise.explain { lines.append(explain) }
        return (result.closestAnswer, lines)
    }

    /// The solution with the words you didn't have in bold, underlined.
    private func highlight(_ solution: String, against typed: String?) -> AttributedString {
        guard let typed else { return AttributedString(solution) }
        let have = Set(Normalizer.foldedTokens(typed))
        var out = AttributedString()
        let parts = solution.split(separator: " ", omittingEmptySubsequences: false)
        for (i, part) in parts.enumerated() {
            var piece = AttributedString(String(part))
            let token = Normalizer.folded(String(part)).trimmingCharacters(in: .punctuationCharacters)
            if !token.isEmpty && !have.contains(token) {
                piece[AttributeScopes.SwiftUIAttributes.UnderlineStyleAttribute.self] = .single
                piece.inlinePresentationIntent = .stronglyEmphasized
            }
            out += piece
            if i < parts.count - 1 { out += AttributedString(" ") }
        }
        return out
    }
}
