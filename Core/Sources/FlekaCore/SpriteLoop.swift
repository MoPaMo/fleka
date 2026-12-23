import Foundation

/// Drawings shown one after another, each for a while: how a character blinks, talks, fidgets and cheers.
public struct SpriteLoop: Equatable, Sendable {
    public struct Frame: Equatable, Sendable {
        /// The end of the image's name: "" at rest, "Blink", "Talk".
        public let name: String
        public let seconds: Double

        public init(_ name: String, _ seconds: Double) {
            self.name = name
            self.seconds = seconds
        }
    }

    public let once: [Frame]
    public let cycle: [Frame]
    private let onceEnds: [Double]
    private let cycleEnds: [Double]

    /// Plays `once`, then `cycle` over and over. A single drawing in `cycle` simply stays.
    public init(once: [Frame] = [], cycle: [Frame]) {
        func ends(_ frames: [Frame]) -> [Double] {
            var total = 0.0
            return frames.map { total += $0.seconds; return total }
        }
        self.once = once
        self.cycle = cycle
        onceEnds = ends(once)
        cycleEnds = ends(cycle)
    }

    /// The one drawing to show with Reduce Motion on.
    public var still: String { (once.first ?? cycle.first)?.name ?? "" }

    /// The same frames a number of times.
    public static func times(_ count: Int, _ frames: [Frame]) -> [Frame] {
        Array(repeatElement(frames, count: count).joined())
    }

    /// The drawing that shows this many seconds after the start.
    public func name(at time: Double) -> String {
        if let index = onceEnds.firstIndex(where: { time < $0 }) { return once[index].name }
        guard let last = cycle.last, let length = cycleEnds.last else { return once.last?.name ?? "" }
        guard cycle.count > 1, length > 0 else { return last.name }
        let moment = max(0, time - (onceEnds.last ?? 0)).truncatingRemainder(dividingBy: length)
        return cycleEnds.firstIndex { moment < $0 }.map { cycle[$0].name } ?? last.name
    }

    /// When the drawing changes next, in seconds after the start; nil once it never will.
    /// A change less than a millisecond away counts as made: sums of seconds are never quite exact.
    public func change(after moment: Double) -> Double? {
        let time = moment + 0.001
        if let end = onceEnds.first(where: { $0 > time }) { return end }
        guard cycle.count > 1, let length = cycleEnds.last, length > 0 else { return nil }
        let start = onceEnds.last ?? 0
        let round = start + max(0, ((time - start) / length).rounded(.down)) * length
        return cycleEnds.first { round + $0 > time }.map { round + $0 } ?? round + length + cycleEnds[0]
    }
}
