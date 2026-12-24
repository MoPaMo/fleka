import CryptoKit
import FlekaCore
import Foundation

/// The Supertonic voice on this iPhone, a trial: its one download from Hugging Face, and the sentences it has read lately.
@MainActor
final class SupertonicVoice: ObservableObject {
    enum State: Equatable {
        case missing, downloading(Double), ready, failed(String)
        /// iOS fits the model to this iPhone's chip, once.
        case preparing
    }

    private struct File {
        let path: String, size: Int, sha256: String
    }

    /// Always this version, so what was tested is what you hear.
    private static let source = "https://huggingface.co/FluidInference/supertonic-3-coreml/resolve/2b5b939dfa1bca362c5212dcafeb8aadde90b1bc/"
    private static let files = [
        File(path: "DurationPredictor_v2.mlmodelc/analytics/coremldata.bin", size: 243, sha256: "d8bfa7996e1b4c0e26c9c1edc3861f28726bbd30f74d4a7519e69ef78c1b2d1c"),
        File(path: "DurationPredictor_v2.mlmodelc/coremldata.bin", size: 426, sha256: "f4f1630670632dd149787fb6ea4f934ab915c390a88d87a4e825ca58f041b4b2"),
        File(path: "DurationPredictor_v2.mlmodelc/model.mil", size: 105_229, sha256: "0c9c67236d575b2b8f0077815e0b57a30cc7d770dead3ad068fc060c68e33920"),
        File(path: "DurationPredictor_v2.mlmodelc/weights/weight.bin", size: 1_797_952, sha256: "7f709c544087966d6b2538ac50b7a4014d6e1049e21d713cf3bc71c4c5b9307c"),
        File(path: "TextEncoder_v2.mlmodelc/analytics/coremldata.bin", size: 243, sha256: "973b90afda5d837c037cef2dcbbda275f005eeeb55f2712ca6fbcfa68220f5b5"),
        File(path: "TextEncoder_v2.mlmodelc/coremldata.bin", size: 432, sha256: "c1177e3e03cc4130e5dca18eb007f20573bf95d3938abf62ab2d3470b04cbe7f"),
        File(path: "TextEncoder_v2.mlmodelc/model.mil", size: 158_547, sha256: "b0fd5d9a34a301221194a90aa2ba9133b34ed981209f5e6c7b89733c1491074b"),
        File(path: "TextEncoder_v2.mlmodelc/weights/weight.bin", size: 18_022_016, sha256: "7c7afa5d02426a8a363c9cef0e27ce64a5c57a67d1a59f60aac0ac58ffb9877f"),
        File(path: "VectorEstimatorVariants/VectorEstimator_v2_L128_int8.mlmodelc/analytics/coremldata.bin", size: 243, sha256: "8ff96049de59accf7170c038f95b99ad8144f6a16d451ecba09bc01a71ab3214"),
        File(path: "VectorEstimatorVariants/VectorEstimator_v2_L128_int8.mlmodelc/coremldata.bin", size: 553, sha256: "feeaddf0c93ab0367414cc93c370e4918becfc3c016c671a72f16ea20fe88239"),
        File(path: "VectorEstimatorVariants/VectorEstimator_v2_L128_int8.mlmodelc/model.mil", size: 373_223, sha256: "0b130d7a16bdbfe8f1b4754119b68e4aa71ad436fde8c8b94dfef95c055ab029"),
        File(path: "VectorEstimatorVariants/VectorEstimator_v2_L128_int8.mlmodelc/weights/weight.bin", size: 64_214_944, sha256: "fedb6be05958c6319d614d908ef5cb429444667a7158763c9944173c0966a943"),
        File(path: "Vocoder.mlmodelc/analytics/coremldata.bin", size: 243, sha256: "4fe1b825137629a96dc58a1339bc4ece32041b755f99d638f21a153f2e7faed6"),
        File(path: "Vocoder.mlmodelc/coremldata.bin", size: 388, sha256: "dbf54fc98879ee1c9a213452e16d09367f3c34ad489b175bcae7ef5f74f8d121"),
        File(path: "Vocoder.mlmodelc/model.mil", size: 75_626, sha256: "5f57d6b16a4ee7237e046a423c265aa2c487857eb0003bba1c89fa66e577353f"),
        File(path: "Vocoder.mlmodelc/weights/weight.bin", size: 50_672_512, sha256: "b45e4c17a45cc4de30dcedae9f662548aa35f8f9763632c342b8bbef3089fcee"),
        File(path: "tts.json", size: 8_253, sha256: "42078d3aef1cd43ab43021f3c54f47d2d75ceb4e75f627f118890128b06a0d09"),
        File(path: "unicode_indexer.json", size: 277_676, sha256: "9bf7346e43883a81f8645c81224f786d43c5b57f3641f6e7671a7d6c493cb24f"),
        File(path: "voice_styles/F1.json", size: 292_046, sha256: "bbdec6ee00231c2c742ad05483df5334cab3b52fda3ba38e6a07059c4563dbc2"),
        File(path: "voice_styles/F2.json", size: 292_423, sha256: "7c722c6a72707b1a77f035d67f0d1351ba187738e06f7683e8c72b1df3477fc6"),
        File(path: "voice_styles/F3.json", size: 290_794, sha256: "12f6ef2573baa2defa1128069cb59f203e3ab67c92af77b42df8a0e3a2f7c6ab"),
        File(path: "voice_styles/F4.json", size: 291_808, sha256: "c2fa764c1225a76dfc3e2c73e8aa4f70d9ee48793860eb34c295fff01c2e032b"),
        File(path: "voice_styles/F5.json", size: 291_479, sha256: "45966e73316415626cf41a7d1c6f3b4c70dbc1ba2bee5c1978ef0ce33244fc8d"),
        File(path: "voice_styles/M1.json", size: 291_748, sha256: "e35604687f5d23694b8e91593a93eec0e4eca6c0b02bb8ed69139ab2ea6b0a5b"),
        File(path: "voice_styles/M2.json", size: 292_055, sha256: "b76cbf62bac707c710cf0ae5aba5e31eea1a6339a9734bfae33ab98499534a50"),
        File(path: "voice_styles/M3.json", size: 290_198, sha256: "ea1ac35ccb91b0d7ecad533a2fbd0eec10c91513d8951e3b25fbba99954e159b"),
        File(path: "voice_styles/M4.json", size: 291_522, sha256: "ca8eefad4fcd989c9379032ff3e50738adc547eeb5e221b82593a6d7b3bac303"),
        File(path: "voice_styles/M5.json", size: 291_469, sha256: "dd22b92740314321f8ae11c5e87f8dd60d060f15dd3a632b5adf77f471f77af2"),
    ]
    private static let bytes = files.reduce(0) { $0 + $1.size }
    static var megabytes: Int { bytes / 1_000_000 }

