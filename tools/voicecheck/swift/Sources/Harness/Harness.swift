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
        let reader = try SupertonicEngine(folder: root)
        for speed in ["0.9", "0.85", "0.8"] {
            let folder = out.appendingPathComponent("supertonic-\(speed)"); var sound = 0.0
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            for line in lines {
                let wav = try reader.wav(line.text, voice: line.sex == "f" ? "F1" : "M1", speed: Float(speed)!)
                sound += Double(wav.count - 44) / 88_200; try wav.write(to: folder.appendingPathComponent(line.id + ".wav"))
            }
            print(String(format: "CHECK speed %@: %.1f s for %d lines", speed, sound, lines.count))
        }
        let engine = try SupertonicEngine(folder: root)
        let once = try engine.wav("Kuća je nova", voice: "F1"), twice = try engine.wav("Kuća je nova", voice: "F1")
        print("CHECK same sound twice:", once == twice)
        for text in ["Ana čeka … prijatelja.", "da", "Pas", "Tko je „Fleka“?", "Ne ___.", "👍", "Dugačka " + String(repeating: "rečenica ", count: 20)] {
            do { print("CHECK", text.prefix(30), "->", SupertonicEngine.prepared(text).precomposedStringWithCanonicalMapping.prefix(50), try engine.wav(text, voice: "F1").count) }
            catch { print("CHECK", text.prefix(30), "->", error) }
        }
        var t = Date(); _ = try await voice.wav(lines[1].text, byMan: false)
        let made = -t.timeIntervalSinceNow; t = Date(); _ = try await voice.wav(lines[1].text, byMan: false)
        print(String(format: "CHECK made in %.2f s, again from the cache in %.4f s", made, -t.timeIntervalSinceNow))
        let race = await withTaskGroup(of: Bool.self) { group in
            for n in 0..<5 { group.addTask { (try? await voice.wav("Ovo je broj \(n).", byMan: false)) != nil } }
            return await group.reduce(into: 0) { $0 += $1 ? 1 : 0 }
        }
        print("CHECK of 5 sentences at once,", race, "read")
        voice.delete(); print("CHECK deleted:", voice.state, FileManager.default.fileExists(atPath: root.path)); _ = watch
    }
}
