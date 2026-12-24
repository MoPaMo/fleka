import CoreHaptics

/// Haptic feedback, unless switched off in Fleka's Settings.
///
/// Played with Core Haptics rather than UIKit's feedback generators: those go silent when System
/// Haptics is off in iOS Settings, and Fleka's own switch should decide. Turning off Vibration under
/// Accessibility still silences everything.
@MainActor
enum Haptics {
    private static var on: Bool { Settings.flag(Settings.haptics) }

    /// One knock: when it comes, how strong it is, and how crisp (1) or dull (0).
    private struct Knock {
        var at: TimeInterval = 0
        let intensity: Float
        let sharpness: Float
    }

    /// Turns every knock down (or up) together.
    private static let strength: Float = 0.7

    private static let supported = CHHapticEngine.capabilitiesForHardware().supportsHaptics
    private static var engine: CHHapticEngine?
    private static var running = false
    /// Goes up with every new engine, so a late message from an old one is ignored.
    private static var generation = 0

    /// The engine, started. iOS stops it in the background, after a call or when idle; then it starts again here.
    private static func startedEngine() throws -> CHHapticEngine {
        if let engine {
            if !running {
                try engine.start()
                running = true
            }
            return engine
        }
        let made = try CHHapticEngine()
        made.playsHapticsOnly = true  // stays out of the way of the voice and the microphone
        made.isAutoShutdownEnabled = true
        generation += 1
        let current = generation
        // Both handlers are called on a thread of Core Haptics' own.
        made.stoppedHandler = { @Sendable _ in
            Task { @MainActor in if generation == current { running = false } }
        }
        made.resetHandler = { @Sendable in
            Task { @MainActor in if generation == current { running = false } }
        }
        try made.start()
        engine = made
        running = true
        return made
    }

    private static func play(_ knocks: [Knock]) {
        guard on, supported else { return }
        do {
            try start(knocks)
        } catch {
            // The engine may have stopped without a word yet: once more with a new one.
            engine = nil
            running = false
            try? start(knocks)
        }
    }

    private static func start(_ knocks: [Knock]) throws {
        let events = knocks.map { knock in
            CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: knock.intensity * strength),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: knock.sharpness),
                ],
                relativeTime: knock.at
            )
        }
        let pattern = try CHHapticPattern(events: events, parameters: [])
        try startedEngine().makePlayer(with: pattern).start(atTime: CHHapticTimeImmediate)
    }

    /// Starts the engine ahead of time, e.g. when a lesson opens, so the first tap is felt at once.
    static func prepare() {
        guard on, supported else { return }
        _ = try? startedEngine()
    }

    /// A tile, an option or a card.
    static func tap() { play([Knock(intensity: 0.6, sharpness: 0.6)]) }

    /// A big button going down.
    static func press() { play([Knock(intensity: 0.7, sharpness: 0.45)]) }

    /// Switching tabs, pages or a toggle.
    static func select() { play([Knock(intensity: 0.45, sharpness: 0.8)]) }

    /// Two knocks, the second stronger.
    static func success() {
        play([Knock(intensity: 0.65, sharpness: 0.5), Knock(at: 0.13, intensity: 1, sharpness: 0.6)])
    }

    /// A quick stutter that ends on a softer knock.
    static func error() {
        play([
            Knock(intensity: 0.8, sharpness: 0.4),
            Knock(at: 0.09, intensity: 0.8, sharpness: 0.4),
            Knock(at: 0.18, intensity: 1, sharpness: 0.3),
            Knock(at: 0.3, intensity: 0.55, sharpness: 0.3),
        ])
    }

    static func heavy() { play([Knock(intensity: 1, sharpness: 0.3)]) }

    /// A finished lesson, a new stamp, a level: a knock, then a success buzz.
    static func celebrate() {
        play([
            Knock(intensity: 1, sharpness: 0.3),
            Knock(at: 0.2, intensity: 0.65, sharpness: 0.5),
            Knock(at: 0.33, intensity: 1, sharpness: 0.6),
        ])
    }
}
