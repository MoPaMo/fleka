import Foundation
import OnnxRuntimeBindings

/// Runs Supertonic 3, a speech model by Supertone that is small enough for a phone. Four networks work one after the other: one
/// guesses how long the sentence takes, one reads the text, one turns noise into speech in a few steps, and one makes it audible.
/// After the Swift example in github.com/supertone-oss-archive/supertonic (MIT licence).
final class SupertonicEngine {
    enum Problem: Error { case noResult }

    private struct Config: Decodable {
        struct Sound: Decodable { let sample_rate, base_chunk_size: Int }
        struct Speech: Decodable { let chunk_compress_factor, latent_dim: Int }
        let ae: Sound
        let ttl: Speech
    }

    private struct Style: Decodable {
        struct Part: Decodable {
            let data: [[[Float]]]
            let dims: [Int]
        }
        let style_ttl, style_dp: Part
    }

    private let folder: URL
    private let environment: ORTEnv
    private let timer, reader, speaker, vocoder: ORTSession
    private let config: Config
    /// The model's number for each Unicode character, or -1 if it doesn't know it.
    private let numbers: [Int64]
    private var voices: [String: (style: ORTValue, pace: ORTValue)] = [:]

    /// `folder` holds the files as they are laid out on Hugging Face: onnx/ and voice_styles/.
    init(folder: URL, threads: Int32 = 4) throws {
        let environment = try ORTEnv(loggingLevel: .warning)
        let options = try ORTSessionOptions()
        try options.setIntraOpNumThreads(threads)
        func network(_ name: String) throws -> ORTSession {
            try ORTSession(env: environment, modelPath: folder.appendingPathComponent("onnx/\(name).onnx").path, sessionOptions: options)
        }
        func json<T: Decodable>(_ name: String) throws -> T {
            try JSONDecoder().decode(T.self, from: Data(contentsOf: folder.appendingPathComponent("onnx/\(name).json")))
        }
        self.folder = folder
        self.environment = environment
        timer = try network("duration_predictor")
        reader = try network("text_encoder")
        speaker = try network("vector_estimator")
        vocoder = try network("vocoder")
        config = try json("tts")
        numbers = try json("unicode_indexer")
    }

    /// A sentence as a WAV file. The same sentence always sounds the same.
    func wav(_ text: String, voice name: String, speed: Float = 1, steps: Int = 8) throws -> Data {
        let voice = try voice(name)
        let characters = Self.prepared(text).unicodeScalars.map { Int($0.value) }
            .compactMap { $0 < numbers.count && numbers[$0] >= 0 ? numbers[$0] : nil }
        let letters = try Self.tensor(characters, .int64, [1, characters.count])
        let letterMask = try Self.ones(characters.count)

        let guess = try timer.run(withInputs: ["text_ids": letters, "style_dp": voice.pace, "text_mask": letterMask],
                                  outputNames: ["duration"], runOptions: nil)
        let seconds = min(max((try Self.floats(guess["duration"]).first ?? 0) / speed, 0.2), 30)
        let read = try reader.run(withInputs: ["text_ids": letters, "style_ttl": voice.style, "text_mask": letterMask],
                                  outputNames: ["text_emb"], runOptions: nil)
        guard let meaning = read["text_emb"] else { throw Problem.noResult }

        let rate = config.ae.sample_rate, samples = Int(seconds * Float(rate))
        let frame = config.ae.base_chunk_size * config.ttl.chunk_compress_factor
        let frames = (samples + frame - 1) / frame, depth = config.ttl.latent_dim * config.ttl.chunk_compress_factor
        var noise = Noise(name + text)
        var speech = try Self.tensor((0..<depth * frames).map { _ in noise.next() }, .float, [1, depth, frames])
        let speechMask = try Self.ones(frames), last = try Self.tensor([Float(steps)], .float, [1])
        for step in 0..<steps {
            let cleaner = try speaker.run(withInputs: [
                "noisy_latent": speech, "text_emb": meaning, "style_ttl": voice.style, "latent_mask": speechMask, "text_mask": letterMask,
                "current_step": Self.tensor([Float(step)], .float, [1]), "total_step": last,
            ], outputNames: ["denoised_latent"], runOptions: nil)
            guard let next = cleaner["denoised_latent"] else { throw Problem.noResult }
            speech = next
        }
        let wave = try vocoder.run(withInputs: ["latent": speech], outputNames: ["wav_tts"], runOptions: nil)
        return Self.file(try Self.floats(wave["wav_tts"]).prefix(samples), rate: rate)
    }

