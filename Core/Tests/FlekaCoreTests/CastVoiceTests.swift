import XCTest
@testable import FlekaCore

final class CastVoiceTests: XCTestCase {
    /// Whoever is new and has no voice yet would sound like the narrator, which this notices too.
    func testNobodySharesAVoice() {
        let voices = Cast.allCases.map(\.voice) + [.narrator]
        XCTAssertEqual(Set(voices).count, voices.count)
        XCTAssertEqual(Set(CastVoice.cast.values).count, CastVoice.cast.count)
    }

    /// Below 80% of its own speed (the app asks for 85%), Supertonic now and then says a word twice.
    func testNobodySpeaksTooSlowly() {
        for (who, voice) in CastVoice.cast { XCTAssertLessThanOrEqual(voice.tone / voice.pace, 1.07, who) }
    }

    func testWomenSoundLikeWomen() {
        for cast in Cast.allCases { XCTAssertEqual(cast.voice.name.hasPrefix("F"), cast.isWoman, cast.name) }
    }
}
