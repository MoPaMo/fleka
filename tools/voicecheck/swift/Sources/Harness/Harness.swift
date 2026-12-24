import Combine
import CoreML
import Foundation

struct Line: Decodable { let id, sex, text: String }

@main struct Harness {
    @MainActor static func main() async throws {
        let lines = try JSONDecoder().decode([Line].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        let out = URL(fileURLWithPath: CommandLine.arguments[2])
        let root = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Supertonic")
        var voice = SupertonicVoice(), reports = 0, awake: [Bool] = []
        print("CHECK start", voice.state, SupertonicVoice.megabytes, "MB")
        // Stop in the middle, then go on.
        let half = Task { await voice.download() }
        while true { if case let .downloading(x) = voice.state, x > 0.3 { break }; try await Task.sleep(for: .milliseconds(5)) }
        half.cancel(); await half.value
        print("CHECK stopped:", voice.state, "files kept:", try FileManager.default.subpathsOfDirectory(atPath: root.path).filter { $0.hasSuffix(".bin") || $0.hasSuffix(".json") || $0.hasSuffix(".mil") }.count)
        voice = SupertonicVoice(); print("CHECK a new start after that:", voice.state)
        let watch = voice.$state.sink { if case .downloading = $0 { reports += 1 } }
        voice.keepAwake = { awake.append($0) }
        let began = Date(); await voice.download()
        print("CHECK downloaded:", voice.state, String(format: "%.0f s,", -began.timeIntervalSinceNow), reports, "progress reports, awake", awake)
        guard voice.state == .ready else { exit(1) }
        print("CHECK a new start:", SupertonicVoice().state, "backed up:", (try root.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup ?? false) ? "no" : "yes")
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
        let once = try engine.wav("Kuća je nova", voice: "F1"), twice = try engine.wav("Kuća je nova", voice: "F1")
        print("CHECK same sound twice:", once == twice)
        for text in ["Ana čeka … prijatelja.", "da", "Pas", "Tko je „Fleka“?", "Ne ___.", "👍", "Dugačka " + String(repeating: "rečenica ", count: 20)] {
            do { print("CHECK", text.prefix(30), "->", SupertonicEngine.prepared(text).precomposedStringWithCanonicalMapping.prefix(50), try engine.wav(text, voice: "F1").count) }
            catch { print("CHECK", text.prefix(30), "->", error) }
        }
        var t = Date(); let normal = try await voice.wav(lines[1].text, byMan: false, slow: false).count
        let made = -t.timeIntervalSinceNow; t = Date(); _ = try await voice.wav(lines[1].text, byMan: false, slow: false)
        print(String(format: "CHECK made in %.2f s, again from the cache in %.4f s", made, -t.timeIntervalSinceNow))
        let slow = try await voice.wav(lines[1].text, byMan: false, slow: true).count
        print("CHECK slowly it takes", String(format: "%.2f", Double(slow) / Double(normal)), "times as long")
        let race = await withTaskGroup(of: Bool.self) { group in
            for n in 0..<5 { group.addTask { (try? await voice.wav("Ovo je broj \(n).", byMan: false, slow: false)) != nil } }
            return await group.reduce(into: 0) { $0 += $1 ? 1 : 0 }
        }
        print("CHECK of 5 sentences at once,", race, "read")
        voice.delete(); print("CHECK deleted:", voice.state, FileManager.default.fileExists(atPath: root.path)); _ = watch
    }
}
