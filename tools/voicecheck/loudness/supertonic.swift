import Foundation

/// The characters' voices, copied from CastVoice.swift.
@main struct Main {
    static func main() throws {
        let args = CommandLine.arguments, engine = try SupertonicEngine(folder: URL(fileURLWithPath: args[1])), out = URL(fileURLWithPath: args[2])
        try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        let cast: [(String, String, Float, Float)] = [
            ("narrator", "F3", 1.05, 1), ("ana", "F4", 1, 1), ("ivan", "M2", 0.94, 0.95), ("baka", "F5", 0.95, 1), ("fleka", "M4", 1.2, 1.13),
            ("goran", "M5", 1.12, 1.06), ("ivana", "F1", 1.15, 1.08), ("luka", "M1", 1.12, 1.06), ("marko", "M4", 1.06, 1), ("petra", "F5", 1.1, 1.04),
            ("djed", "M1", 0.94, 0.9), ("maja", "F4", 1.22, 1.15), ("mama", "F2", 0.95, 0.95), ("tata", "M3", 0.94, 0.92), ("josip", "M4", 0.94, 1),
            ("nika", "F4", 1.1, 1.04),
        ]
        for (name, voice, tone, pace) in cast {
            for (id, text) in [("a", "Dobar dan, ja sam Fleka."), ("c", "Vlak dolazi svaki dan. Točno u ponoć."), ("f", "mačka")] {
                try engine.wav(text, voice: voice, tone: tone, speed: 0.85 * pace).write(to: out.appendingPathComponent("\(name)-\(id).wav"))
            }
        }
    }
}
