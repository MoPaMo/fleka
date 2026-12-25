import CoreML
import Foundation

/// Runs Supertonic 3, a speech model by Supertone that is small enough for a phone, in the Core ML version by FluidInference, so
/// the Neural Engine does the work. Four networks follow one another: one guesses how long the sentence takes, one reads the text,
/// one turns noise into speech in a few steps, and one makes it audible.
/// Follows the Swift example by Supertone (© 2025 Supertone Inc., MIT licence).
final class SupertonicEngine {
    enum Problem: Error { case tooLong, noResult(String) }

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

    /// The models have a fixed size: 128 characters, and 128 frames of 70 milliseconds. What's left over is masked out.
    private static let room = 128

    private let folder: URL
    private let timer, reader, speaker, vocoder: MLModel
    private let config: Config
    /// The model's number for each Unicode character, or -1 if it doesn't know it.
    private let numbers: [Int32]
    private var voices: [String: (style: MLFeatureValue, pace: MLFeatureValue)] = [:]

    /// `folder` holds the files as they are laid out on Hugging Face.
    init(folder: URL, units: MLComputeUnits = .cpuAndNeuralEngine) throws {
        let setup = MLModelConfiguration()
        setup.computeUnits = units
        func model(_ name: String) throws -> MLModel {
            try MLModel(contentsOf: folder.appendingPathComponent(name + ".mlmodelc", isDirectory: true), configuration: setup)
        }
        func json<T: Decodable>(_ name: String) throws -> T {
            try JSONDecoder().decode(T.self, from: Data(contentsOf: folder.appendingPathComponent(name + ".json")))
        }
        self.folder = folder
        timer = try model("DurationPredictor_v2")
        reader = try model("TextEncoder_v2")
        speaker = try model("VectorEstimatorVariants/VectorEstimator_v2_L128_int8")
        vocoder = try model("Vocoder")
        config = try json("tts")
        numbers = try json("unicode_indexer")
    }

    /// A sentence as a WAV file. The same sentence always sounds the same. A `tone` above 1 makes the voice higher, as if someone
    /// smaller spoke, and one below 1 deeper: the speech comes out that much slower or faster, and then plays at the right pace.
    func wav(_ text: String, voice name: String, tone: Float = 1, speed: Float = 1, steps: Int = 8) throws -> Data {
        let room = Self.room, voice = try voice(name)
        let characters = Self.prepared(text).unicodeScalars.map { Int($0.value) }
            .compactMap { $0 < numbers.count && numbers[$0] >= 0 ? numbers[$0] : nil }
        guard characters.count <= room else { throw Problem.tooLong }
        let letters = MLFeatureValue(shapedArray: MLShapedArray(scalars: characters + Array(repeating: 0, count: room - characters.count),
                                                                shape: [1, room]))
        let letterMask = Self.mask(characters.count)

        let guess = try Self.run(timer, ["text_ids": letters, "text_mask": letterMask, "style_dp": voice.pace], gives: "duration")
        let rate = config.ae.sample_rate, samples = Int(max((guess.scalars.first ?? 0) / speed, 0.2) * tone * Float(rate))
        let frame = config.ae.base_chunk_size * config.ttl.chunk_compress_factor, frames = (samples + frame - 1) / frame
        guard frames <= room else { throw Problem.tooLong }
        let read = try Self.run(reader, ["text_ids": letters, "text_mask": letterMask, "style_ttl": voice.style], gives: "text_emb")

        let depth = config.ttl.latent_dim * config.ttl.chunk_compress_factor, meaning = MLFeatureValue(shapedArray: read)
        var noise = Noise(name + text)
        var speech = MLShapedArray<Float>(scalars: (0..<depth * room).map { $0 % room < frames ? noise.next() : 0 }, shape: [1, depth, room])
        let speechMask = Self.mask(frames), last = Self.number(steps)
        for step in 0..<steps {
            speech = try Self.run(speaker, [
                "noisy_latent": MLFeatureValue(shapedArray: speech), "latent_mask": speechMask, "text_emb": meaning, "text_mask": letterMask,
                "style_ttl": voice.style, "current_step": Self.number(step), "total_step": last,
            ], gives: "denoised_latent")
        }
        // The last model takes any length.
        let all = speech.scalars
        let used = MLShapedArray<Float>(scalars: (0..<depth).flatMap { all[($0 * room)..<($0 * room + frames)] }, shape: [1, depth, frames])
        let wave = try Self.run(vocoder, ["latent": MLFeatureValue(shapedArray: used)], gives: "wav")
        return Self.file(wave.scalars.prefix(samples), rate: Int(Float(rate) * tone))
    }

    private func voice(_ name: String) throws -> (style: MLFeatureValue, pace: MLFeatureValue) {
        if let known = voices[name] { return known }
        let style = try JSONDecoder().decode(Style.self, from: Data(contentsOf: folder.appendingPathComponent("voice_styles/\(name).json")))
        func value(_ part: Style.Part) -> MLFeatureValue {
            MLFeatureValue(shapedArray: MLShapedArray(scalars: part.data.flatMap { $0.flatMap { $0 } }, shape: part.dims))
        }
        let voice = (style: value(style.style_ttl), pace: value(style.style_dp))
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

    private static func run(_ model: MLModel, _ inputs: [String: MLFeatureValue], gives name: String) throws -> MLShapedArray<Float> {
        let answer = try model.prediction(from: MLDictionaryFeatureProvider(dictionary: inputs))
        guard let array = answer.featureValue(for: name)?.multiArrayValue else { throw Problem.noResult(name) }
        return MLShapedArray<Float>(converting: array)
    }

    /// 1 for what counts, 0 for what's left over.
    private static func mask(_ count: Int) -> MLFeatureValue {
        MLFeatureValue(shapedArray: MLShapedArray<Float>(scalars: (0..<room).map { $0 < count ? 1 : 0 }, shape: [1, 1, room]))
    }

    private static func number(_ value: Int) -> MLFeatureValue {
        MLFeatureValue(shapedArray: MLShapedArray<Float>(scalars: [Float(value)], shape: [1]))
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
