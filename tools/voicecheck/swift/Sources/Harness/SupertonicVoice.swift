import CryptoKit
import Foundation

/// The Supertonic voice on this iPhone, a trial: its one download from Hugging Face, and the sentences it has read lately.
@MainActor
final class SupertonicVoice: ObservableObject {
    enum State: Equatable { case missing, downloading(Double), ready, failed(String) }

    private struct File {
        let path: String, size: Int, sha256: String
    }

    /// Always this version, so what was tested is what you hear.
    private static let source = "https://huggingface.co/supertone-oss-archive/supertonic-3/resolve/aafc6e32416a594460b32413efc49d7fe4ce6d46/"
    private static let files = [
        File(path: "onnx/tts.json", size: 8_253, sha256: "42078d3aef1cd43ab43021f3c54f47d2d75ceb4e75f627f118890128b06a0d09"),
        File(path: "onnx/unicode_indexer.json", size: 277_676, sha256: "9bf7346e43883a81f8645c81224f786d43c5b57f3641f6e7671a7d6c493cb24f"),
        File(path: "voice_styles/F1.json", size: 292_046, sha256: "bbdec6ee00231c2c742ad05483df5334cab3b52fda3ba38e6a07059c4563dbc2"),
        File(path: "voice_styles/M1.json", size: 291_748, sha256: "e35604687f5d23694b8e91593a93eec0e4eca6c0b02bb8ed69139ab2ea6b0a5b"),
        File(path: "onnx/duration_predictor.onnx", size: 3_700_147, sha256: "c3eb91414d5ff8a7a239b7fe9e34e7e2bf8a8140d8375ffb14718b1c639325db"),
        File(path: "onnx/text_encoder.onnx", size: 36_416_150, sha256: "c7befd5ea8c3119769e8a6c1486c4edc6a3bc8365c67621c881bbb774b9902ff"),
        File(path: "onnx/vocoder.onnx", size: 101_424_195, sha256: "085de76dd8e8d5836d6ca66826601f615939218f90e519f70ee8a36ed2a4c4ba"),
        File(path: "onnx/vector_estimator.onnx", size: 256_534_781, sha256: "883ac868ea0275ef0e991524dc64f16b3c0376efd7c320af6b53f5b780d7c61c"),
    ]
    private static let bytes = files.reduce(0) { $0 + $1.size }
    static var megabytes: Int { bytes / 1_000_000 }

    @Published private(set) var state = State.missing
    /// Called with true while a download runs, so the app can keep the screen on: iOS stops downloads when it locks.
    var keepAwake: (Bool) -> Void = { _ in }
    private let folder: URL
    private let worker: Worker
    private let spoken = NSCache<NSString, NSData>()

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

    /// Fetches what's missing. After an interruption, files that arrived whole stay.
    func download() async {
        if case .downloading = state { return }
        guard state != .ready else { return }
        state = .downloading(0)
        keepAwake(true)
        defer { keepAwake(false) }
        do {
            var done = 0
            for file in Self.files {
                if !isHere(file) { try await fetch(file, after: done) }
                done += file.size
                state = .downloading(Double(done) / Double(Self.bytes))
            }
            state = .ready
        } catch {
            state = .failed(error.localizedDescription)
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

    /// Lets go of the model, which takes a lot of memory. The next sentence loads it again.
    func unload() { worker.unload() }

    /// A sentence as a WAV file. A newer call makes the ones still waiting fail.
    func wav(_ text: String, byMan: Bool, slow: Bool) async throws -> Data {
        let voice = byMan ? "M1" : "F1", key = "\(voice) \(slow) \(text)" as NSString
        if let known = spoken.object(forKey: key) { return known as Data }
        let wav = try await worker.wav(text, voice: voice, speed: slow ? 0.75 : 1)
        spoken.setObject(wav as NSData, forKey: key, cost: wav.count)
        return wav
    }

    /// Keeps the model on a queue of its own, one sentence at a time.
    private final class Worker: @unchecked Sendable {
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

        func wav(_ text: String, voice: String, speed: Float) async throws -> Data {
            let turn = lock.withLock { newest += 1; return newest }
            return try await withCheckedThrowingContinuation { answer in
                queue.async {
                    guard self.lock.withLock({ self.newest == turn }) else { return answer.resume(throwing: CancellationError()) }
                    answer.resume(with: Result { try self.loaded().wav(text, voice: voice, speed: speed) })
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
