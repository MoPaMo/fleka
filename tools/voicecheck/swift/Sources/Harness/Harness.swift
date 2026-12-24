import CoreML
import Foundation

struct Line: Decodable { let id, sex, text: String }

@main struct Harness {
    static func main() async throws {
        let lines = try JSONDecoder().decode([Line].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        let out = URL(fileURLWithPath: CommandLine.arguments[2]), root = URL(fileURLWithPath: CommandLine.arguments[3])
        for (name, units) in [("cpu", MLComputeUnits.cpuOnly), ("cpu+ne", .cpuAndNeuralEngine)] {
            var t = Date()
            let engine = try SupertonicEngine(folder: root, units: units)
            print(String(format: "CHECK %@ load %.2f s", name, -t.timeIntervalSinceNow))
            var times: [Double] = [], sound = 0.0
            for line in lines {
                t = Date()
                let wav = try engine.wav(line.text, voice: line.sex == "f" ? "F1" : "M1")
                times.append(-t.timeIntervalSinceNow); sound += Double(wav.count - 44) / 88_200
                if name == "cpu+ne" { try wav.write(to: out.appendingPathComponent(line.id + ".wav")) }
            }
            print(String(format: "CHECK %@ first %.2f median %.2f max %.2f s, %.1f x real time", name, times[0], times.sorted()[times.count / 2], times.max()!, sound / times.reduce(0, +)))
        }
        let engine = try SupertonicEngine(folder: root)
        for text in ["Ana čeka … prijatelja.", "da", "Pas", "Tko je „Fleka“?", "Ne ___.", "👍", "Dugačka " + String(repeating: "rečenica ", count: 20)] {
            do { print("CHECK", text.prefix(30), "->", SupertonicEngine.prepared(text).precomposedStringWithCanonicalMapping.prefix(50), try engine.wav(text, voice: "F1").count) }
            catch { print("CHECK", text.prefix(30), "->", error) }
        }
        print("CHECK same sound twice:", try engine.wav("Kuća je nova", voice: "F1") == engine.wav("Kuća je nova", voice: "F1"))
    }
}
