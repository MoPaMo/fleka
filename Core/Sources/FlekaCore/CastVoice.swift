/// How someone sounds with Supertonic: one of its ten voices, made a little higher or deeper.
public struct CastVoice: Hashable, Sendable {
    /// F1 to F5 are women, M1 to M5 men.
    public let name: String
    /// Above 1 is higher, as if someone smaller spoke, and below 1 deeper.
    public let tone: Float
    /// Above 1 is faster. A higher voice needs a little of it: made to speak very slowly, the model says things twice.
    public let pace: Float

    init(_ name: String, tone: Float = 1, pace: Float = 1) {
        self.name = name
        self.tone = tone
        self.pace = pace
    }

    /// For what nobody on screen says: the narrator's lines, single words, the tips.
    public static let narrator = CastVoice("F3", tone: 1.05)

    /// Measured so that people in the same story are easy to tell apart, in timbre or in pitch, and Maja sounds like a child.
    /// By image name, because the second half has yet to move in.
    static let cast: [String: CastVoice] = [
        "CastAna": CastVoice("F4"),
        "CastIvan": CastVoice("M2", tone: 0.94, pace: 0.95),
        "CastBaka": CastVoice("F5", tone: 0.95),
        "Fleka": CastVoice("M4", tone: 1.2, pace: 1.06),
        "CastGoran": CastVoice("M5", tone: 1.12),
        "CastIvana": CastVoice("F2", tone: 1.15, pace: 1.05),
        "CastLuka": CastVoice("M1", tone: 1.12),

        "CastMarko": CastVoice("M3", tone: 1.12),
        "CastPetra": CastVoice("F1", tone: 1.05),
        "CastDjed": CastVoice("M1", tone: 0.94, pace: 0.88),
        "CastMaja": CastVoice("F4", tone: 1.3, pace: 1.15),
        "CastMama": CastVoice("F2", tone: 0.95, pace: 0.95),
        "CastTata": CastVoice("M3", tone: 0.94, pace: 0.92),
        "CastJosip": CastVoice("M4", tone: 0.94),
        "CastNika": CastVoice("F4", tone: 1.1),
    ]
}

extension Cast {
    public var voice: CastVoice { CastVoice.cast[rawValue] ?? .narrator }
}
