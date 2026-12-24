import Combine
import Foundation

struct Line: Decodable { let id, sex, text: String }

func footprint() -> Int {
    var info = task_vm_info_data_t()
    var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size)
    _ = withUnsafeMutablePointer(to: &info) { $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
        task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count) } }
    return Int(info.phys_footprint) / 1_000_000
}

@main struct Harness {
    @MainActor static func main() async throws {
        let lines = try JSONDecoder().decode([Line].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
        let out = URL(fileURLWithPath: CommandLine.arguments[2])
        let voice = SupertonicVoice()
        var steps = 0, awake: [Bool] = []
        let watch = voice.$state.sink { if case .downloading = $0 { steps += 1 } }
        voice.keepAwake = { awake.append($0) }
        print("CHECK start", voice.state, "size", SupertonicVoice.megabytes, "MB")
        var t = Date()
        await voice.download()
        print("CHECK after download", voice.state, "in", Int(-t.timeIntervalSinceNow), "s, progress reports", steps, "awake", awake)
        guard voice.state == .ready else { exit(1) }
        print("CHECK a fresh start finds it:", SupertonicVoice().state)
        let root = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Supertonic")
        let before = footprint()
        for threads: Int32 in [2, 3, 4] {
            t = Date()
            let engine = try SupertonicEngine(folder: root, threads: threads)
            let load = -t.timeIntervalSinceNow
            for steps in [5, 8, 12] {
                var times: [Double] = [], sound = 0.0
                for line in lines.prefix(12) {
                    t = Date()
                    let wav = try engine.wav(line.text, voice: line.sex == "f" ? "F1" : "M1", steps: steps)
                    times.append(-t.timeIntervalSinceNow); sound += Double(wav.count - 44) / 88_200
                }
                print(String(format: "CHECK threads %d steps %d load %.2f s first %.3f median %.3f max %.3f s, %.1f x real time, memory %d MB (before %d)",
                             threads, steps, load, times[0], times.sorted()[6], times.max()!, sound / times.reduce(0, +), footprint(), before))
            }
        }
        // Through the class the app uses: the cache, the slow version, and a newer sentence pushing out older ones.
        for line in lines {
            let wav = try await voice.wav(line.text, byMan: line.sex == "m", slow: false)
            try wav.write(to: out.appendingPathComponent(line.id + ".wav"))
        }
        t = Date(); _ = try await voice.wav(lines[0].text, byMan: lines[0].sex == "m", slow: false)
        print(String(format: "CHECK again from the cache %.4f s", -t.timeIntervalSinceNow))
        let normal = try await voice.wav(lines[1].text, byMan: false, slow: false).count, slow = try await voice.wav(lines[1].text, byMan: false, slow: true).count
        print("CHECK slow is", String(format: "%.2f", Double(slow) / Double(normal)), "times as long")
        let race = await withTaskGroup(of: Bool.self) { group in
            for n in 0..<5 { group.addTask { (try? await voice.wav("Broj \(n) je ovdje.", byMan: false, slow: false)) != nil } }
            return await group.reduce(into: 0) { $0 += $1 ? 1 : 0 }
        }
        print("CHECK of 5 sentences at once,", race, "were read")
        let once = try SupertonicEngine(folder: root).wav("Kuća je nova", voice: "F1"), twice = try SupertonicEngine(folder: root).wav("Kuća je nova", voice: "F1")
        print("CHECK same sound twice:", once == twice)
        for text in ["Ana čeka … prijatelja.", "da", "Pas", "Tko je „Fleka“?", "Ne ___.", "👍"] {
            print("CHECK", text, "->", SupertonicEngine.prepared(text).precomposedStringWithCanonicalMapping, try SupertonicEngine(folder: root).wav(text, voice: "F1").count)
        }
        voice.delete()
        print("CHECK after delete", voice.state, FileManager.default.fileExists(atPath: root.path))
        _ = watch
    }
}
