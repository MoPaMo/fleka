import AVFoundation
import FlekaCore

/// The iPhone's own voice as a sound file. Reading aloud by itself it can't get any louder, not even with its volume at the top.
@MainActor
final class PhoneVoice {
    private let synthesizer = AVSpeechSynthesizer()
    private let spoken = NSCache<NSString, NSData>()
    /// False once a sentence didn't come at all. Then the voice reads aloud by itself, instead of waiting each time.
    private var works = true

    init() { spoken.totalCostLimit = 10_000_000 }

    static func utterance(_ text: String, voice: AVSpeechSynthesisVoice, slow: Bool) -> AVSpeechUtterance {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        let factor: Float = slow ? 0.7 : 0.95
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * factor
        return utterance
    }

    func wav(_ text: String, voice: AVSpeechSynthesisVoice, slow: Bool) async -> Data? {
        guard works, !text.isEmpty else { return nil }
        let key = "\(voice.identifier) \(slow) \(text)" as NSString
        if let known = spoken.object(forKey: key) { return known as Data }
        let speech: Taker.Speech? = await withCheckedContinuation { answer in
            let taker = Taker(answer)
            synthesizer.write(Self.utterance(text, voice: voice, slow: slow)) { taker.take($0) }
            // A sentence takes a twentieth of a second, the first one longer, while iOS loads the voice.
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) { if taker.giveUp() { self.works = false } }
        }
        guard let speech else { return nil }
        let wav = Loudness.wav(speech.samples, rate: speech.rate)
        spoken.setObject(wav as NSData, forKey: key, cost: wav.count)
        return wav
    }

    /// Collects the pieces a sentence comes in. An empty one is the end.
    private final class Taker: @unchecked Sendable {
        typealias Speech = (samples: [Float], rate: Int)
        private let lock = NSLock()
        private var answer: CheckedContinuation<Speech?, Never>?
        private var samples: [Float] = [], rate = 0

        init(_ answer: CheckedContinuation<Speech?, Never>) { self.answer = answer }

        func take(_ buffer: AVAudioBuffer) {
            lock.withLock {
                guard let piece = buffer as? AVAudioPCMBuffer, piece.frameLength > 1 else { return finish() }
                rate = Int(piece.format.sampleRate)
                let count = Int(piece.frameLength)
                if let sound = piece.floatChannelData {
                    samples += UnsafeBufferPointer(start: sound[0], count: count)
                } else if let sound = piece.int16ChannelData {
                    samples += UnsafeBufferPointer(start: sound[0], count: count).map { Float($0) / 32768 }
                }
            }
        }

        /// Whether it was still waiting.
        func giveUp() -> Bool {
            lock.withLock {
                guard answer != nil else { return false }
                samples = []
                finish()
                return true
            }
        }

        /// Silence counts as nothing, so that the voice tries it by itself.
        private func finish() {
            let isSilent = !samples.contains { abs($0) > 0.01 }
            answer?.resume(returning: isSilent ? nil : (samples: samples, rate: rate))
            answer = nil
        }
    }
}
