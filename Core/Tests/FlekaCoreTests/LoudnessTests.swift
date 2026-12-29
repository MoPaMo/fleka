import Foundation
import XCTest
@testable import FlekaCore

final class LoudnessTests: XCTestCase {
    private let rate = 22050

    /// Four syllables a second, as loud as asked, then a pause.
    private func speech(_ volume: Float, seconds: Double = 2, pause: Double = 0.5) -> [Float] {
        let sound = (0..<Int(seconds * Double(rate))).map { index -> Float in
            let time = Double(index) / Double(rate), syllable = abs(sin(.pi * 4 * time))
            return volume * Float(syllable * (sin(2 * .pi * 180 * time) + 0.4 * sin(2 * .pi * 900 * time)))
        }
        return sound + Array(repeating: 0, count: Int(pause * Double(rate)))
    }

    func testEveryVoiceComesOutEquallyLoud() throws {
        for volume: Float in [0.02, 0.1, 0.3, 0.7] {
            let level = try XCTUnwrap(Loudness.level(Loudness.leveled(speech(volume), rate: rate), rate: rate))
            XCTAssertEqual(level, Loudness.target, accuracy: 0.5, "volume \(volume)")
        }
    }

    func testPausesDontCount() throws {
        let short = try XCTUnwrap(Loudness.level(speech(0.2, pause: 0), rate: rate))
        let long = try XCTUnwrap(Loudness.level(speech(0.2, pause: 5), rate: rate))
        XCTAssertEqual(short, long, accuracy: 0.1)
    }

    /// A hard consonant can be far louder than the rest. It must not be cut off, nor make the whole sentence quiet.
    func testLoudMomentsStayBelowTheCeiling() throws {
        var sound = speech(0.05)
        for index in 9_000..<9_060 { sound[index] = index.isMultiple(of: 2) ? 0.7 : -0.7 }
        let leveled = Loudness.leveled(sound, rate: rate)
        XCTAssertLessThanOrEqual(leveled.map(abs).max() ?? 1, Loudness.ceiling + 0.0001)
        XCTAssertGreaterThan(leveled[20_000..<30_000].map(abs).max() ?? 0, 4 * (sound[20_000..<30_000].map(abs).max() ?? 1))
    }

    func testNothingToHear() {
        XCTAssertEqual(Loudness.leveled([], rate: rate), [])
        XCTAssertEqual(Loudness.leveled([0, 0, 0], rate: rate), [0, 0, 0])
        XCTAssertEqual(Loudness.leveled([0.0001, -0.0001], rate: rate), [0.0001, -0.0001])
        XCTAssertEqual(Loudness.wav([], rate: rate).count, 44)
    }

    func testFile() {
        let file = Loudness.wav(speech(0.2, seconds: 1, pause: 0), rate: rate)
        XCTAssertEqual(file.count, 44 + 2 * rate)
        XCTAssertEqual(String(decoding: file.prefix(4), as: UTF8.self), "RIFF")
        XCTAssertEqual(file[24..<28].reversed().reduce(0) { $0 << 8 | Int($1) }, rate)
        XCTAssertEqual(file[40..<44].reversed().reduce(0) { $0 << 8 | Int($1) }, 2 * rate)
    }
}
