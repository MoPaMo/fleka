import Foundation

/// What a mistake adds to a lesson: right after it an item like it, on the same rule and just as hard, so you can use what you've
/// just been told. The missed one itself comes back before the lesson gets harder, once you've done something else.
public enum Comeback: Sendable {
    /// The item is like the one you got wrong.
    case similar
    /// You got this one wrong earlier in the lesson.
    case again

    /// On a bad day, a lesson shouldn't double.
    public static let maxSimilar = 4

    /// An item like the one you got wrong, in another sentence. It's about what your mistake was about: this rule, an older one
    /// or a word. Nil for speaking, where the phone may have misheard you, and for words with pictures or in pairs.
    /// `learning` is the rule this lesson teaches, and `isReady` says if you could do an item now, without a new card or a new
    /// word before it.
    public static func item(like attempt: Attempt, in pool: [Exercise], queue: [Exercise], index: Int, learning: String?,
                            vocabulary: Vocabulary, using generator: inout some RandomNumberGenerator,
                            isReady: (Exercise) -> Bool) -> Exercise? {
        let missed = attempt.exercise
        guard missed.stage < 3, let sentence = missed.sentence, let own = missed.points, !own.isEmpty else { return nil }
        let there = Set(queue.map(\.id))
        let done = Set(queue[...index].compactMap(\.sentence))
        // The next one has no new word, so its meaning would be easy to guess.
        let wanted = missed.type == .meaning ? .pickSentence : missed.type
        let later = queue[(index + 1)...]
        /// Its sentence comes up later in the lesson in no harder way, or right after this: then it would give that one away.
        func spoils(_ exercise: Exercise) -> Bool {
            later.first?.sentence == exercise.sentence || later.contains { $0.sentence == exercise.sentence && $0.bucket <= exercise.bucket }
        }
        let level = pool.filter { exercise in
            exercise.bucket == missed.bucket && exercise.type != nil && exercise.sentence != nil && exercise.sentence != sentence
                && (exercise.type == missed.type || exercise.mode != .listen) && !there.contains(exercise.id)
                && !spoils(exercise) && isReady(exercise)
        }
        func best(_ fits: (Exercise) -> Bool) -> Exercise? {
            func score(_ exercise: Exercise) -> (Int, Int, Int, Int) {
                // The lesson that teaches a rule leaves its extra sentences for later.
                (exercise.type == wanted ? 0 : 1, exercise.extra == true && exercise.points?.first == learning ? 1 : 0,
                 done.contains(exercise.sentence ?? "") ? 1 : 0, exercise.part == missed.part ? 0 : 1)
            }
            return level.filter(fits).shuffled(using: &generator).min { score($0) < score($1) }
        }
        let blamed = Blame.blamed(attempt)
        var rules = own.filter(blamed.contains) + blamed.subtracting(own).sorted()
        var words: [String] = []
        for key in attempt.findings.compactMap(\.key) {
            switch SpotKey(key) {
            case .point: break
            case let .skill(id):
                let points = Skill.with(id: id)?.points ?? []
                if Set(points).isDisjoint(with: own) { rules += points }
            case let .word(lemma): words.append(lemma)
            }
        }
        for rule in rules { if let found = best({ $0.points?.first == rule }) { return found } }
        for word in words { if let found = best({ vocabulary.lemmas(of: $0).contains(word) }) { return found } }
        return best { $0.points?.first == own[0] }
    }

    /// The rest of the lesson after a mistake at `index`: the similar item next, and the missed one at the end of its part, before
    /// you write whole sentences or speak. At least two other items come in between, if there are any left, so that you have to
    /// remember the answer.
    public static func requeue(_ queue: [Exercise], missedAt index: Int, similar: Exercise?) -> [Exercise] {
        var queue = queue
        let missed = queue[index]
        var next = index + 1
        if let similar {
            queue.insert(similar, at: next)
            next += 1
        }
        let harder = queue[next...].firstIndex { $0.phase > missed.phase } ?? queue.count
        let place = max(harder, min(next + 2, queue.count))
        /// Its own sentence right before or after would give the answer away.
        func isBeside(_ place: Int) -> Bool {
            guard let sentence = missed.sentence else { return false }
            return queue[place - 1].sentence == sentence || (place < queue.count && queue[place].sentence == sentence)
        }
        let places = Array(place...queue.count) + (next..<place).reversed()
        queue.insert(missed, at: places.first { !isBeside($0) } ?? place)
        return queue
    }
}
