import Foundation

struct Line: Decodable { let id, sex, text: String }
struct Clip: Decodable { let file, text, voice: String; let tone, pace: Float }

/// Harness <lines.json> <clips folder> <model folder> F2@1.15@1.05 …, or Harness <clips.json> <folder> <model folder>
@main struct Harness {
    static func main() throws {
        let args = CommandLine.arguments, list = try Data(contentsOf: URL(fileURLWithPath: args[1])), root = URL(fileURLWithPath: args[2])
        let engine = try SupertonicEngine(folder: URL(fileURLWithPath: args[3]))
        func say(_ text: String, _ voice: String, _ tone: Float, _ pace: Float, _ file: URL) throws {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try engine.wav(text, voice: voice, tone: tone, speed: 0.85 * pace).write(to: file)
        }
        if args.count == 4 {
            for c in try JSONDecoder().decode([Clip].self, from: list) { try say(c.text, c.voice, c.tone, c.pace, root.appendingPathComponent(c.file + ".wav")) }
        }
        for spec in args[4...] {
            let part = spec.split(separator: "@")
            for line in try JSONDecoder().decode([Line].self, from: list) {
                try say(line.text, String(part[0]), Float(part[1])!, Float(part[2])!, root.appendingPathComponent(spec).appendingPathComponent(line.id + ".wav"))
            }
        }
    }
}
