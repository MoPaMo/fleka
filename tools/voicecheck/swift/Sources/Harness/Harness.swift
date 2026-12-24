import AVFoundation
import Foundation

struct Line: Decodable { let id, sex, text: String }

/// Harness <lines.json> <clips folder> <model folder> F2@1.25 M1@1 …
@main struct Harness {
    static func main() throws {
        let args = CommandLine.arguments
        let lines = try JSONDecoder().decode([Line].self, from: Data(contentsOf: URL(fileURLWithPath: args[1])))
        let engine = try SupertonicEngine(folder: URL(fileURLWithPath: args[3]))
        for spec in args[4...] {
            let part = spec.split(separator: "@"), tone = Float(part[1])!
            let folder = URL(fileURLWithPath: args[2]).appendingPathComponent(spec)
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            for line in lines {
                try engine.wav(line.text, voice: String(part[0]), tone: tone, speed: 0.85).write(to: folder.appendingPathComponent(line.id + ".wav"))
            }
            let player = try AVAudioPlayer(contentsOf: folder.appendingPathComponent(lines[1].id + ".wav"))
            print(String(format: "CHECK %@ plays %.2f s at %.0f Hz, ready %d", spec, player.duration, player.format.sampleRate, player.prepareToPlay() ? 1 : 0))
        }
    }
}
