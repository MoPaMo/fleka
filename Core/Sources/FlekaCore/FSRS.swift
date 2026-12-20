import Foundation

/// How well a grammar point was recalled in a review.
public enum Rating: Int, Codable, Sendable, CaseIterable {
    case again = 1, hard, good, easy

    /// Maps the accuracy of a set of exercises on one grammar point to a rating.
    public init(accuracy: Double) {
        switch accuracy {
        case ..<0.6: self = .again
        case ..<0.8: self = .hard
        case ..<0.95: self = .good
        default: self = .easy
        }
    }
}

public struct MemoryState: Codable, Sendable, Equatable {
    public var stability: Double   // days until recall probability falls to 90 %
    public var difficulty: Double  // 1 (easy) ... 10 (hard)
    public var lastReview: Date
    public var due: Date
    public var reps: Int
    public var lapses: Int

    public init(stability: Double, difficulty: Double, lastReview: Date, due: Date, reps: Int, lapses: Int) {
        self.stability = stability
        self.difficulty = difficulty
        self.lastReview = lastReview
        self.due = due
        self.reps = reps
        self.lapses = lapses
    }
}

/// FSRS-6, the scheduler Anki uses, applied to grammar points instead of flashcards.
public struct FSRS: Sendable {
    public static let defaultWeights: [Double] = [
        0.212, 1.2931, 2.3065, 8.2956, 6.4133, 0.8334, 3.0194, 0.001, 1.8722, 0.1666, 0.796,
        1.4835, 0.0614, 0.2629, 1.6483, 0.6014, 1.8729, 0.5425, 0.0912, 0.0658, 0.1542,
    ]

    public let w: [Double]
    public let desiredRetention: Double
    public let maximumInterval: Double

    public init(weights: [Double] = FSRS.defaultWeights, desiredRetention: Double = 0.9, maximumInterval: Double = 365) {
        precondition(weights.count == 21, "FSRS-6 needs 21 weights")
        w = weights
        self.desiredRetention = desiredRetention
        self.maximumInterval = maximumInterval
    }

    var decay: Double { -w[20] }
    var factor: Double {
        let exponent: Double = 1.0 / decay
        return pow(0.9, exponent) - 1.0
    }

    /// Probability of recall after `elapsedDays` for a memory with `stability`.
    public func retrievability(elapsedDays: Double, stability: Double) -> Double {
        let t: Double = max(elapsedDays, 0.0)
        let base: Double = 1.0 + factor * t / stability
        return pow(base, decay)
    }

    /// Days until recall probability drops to the desired retention.
    public func interval(stability: Double) -> Double {
        let exponent: Double = 1.0 / decay
        let raw: Double = stability / factor * (pow(desiredRetention, exponent) - 1.0)
        let days: Double = max(raw.rounded(), 1.0)
        return min(days, maximumInterval)
    }

    public func first(_ rating: Rating, now: Date) -> MemoryState {
        let s = max(w[rating.rawValue - 1], 0.1)
        let d = initialDifficulty(rating)
        return MemoryState(stability: s, difficulty: d, lastReview: now,
                           due: now.addingTimeInterval(interval(stability: s) * 86_400),
                           reps: 1, lapses: rating == .again ? 1 : 0)
    }

    public func next(_ state: MemoryState, _ rating: Rating, now: Date) -> MemoryState {
        let elapsed: Double = now.timeIntervalSince(state.lastReview) / 86_400.0
        let g = Double(rating.rawValue)
        let s: Double
        if elapsed < 1 {
            let sameDay: Double = exp(w[17] * (g - 3.0 + w[18]))
            var growth: Double = sameDay * pow(state.stability, -w[19])
            if rating.rawValue >= 3 { growth = max(growth, 1.0) }
            s = state.stability * growth
        } else {
            let r = retrievability(elapsedDays: elapsed, stability: state.stability)
            s = rating == .again
                ? forgetStability(d: state.difficulty, s: state.stability, r: r)
                : recallStability(d: state.difficulty, s: state.stability, r: r, rating: rating)
        }
        let d = nextDifficulty(state.difficulty, rating)
        let stability = max(s, 0.1)
        return MemoryState(stability: stability, difficulty: d, lastReview: now,
                           due: now.addingTimeInterval(interval(stability: stability) * 86_400),
                           reps: state.reps + 1, lapses: state.lapses + (rating == .again ? 1 : 0))
    }

    // MARK: - Formulas

    func initialDifficulty(_ rating: Rating) -> Double {
        let grade = Double(rating.rawValue)
        let raw: Double = w[4] - exp(w[5] * (grade - 1.0)) + 1.0
        return clampD(raw)
    }

    func nextDifficulty(_ d: Double, _ rating: Rating) -> Double {
        let grade = Double(rating.rawValue)
        let delta: Double = -w[6] * (grade - 3.0)
        let damped: Double = d + delta * (10.0 - d) / 9.0
        let target: Double = initialDifficulty(.easy)
        let reverted: Double = w[7] * target + (1.0 - w[7]) * damped
        return clampD(reverted)
    }

    func recallStability(d: Double, s: Double, r: Double, rating: Rating) -> Double {
        let hardPenalty: Double = rating == .hard ? w[15] : 1.0
        let easyBonus: Double = rating == .easy ? w[16] : 1.0
        let base: Double = exp(w[8])
        let difficultyFactor: Double = 11.0 - d
        let stabilityFactor: Double = pow(s, -w[9])
        let retrievabilityFactor: Double = exp(w[10] * (1.0 - r)) - 1.0
        let growth: Double = base * difficultyFactor * stabilityFactor * retrievabilityFactor * hardPenalty * easyBonus
        return s * (growth + 1.0)
    }

    func forgetStability(d: Double, s: Double, r: Double) -> Double {
        let difficultyFactor: Double = pow(d, -w[12])
        let stabilityFactor: Double = pow(s + 1.0, w[13]) - 1.0
        let retrievabilityFactor: Double = exp(w[14] * (1.0 - r))
        let longTerm: Double = w[11] * difficultyFactor * stabilityFactor * retrievabilityFactor
        let ceiling: Double = s / exp(w[17] * w[18])
        return min(longTerm, ceiling)
    }

    func clampD(_ d: Double) -> Double { min(max(d, 1.0), 10.0) }
}
