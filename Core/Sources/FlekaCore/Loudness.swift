import Foundation

/// Speech as a sound file, every voice equally loud. By themselves, Supertonic's voices come out 7 decibels quieter than the iPhone's,
/// and that one 3 decibels quieter than a podcast. `SoundFX` keeps the sound effects well below this level.
public enum Loudness {
    /// How loud speech is without its pauses, in decibels below the most a file can hold. For a sentence that's about −16 LUFS.
    static let target: Float = -14
    /// Nothing goes above this, so nothing gets cut off.
    static let ceiling: Float = 0.89

    /// A WAV file, 16 bits, mono.
    public static func wav(_ speech: [Float], rate: Int) -> Data {
        let speech = leveled(speech, rate: rate)
        var data = Data(capacity: 44 + speech.count * 2)
        func add<T: FixedWidthInteger>(_ value: T) { withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) } }
        data.append(contentsOf: "RIFF".utf8); add(UInt32(36 + speech.count * 2)); data.append(contentsOf: "WAVEfmt ".utf8)
        add(UInt32(16)); add(UInt16(1)); add(UInt16(1)); add(UInt32(rate)); add(UInt32(rate * 2)); add(UInt16(2)); add(UInt16(16))
        data.append(contentsOf: "data".utf8); add(UInt32(speech.count * 2))
        for sample in speech { add(Int16(max(-1, min(1, sample)) * 32767)) }
        return data
    }

    /// Turned up or down to the target. Only the moments that would get too loud are turned up less, smoothly.
    static func leveled(_ speech: [Float], rate: Int) -> [Float] {
        // Next to nothing: turned up, it would only be noise.
        guard let level = level(speech, rate: rate), level > -50 else { return speech }
        let gain = pow(10, (target - level) / 20), length = max(1, rate / 100)
        /// What every 10 milliseconds can take, then a smooth line that never goes above it.
        let most: [Float] = pieces(of: speech, length: length).map { piece in
            let peak = piece.reduce(Float(0)) { max($0, abs($1)) }
            return peak * gain > ceiling ? ceiling / peak : gain
        }
        let lowest: [Float] = most.indices.map { near(most, $0, reach: 2).min() ?? gain }
        let smooth: [Float] = lowest.indices.map { index in
            let part = near(lowest, index, reach: 1)
            return part.reduce(0, +) / Float(part.count)
        }
        return speech.indices.map { index in
            let place = max(0, (Float(index) + 0.5) / Float(length) - 0.5), left = Int(place), right = min(left + 1, smooth.count - 1)
            return speech[index] * (smooth[left] + (smooth[right] - smooth[left]) * (place - Float(left)))
        }
    }

    /// The average of the parts that carry the speech: pieces of 50 milliseconds, down to 15 decibels below the loudest one.
    static func level(_ speech: [Float], rate: Int) -> Float? {
        let powers: [Float] = pieces(of: speech, length: max(1, rate / 20)).map { piece in
            piece.reduce(Float(0)) { $0 + $1 * $1 } / Float(piece.count)
        }
        guard let loudest = powers.max(), loudest > 0 else { return nil }
        let spoken = powers.filter { $0 > loudest * 0.0316 }
        return 10 * log10(spoken.reduce(0, +) / Float(spoken.count))
    }

    private static func pieces(of speech: [Float], length: Int) -> [ArraySlice<Float>] {
        stride(from: 0, to: speech.count, by: length).map { speech[$0..<min($0 + length, speech.count)] }
    }

    private static func near(_ list: [Float], _ index: Int, reach: Int) -> ArraySlice<Float> {
        list[max(0, index - reach)...min(list.count - 1, index + reach)]
    }
}