    private func voice(_ name: String) throws -> (style: ORTValue, pace: ORTValue) {
        if let known = voices[name] { return known }
        let file = folder.appendingPathComponent("voice_styles/\(name).json")
        let style = try JSONDecoder().decode(Style.self, from: Data(contentsOf: file))
        func tensor(_ part: Style.Part) throws -> ORTValue { try Self.tensor(part.data.flatMap { $0.flatMap { $0 } }, .float, part.dims) }
        let voice = (style: try tensor(style.style_ttl), pace: try tensor(style.style_dp))
        voices[name] = voice
        return voice
    }

    /// The text as the model learned it: hooks apart from their letters, plain quotes and dashes, a full stop at the end, and the language around it.
    static func prepared(_ text: String) -> String {
        var text = text.decomposedStringWithCompatibilityMapping
        for (old, new) in ["–": "-", "—": "-", "„": "\"", "“": "\"", "”": "\"", "‘": "'", "’": "'"] {
            text = text.replacingOccurrences(of: old, with: new)
        }
        text = text.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .replacingOccurrences(of: " ([,.!?;:])", with: "$1", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)
        if let last = text.last, !".!?;:,'\")".contains(last) { text += "." }
        return "<hr>\(text)</hr>"
    }

    // MARK: - Numbers in and out

    private static func tensor<T>(_ values: [T], _ type: ORTTensorElementDataType, _ shape: [Int]) throws -> ORTValue {
        let data = values.withUnsafeBytes { NSMutableData(data: Data($0)) }
        return try ORTValue(tensorData: data, elementType: type, shape: shape.map { NSNumber(value: $0) })
    }

    /// The model reads several texts at once, and masks tell it where the shorter ones end. With one text, all of it counts.
    private static func ones(_ count: Int) throws -> ORTValue {
        try tensor([Float](repeating: 1, count: count), .float, [1, 1, count])
    }

    private static func floats(_ value: ORTValue?) throws -> [Float] {
        guard let value else { throw Problem.noResult }
        return (try value.tensorData() as Data).withUnsafeBytes { Array($0.bindMemory(to: Float.self)) }
    }

    /// 16 bits, mono.
    private static func file(_ wave: ArraySlice<Float>, rate: Int) -> Data {
        var data = Data(capacity: 44 + wave.count * 2)
        func add<T: FixedWidthInteger>(_ value: T) { withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) } }
        data.append(contentsOf: "RIFF".utf8); add(UInt32(36 + wave.count * 2)); data.append(contentsOf: "WAVEfmt ".utf8)
        add(UInt32(16)); add(UInt16(1)); add(UInt16(1)); add(UInt32(rate)); add(UInt32(rate * 2)); add(UInt16(2)); add(UInt16(16))
        data.append(contentsOf: "data".utf8); add(UInt32(wave.count * 2))
        for sample in wave { add(Int16(max(-1, min(1, sample)) * 32767)) }
        return data
    }

    /// Random numbers around zero that depend only on the text.
    private struct Noise {
        private var state: UInt64

        init(_ text: String) {
            state = text.utf8.reduce(14_695_981_039_346_656_037) { ($0 ^ UInt64($1)) &* 1_099_511_628_211 }
        }

        /// Above 0, at most 1.
        private mutating func unit() -> Float {
            state &+= 0x9E37_79B9_7F4A_7C15
            var mixed = state
            mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
            mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
            return Float(((mixed ^ (mixed >> 31)) >> 40) + 1) / 16_777_216
        }

        mutating func next() -> Float { (-2 * log(unit())).squareRoot() * cos(2 * .pi * unit()) }
    }
}