    @Published private(set) var state = State.missing
    /// Called with true while a download runs, so the app can keep the screen on: iOS stops downloads when it locks.
    var keepAwake: (Bool) -> Void = { _ in }
    private let folder: URL
    private let worker: Worker
    private let spoken = NSCache<NSString, NSData>()
    private var job: Task<Void, Never>?

    init() {
        folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Supertonic", isDirectory: true)
        worker = Worker(folder: folder)
        spoken.totalCostLimit = 20_000_000
        if Self.files.allSatisfy(isHere) { state = .ready }
    }

    /// A file only gets into the folder once its fingerprint has been checked.
    private func isHere(_ file: File) -> Bool {
        let path = folder.appendingPathComponent(file.path).path
        return (try? FileManager.default.attributesOfItem(atPath: path))?[.size] as? Int == file.size
    }

    // MARK: - Download

    /// Downloads what's missing and loads the model, or just loads it.
    func start() {
        guard job == nil else { return }
        job = Task {
            await download()
            job = nil
            warmUp()
        }
    }

    /// Stops a download and lets go of the model, which takes a lot of memory.
    func pause() {
        job?.cancel()
        unload()
    }

    /// Fetches what's missing. After an interruption, files that arrived whole stay.
    func download() async {
        switch state {
        case .downloading, .preparing, .ready: return
        case .missing, .failed: state = .downloading(0)
        }
        keepAwake(true)
        defer { keepAwake(false) }
        do {
            var done = 0
            for file in Self.files {
                if !isHere(file) { try await fetch(file, after: done) }
                done += file.size
                state = .downloading(Double(done) / Double(Self.bytes))
            }
            state = .preparing
            _ = try await worker.wav("Dobar dan!", by: .narrator)
            state = .ready
        } catch {
            state = Task.isCancelled ? .missing : .failed(error.localizedDescription)
        }
    }

