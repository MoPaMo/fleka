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
    /// Grammar point -> how many of its bites you've been shown in this lesson.
    @Published private(set) var shownBites: [String: Int] = [:]
    /// Lines of the story on screen, for a story step.
    @Published private(set) var storyLine = 0
    private(set) var spoken = 0
    @Published private(set) var missedItems: [MissedItem] = []
    private var missed: Set<String> = []
    private var rightFirstTime: Set<String> = []
    /// Items that came in after a mistake, and the item you got wrong.
    private var similar: [String: String] = [:]
    /// How far the bar got: a mistake adds items, but it never goes back.
    private var furthest = 0.0
    private var attempts: [Attempt] = []
    private let analyzer: ErrorAnalyzer
    private var shownAt = Date()
    private var usedHint = false
    private var openedRule = false
    /// Words you tapped, and the sentence each was in.
    private var lookups: [String: String] = [:]
    /// Sentences practised here, and those whose note you've read.
    private var practised: Set<String> = []
    private var noted: Set<String> = []
    /// The rule and your last errors, shown before weak-spot practice.
    @Published private(set) var showsReminder = false
    let total: Int
    /// Your last answer, for the flag report, and the items flagged in this lesson.
    private(set) var lastAnswer: String?
    /// You said you didn't know, rather than getting it wrong.
    private var gaveUp = false
    private var comboBefore = 0
    @Published private(set) var flagged: Set<String> = []
    /// Items whose explanation you've reported, and what Gemini has explained so far.
    @Published private(set) var reported: Set<String> = []
    private var explanations: [Mistake: Explanation] = [:]
    let startedAt = Date()

    init(plan: LessonPlan, vocabulary: Vocabulary, progress: CourseProgress) {
        self.plan = plan
        self.vocabulary = vocabulary
        knownWords = progress.seenWords
        // CI screenshots: -noTip lands straight on an exercise, -noGrammar on the word cards.
        let arguments = ProcessInfo.processInfo.arguments
        let skipTeaching = arguments.contains("-noTip") || arguments.contains("-noGrammar")
        skipWordCards = arguments.contains("-noTip")
        let allPoints = plan.chapters.flatMap(\.cardPoints)
        var known = skipTeaching ? Set(allPoints.map(\.id)) : progress.introducedPoints
        // CI screenshots: -knowEarlier treats the chapter's earlier points as taught, so the step's own cards show.
        if arguments.contains("-knowEarlier"), let step = plan.step, let chapter = plan.chapter {
            let steps = LessonPlanner.steps(for: chapter)
            if step < steps.count, case let .learn(point) = steps[step] {
                known.formUnion(allPoints.map(\.id).filter { $0 != point.id })
            }
        }
        knownPoints = known
        var pointLookup: [String: GrammarPoint] = [:]
        for point in allPoints { pointLookup[point.id] = point }
        points = pointLookup
        lexicon = FormLexicon(chapters: plan.chapters)
        analyzer = ErrorAnalyzer(lexicon: lexicon, vocabulary: vocabulary)
        var lookup: [String: Sentence] = [:]
        for sentence in plan.chapters.flatMap(\.allSentences) { lookup[sentence.id] = sentence }
        sentences = lookup
        var playable = plan.exercises.filter { $0.type != nil }
        // CI screenshots: -jumpTo <kind> starts with the first exercise of that kind.
        if let flag = arguments.firstIndex(of: "-jumpTo"), flag + 1 < arguments.count,
           let found = playable.firstIndex(where: { $0.kind == arguments[flag + 1] }) {
            playable.insert(playable.remove(at: found), at: 0)
        }
        // CI screenshots: -teachFirst leaves out the warm-up, so the step's own cards come first.
        if arguments.contains("-teachFirst"), let id = plan.learnedPoint?.id {
            playable = Array(playable.drop { $0.points?.first != id })
        }
        // CI screenshots: -secondBite starts with the cards of a point's second bite.
        if arguments.contains("-secondBite"), let point = plan.learnedPoint?.id,
           let found = playable.firstIndex(where: { $0.part == 2 && $0.points?.first == point }) {
            playable.insert(playable.remove(at: found), at: 0)
            shownBites = [point: 1]
        }
        // Now and then, "find the mistake" shows a sentence without one. Not in screenshots.
        if !arguments.contains("-jumpTo") {
            playable = playable.map { $0.type == .spot && Int.random(in: 0..<4) == 0 ? $0.withoutMistake : $0 }
        }
        queue = playable
        total = plan.story?.questions ?? playable.count
        if playable.isEmpty && plan.story == nil && plan.tasks == nil { phase = .finished }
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
            // The result of a review or a test needs answers; -failTest gets a third of them wrong.
            if plan.reviewed != nil || isTest {
                let gap = arguments.contains("-failTest") ? 3 : 8
                attempts = queue.enumerated().map { Attempt(exercise: $1, right: $0 % gap != 1) }
                missed = Set(attempts.filter { !$0.right }.map(\.exercise.id))
                firstTryCorrect = total - missed.count
            }
            phase = .finished
        } else if arguments.contains("-showFeedback"), let exercise = current {
            var solution = exercise.acceptedAnswers.first
            if let answer = exercise.answer, let prompt = exercise.prompt, prompt.contains(Blank.marker) {
                solution = Blank.fill(prompt, with: answer).sentence
            }
            submit(correct: false, solution: solution, typed: "Sestra jede jabuka.",
                   lines: exercise.explain.map { [$0] } ?? [])
        } else if arguments.contains("-wrongForm"), let exercise = current, let answer = exercise.acceptedAnswers.first {
            let typed = answer.replacingOccurrences(of: "u.", with: "a.")
            let result = AnswerChecker.check(typed, accepted: exercise.acceptedAnswers, lexicon: lexicon)
            let shown = feedback(for: result, exercise: exercise)
            submit(correct: false, solution: shown.solution, typed: typed, lines: shown.lines, result: result)
        } else if arguments.contains("-showCorrect"), current != nil {
            submit(correct: true, solution: nil, typed: "", lines: [])
        }
    }

    var current: Exercise? { index < queue.count ? queue[index] : nil }

    /// Who says the sentence of an exercise.
    func speaker(for exercise: Exercise) -> Cast { sentence(for: exercise).map(Cast.speaker) ?? Cast.pick(exercise.id) }

    /// The speaker's face: waiting for your answer, pleased when it's right, sorry when it's wrong.
    var castMood: CastMood {
        if case let .feedback(feedback) = phase { return feedback.correct ? .happy : .sad }
        return .waiting
    }
    var isShowingFeedback: Bool { if case .feedback = phase { return true }; return false }
    var progress: Double {
        if let story = plan.story { return Double(storyLine) / Double(max(1, story.steps)) }
        if plan.tasks != nil { return Double(written) / Double(ownAnswers) }
        return queue.isEmpty ? 1 : max(furthest, Double(index) / Double(queue.count))
    }
    /// Why this item is here, if a mistake brought it.
    var comeback: Comeback? {
        guard let exercise = current else { return nil }
        if queue[..<index].contains(where: { $0.id == exercise.id }) { return .again }
        return similar[exercise.id] == nil ? nil : .similar
    }
    /// Out of the items you answered; skipped and flagged ones don't count.
    var accuracy: Double {
        let answered = firstTryCorrect + missed.count
        return answered == 0 ? 1 : Double(firstTryCorrect) / Double(answered)
    }
    var isPerfect: Bool { missed.isEmpty && firstTryCorrect > 0 }
    /// Answers of your own so far, in "Your turn".
    @Published private(set) var written = 0
    /// How many make a chat in this chapter.
    var ownAnswers: Int { Chat.answers(chapter: plan.chapter?.number ?? 1) }

    /// A test to jump ahead: no cards, no hints, nothing comes back, and every mistake costs a heart.
    var isTest: Bool { plan.jump != nil }
    var hearts: Int? { plan.jump.map { max(0, $0.hearts - missed.count) } }
    var testPassed: Bool { (hearts ?? 0) > 0 && index >= queue.count }
    private var isOver: Bool { index >= queue.count || hearts == 0 }

    /// The rules this session asked for, by how they went.
    var ruleResults: (solid: [GrammarPoint], shaky: [GrammarPoint]) {
        var solid: [GrammarPoint] = []
        var shaky: [GrammarPoint] = []
        for attempt in attempts {
            guard let id = attempt.exercise.points?.first, let point = points[id], !solid.contains(point), !shaky.contains(point) else { continue }
            let missedOnce = attempts.contains { !$0.right && $0.exercise.points?.first == id }
            if missedOnce { shaky.append(point) } else { solid.append(point) }
        }
        return (solid, shaky)
    }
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

    /// Cards to show before the current exercise: the next bite of a point you haven't been taught yet.
    struct Teaching: Equatable {
        let point: GrammarPoint
        let cards: [TeachCard]
        /// The bite these cards end with.
        let bite: Int
    }

    var pendingTeach: Teaching? {
        guard let exercise = current, !isShowingFeedback, !isTest else { return nil }
        return cards(before: exercise)
    }

    private func cards(before exercise: Exercise) -> Teaching? {
        for (position, id) in (exercise.points ?? []).enumerated() where !knownPoints.contains(id) {
            guard let point = points[id] else { continue }
            let needed = position == 0 ? min(exercise.part, point.bites) : point.bites
            let shown = shownBites[id] ?? 0
            let cards = point.cards(after: shown, upTo: needed)
            if shown < needed && !cards.isEmpty { return Teaching(point: point, cards: cards, bite: needed) }
        }
        return nil
    }

    func finishTeaching() {
        if let teaching = pendingTeach { shownBites[teaching.point.id] = teaching.bite }
        shownAt = Date()
    }

    /// Points whose cards you've seen to the end; a finished learn step counts, even if its last items were left out.
    private var introducedNow: Set<String> {
        var out = Set(shownBites.filter { id, bite in bite >= (points[id]?.bites ?? 1) }.keys)
        if phase == .finished, let point = plan.learnedPoint { out.insert(point.id) }
        return out
    }

    /// The grammar point behind the current exercise, for the light-bulb button.
    var currentPoint: GrammarPoint? {
        guard let id = current?.points?.first else { return nil }
        return points[id]
    }

    /// Words of the coming exercise you have never met: each gets a card first.
    var pendingWords: [Word] {
        guard !skipWordCards, !isTest, pendingTeach == nil, let exercise = current, !isShowingFeedback else { return [] }
        return newWords(in: exercise)
    }

    private func newWords(in exercise: Exercise) -> [Word] {
        words(for: exercise).filter { !$0.isName && !knownWords.contains($0.lemma) && !seenNow.contains($0.lemma) }
    }

    func dismissWords() {
        seenNow.formUnion(pendingWords.map(\.lemma))
        shownAt = Date()
    }

    func finishReminder() {
        showsReminder = false
        shownAt = Date()
    }

    /// You tapped a word to see what it means: noted for the word list, and as help with this question.
    func lookUp(_ words: [Word]) {
        if !isShowingFeedback { usedHint = true }
        for word in words where !word.isName { lookups[word.lemma] = current?.sentence ?? "" }
    }

    /// You opened the rule while the question was still open: a right answer now doesn't show that you remembered it.
    func openRule() {
        if !isShowingFeedback { openedRule = true }
    }

    /// The words you may tap, or nil for all of them. A test is about the rules, so it only explains words you had never met.
    func tappable(in exercise: Exercise) -> Set<String>? {
        isTest ? Set(words(for: exercise).map(\.lemma).filter { !knownWords.contains($0) }) : nil
    }

    func words(for exercise: Exercise) -> [Word] {
        if let pairs = exercise.pairs {
            return pairs.compactMap { pair in pair.first.flatMap { vocabulary.entry($0) } }
        }
        return vocabulary.words(of: exercise)
    }

    // MARK: - Answers

    /// Shows the answer and counts the item as missed, so it comes back.
    func giveUp(solution: String?, line: String? = nil) {
        guard let exercise = current else { return }
        submit(correct: false, solution: solution, typed: nil, lines: [line, exercise.explain].compactMap { $0 }, gaveUp: true)
    }

    /// Records an answer and shows feedback. A missed item brings a similar one, and comes back once itself (`Comeback`).
    /// `picked` is the option you chose and `result` the check of a whole sentence, for the error log.
    func submit(correct: Bool, solution: String? = nil, typed: String? = nil, lines: [String] = [],
                picked: String? = nil, result: CheckResult? = nil, gaveUp: Bool = false) {
        guard let exercise = current, !isShowingFeedback else { return }
        seenNow.formUnion(words(for: exercise).map(\.lemma))
        if let sentence = exercise.sentence { practised.insert(sentence) }
        let firstTry = !missed.contains(exercise.id)
        // Right after the explanation, a right answer shows that you've read it, not that you know the rule. A wrong one counts.
        let isProof = similar[exercise.id] == nil || !correct
        if firstTry && !rightFirstTime.contains(exercise.id) {
            // Cap the time, so a phone left on the table doesn't count as thinking.
            var attempt = Attempt(exercise: exercise, right: correct, seconds: min(300, Int(Date().timeIntervalSince(shownAt))),
                                  hint: usedHint)
            attempt.openedRule = openedRule
            if correct {
                attempt.findings = analyzer.slips(in: result)
                attempt.tested = analyzer.tested(exercise)
            } else {
                attempt.findings = analyzer.findings(for: exercise, typed: picked ?? typed, result: result, gaveUp: gaveUp,
                                                     known: knownPoints.union(shownBites.keys))
            }
            if isProof { attempts.append(attempt) }
            if !correct && !isTest { bringBack(after: attempt) }
        }
        lastAnswer = gaveUp ? nil : picked ?? typed
        self.gaveUp = gaveUp
        comboBefore = combo
        if correct {
            combo += 1
            bestCombo = max(bestCombo, combo)
            xp += combo >= 5 ? 2 : 1
            if firstTry && isProof {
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
                if let answer = solution ?? exercise.acceptedAnswers.first {
                    // After "what does it mean", the answer is the English.
                    let asked = exercise.type == .meaning || exercise.type == .heard ? exercise.prompt : exercise.en
                    let question = asked ?? sentence(for: exercise)?.en ?? exercise.prompt ?? ""
                    missedItems.append(MissedItem(id: exercise.id, question: question, answer: answer))
                }
            }
            SoundFX.shared.play(.wrong)
            Haptics.error()
        }
        let title = correct ? Theme.praise(combo: combo) : "Not quite"
        let shown = solution.map { highlight($0, against: typed) }
        var lines = lines
        // A remark about the sentence itself: once, and again under every wrong answer to it.
        if let note = exercise.note, noted.insert(exercise.sentence ?? exercise.id).inserted || !correct { lines.append(note) }
        phase = .feedback(Feedback(correct: correct, title: title, solution: shown, lines: lines))
    }

    /// After a mistake: something like it next, then this one again before the lesson gets harder.
    private func bringBack(after attempt: Attempt) {
        var item: Exercise?
        // One is enough: a mistake in the similar item only brings back that item.
        if similar[attempt.exercise.id] == nil && similar.count < Comeback.maxSimilar {
            var generator = SystemRandomNumberGenerator()
            item = Comeback.item(like: attempt, in: plan.chapters.flatMap(\.exercises), queue: queue, index: index,
                                 learning: plan.learnedPoint?.id, vocabulary: vocabulary, using: &generator) {
                cards(before: $0) == nil && newWords(in: $0).isEmpty
                    && ($0.type != .pickSentence || vocabulary.canPick($0.sentence, known: knownWords.union(seenNow)))
            }
        }
        if let found = item {
            similar[found.id] = attempt.exercise.id
            if found.type == .spot && Int.random(in: 0..<4) == 0 { item = found.withoutMistake }
        }
        queue = Comeback.requeue(queue, missedAt: index, similar: item)
    }

    // MARK: - Stories

    /// Shows the next line, or ends the story.
    func nextStoryLine() {
        guard let story = plan.story else { return }
        if storyLine < story.lines.count {
            let line = story.lines[storyLine]
            seenNow.formUnion(vocabulary.lemmas(in: line.hr, senses: line.senses))
        }
        storyLine += 1
        if storyLine >= story.steps {
            xp += 5
            phase = .finished
        }
    }

    /// Books the answer to something you did in the story; only the first answer counts.
    func answerStory(_ id: String, right: Bool) {
        guard !rightFirstTime.contains(id), !missed.contains(id) else { return }
        if right {
            combo += 1
            bestCombo = max(bestCombo, combo)
            xp += 2
            firstTryCorrect += 1
            rightFirstTime.insert(id)
            SoundFX.shared.play(.correct)
            Haptics.success()
        } else {
            combo = 0
            missed.insert(id)
            SoundFX.shared.play(.wrong)
            Haptics.error()
        }
    }

    // MARK: - Your turn

    /// Books an answer of your own.
    func addOwnAnswer(xp earned: Int, spoken said: Bool) {
        written += 1
        xp += earned
        if said { spoken += 1 }
    }

    func finishYourTurn() { phase = .finished }

    // MARK: - Flags

    private var wasRight: Bool { if case let .feedback(feedback) = phase { return feedback.correct }; return true }
    /// You gave an answer and it was turned down.
    var canContest: Bool { !wasRight && lastAnswer != nil }
    var isCurrentFlagged: Bool { current.map { flagged.contains($0.id) } ?? false }

    /// Takes the current item out of this lesson's results: a doubtful item is no evidence against you.
    func flagCurrent(_ reason: ItemFlag.Reason, note: String) -> ItemFlag? {
        guard let exercise = current, !flagged.contains(exercise.id) else { return nil }
        // The item as the course has it: a find-the-mistake sentence may have come without its mistake.
        let original = plan.exercises.first { $0.id == exercise.id } ?? exercise
        let flag = ItemFlag(exercise: original, sentence: sentence(for: exercise), reason: reason, note: note,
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
        queue = Array(queue[...index]) + queue[(index + 1)...].filter { !doubtful($0) && similar[$0.id] != exercise.id }
        if !wasRight { combo = comboBefore }
        return flag
    }

    // MARK: - Explanations

    var isCurrentReported: Bool { current.map { reported.contains($0.id) } ?? false }

    /// What Fleka says about the answer on screen, right or wrong.
    var shownExplanation: String {
        if case let .feedback(feedback) = phase { return feedback.lines.joined(separator: " ") }
        return ""
    }

    /// Notes a wrong explanation. The item and your answer to it stay as they are.
    func report(_ explanation: String, by author: ItemFlag.Author, note: String) -> ItemFlag? {
        guard let exercise = current else { return nil }
        reported.insert(exercise.id)
        return ItemFlag(exercise: plan.exercises.first { $0.id == exercise.id } ?? exercise, sentence: sentence(for: exercise),
                        reason: .explanation, note: note, typed: lastAnswer, date: .now, version: SettingsView.version,
                        explanation: explanation, author: author)
    }

    /// The chapter an item comes from.
    private func home(of exercise: Exercise) -> Chapter? { plan.chapters.first { exercise.id.hasPrefix($0.id + ".") } }

    /// The wrong answer on screen, if there is something to explain about it.
    var mistake: Mistake? {
        guard case let .feedback(feedback) = phase, !feedback.correct, let exercise = current else { return nil }
        return Mistake(exercise: exercise, sentence: sentence(for: exercise), answer: lastAnswer ?? (gaveUp ? nil : "(that nothing is wrong)"),
                       point: exercise.points?.first.flatMap { points[$0] }, notes: feedback.lines,
                       chapter: plan.chapter?.number ?? home(of: exercise)?.number ?? 1)
    }

    func explanation(for mistake: Mistake) -> Explanation? { explanations[mistake] }
    func keep(_ explanation: Explanation, for mistake: Mistake) { explanations[mistake] = explanation }

    /// Two more sentences of the course with the rule on screen, made of words you've met.
    var sameRule: [Sentence] {
        guard let exercise = current, let point = exercise.points?.first, let chapter = home(of: exercise) else { return [] }
        let met = knownWords.union(seenNow)
        // The next item is mostly on this rule: its answer stays out.
        let next = index + 1 < queue.count ? queue[index + 1].sentence : nil
        let others = chapter.exercises.filter {
            $0.type == .translate && $0.points?.first == point && $0.sentence != exercise.sentence && $0.sentence != next
                && vocabulary.lemmas(of: $0).allSatisfy(met.contains)
        }
        // From the same part of the lesson first.
        return (others.filter { $0.part == exercise.part } + others.filter { $0.part != exercise.part })
            .prefix(2).compactMap { chapter.sentence($0.sentence) }
    }

    /// Counts a sentence said out loud, for the speaking quest.
    func countSpoken() { spoken += 1 }

    /// Moves on without scoring, e.g. when you can't speak right now.
    func skip() {
        if let exercise = current { seenNow.formUnion(words(for: exercise).map(\.lemma)) }
        next()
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
        furthest = progress
        shownAt = Date()
        usedHint = false
        openedRule = false
        phase = isOver ? .finished : .answering
    }

    var summary: LessonSummary {
        // Questions in a story are about the story: nothing to repeat in the mistakes review.
        let isStory = plan.story != nil
        // A failed test says nothing about grammar you haven't been taught.
        let failed = isTest && !testPassed
        let counted = failed ? attempts.filter { Set($0.exercise.points ?? []).isSubset(of: knownPoints) } : attempts
        let wrong = failed ? missed.intersection(counted.map(\.exercise.id)) : missed
        var summary = LessonSummary(chapterID: plan.chapterID, step: plan.step, xp: xp,
                      results: Blame.results(counted),
                      seen: failed ? [] : seenNow, introduced: introducedNow, bestCombo: bestCombo, accuracy: accuracy,
                      isReview: (plan.kind != .lesson && plan.tasks == nil) || plan.reviewed != nil, spoken: spoken, missed: isStory ? [] : wrong, correct: isStory ? [] : rightFirstTime,
                      perfect: isPerfect, chapterSteps: plan.chapterSteps)
        summary.attempts = counted
        summary.sentences = practised
        summary.lookups = lookups
        summary.repeatsDue = plan.kind == .review || plan.reviewed != nil
        summary.written = written
        return summary
    }

    /// Words met here for the first time, for the finish page.
    var learnedWords: [Word] {
        newWords.compactMap { lemma in plan.chapters.lazy.flatMap { $0.words ?? [] }.first { $0.lemma == lemma && !$0.isName } }
            .sorted { $0.lemma < $1.lemma }
    }

    /// Feedback for a typed or built answer.
    func feedback(for result: CheckResult, exercise: Exercise) -> (solution: String?, lines: [String]) {
        if result.accepted {
            var notes = result.flags.map { flag -> String in
                switch flag {
                case let .missingDiacritics(_, expected): return "Watch the letters with hooks: \(expected)"
                case let .cSwap(_, expected): return "č and ć are different letters: \(expected)"
                case let .typo(_, expected): return "Small typo: \(expected)"
                case let .wordOrder(expected):
                    return exercise.mode == .listen ? "Right words! You heard: \(expected)" : "Correct! The usual order is: \(expected)"
                }
            }
            let solution = notes.isEmpty ? nil : result.closestAnswer
            // Right, but not the sentence this item is about: worth seeing too.
            if let taught = exercise.acceptedAnswers.first, Normalizer.folded(taught) != Normalizer.folded(result.closestAnswer) {
                notes.append("You can also say: **\(taught)**")
            }
            return (solution, notes)
        }
        var lines = result.remarks
        if let hint = result.orderHint { lines.append(hint) }
        // A made-up form from another lesson, Pisam for Pišem: that lesson's rule says why.
        let other = result.edits.compactMap { $0.typed.flatMap(lexicon.point(warningOf:)) }.first { !(exercise.points ?? []).contains($0) }
        if let why = other.flatMap({ points[$0]?.rule }) ?? exercise.explain { lines.append(why) }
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