    private func fetch(_ file: File, after done: Int) async throws {
        guard let url = URL(string: Self.source + file.path) else { throw URLError(.badURL) }
        let watcher = Watcher { [weak self] share in
            Task { @MainActor in
                guard let self, case let .downloading(shown) = self.state else { return }
                let now = (Double(done) + share * Double(file.size)) / Double(Self.bytes)
                if now - shown >= 0.005 { self.state = .downloading(now) }
            }
        }
        let (arrived, response) = try await URLSession.shared.download(from: url, delegate: watcher)
        defer { try? FileManager.default.removeItem(at: arrived) }
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        guard try await Self.fingerprint(of: arrived) == file.sha256 else { throw URLError(.cannotDecodeContentData) }
        let target = folder.appendingPathComponent(file.path)
        try FileManager.default.createDirectory(at: target.deletingLastPathComponent(), withIntermediateDirectories: true)
        // Can always be downloaded again, so it stays out of the iCloud backup.
        var values = URLResourceValues(), root = folder
        values.isExcludedFromBackup = true
        try root.setResourceValues(values)
        try? FileManager.default.removeItem(at: target)
        try FileManager.default.moveItem(at: arrived, to: target)
    }

    nonisolated private static func fingerprint(of file: URL) async throws -> String {
        let handle = try FileHandle(forReadingFrom: file)
        defer { try? handle.close() }
        var hash = SHA256()
        while let part = try handle.read(upToCount: 4_000_000), !part.isEmpty { hash.update(data: part) }
        return hash.finalize().map { String(format: "%02x", $0) }.joined()
    }

    func delete() {
        worker.unload()
        spoken.removeAllObjects()
        try? FileManager.default.removeItem(at: folder)
        state = .missing
    }

    // MARK: - Speech

    /// Loads the model ahead of the first sentence.
    func warmUp() { if state == .ready { worker.warmUp() } }

    /// Lets go of the model. The next sentence loads it again.
    func unload() { worker.unload() }

    /// A sentence as a WAV file. A newer call makes the ones still waiting fail.
    func wav(_ text: String, by voice: CastVoice) async throws -> Data {
        let key = "\(voice) \(text)" as NSString
        if let known = spoken.object(forKey: key) { return known as Data }
        let wav = try await worker.wav(text, by: voice)
        spoken.setObject(wav as NSData, forKey: key, cost: wav.count)
        return wav
    }

    /// Keeps the model on a queue of its own, one sentence at a time.
    private final class Worker: @unchecked Sendable {
        /// The model by itself speaks faster than the iPhone's voice, too fast for learning.
        private static let speed: Float = 0.85
        private let folder: URL
        private let queue = DispatchQueue(label: "com.mopamo.fleka.supertonic", qos: .userInitiated)
        private var engine: SupertonicEngine?
        private let lock = NSLock()
        private var newest = 0

        init(folder: URL) { self.folder = folder }

        private func loaded() throws -> SupertonicEngine {
            if let engine { return engine }
            let new = try SupertonicEngine(folder: folder)
            engine = new
            return new
        }

        func warmUp() { queue.async { _ = try? self.loaded() } }

        func unload() { queue.async { self.engine = nil } }

        func wav(_ text: String, by voice: CastVoice) async throws -> Data {
            let turn = lock.withLock { newest += 1; return newest }
            return try await withCheckedThrowingContinuation { answer in
                queue.async {
                    guard self.lock.withLock({ self.newest == turn }) else { return answer.resume(throwing: CancellationError()) }
                    answer.resume(with: Result { try self.loaded().wav(text, voice: voice.name, tone: voice.tone, speed: Self.speed * voice.pace) })
                }
            }
        }
    }

    /// Passes on how far a download has come.
    private final class Watcher: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
        private let report: @Sendable (Double) -> Void
        private var observation: NSKeyValueObservation?

        init(report: @escaping @Sendable (Double) -> Void) { self.report = report }

        func urlSession(_ session: URLSession, didCreateTask task: URLSessionTask) {
            observation = task.progress.observe(\.fractionCompleted) { [report] progress, _ in report(progress.fractionCompleted) }
        }
    }
}
