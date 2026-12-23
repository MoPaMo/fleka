import Foundation
import XCTest
@testable import FlekaCore

final class CastTests: XCTestCase {
    private typealias Frame = SpriteLoop.Frame

    func testLoopPlaysOnceThenCycles() {
        let loop = SpriteLoop(once: [Frame("a", 1), Frame("b", 0.5)], cycle: [Frame("c", 2), Frame("d", 1)])
        XCTAssertEqual([0, 0.9, 1, 1.4, 1.5, 3.4, 3.5, 4.4, 4.5, 6.6].map(loop.name(at:)), ["a", "a", "b", "b", "c", "c", "d", "d", "c", "d"])
        XCTAssertEqual(loop.change(after: 0), 1)
        XCTAssertEqual(loop.change(after: 1), 1.5)
        XCTAssertEqual(loop.change(after: 1.5), 3.5)
        XCTAssertEqual(loop.change(after: 4), 4.5)
        XCTAssertEqual(loop.change(after: 4.5), 6.5)
    }

    func testASingleDrawingStays() {
        let loop = SpriteLoop(once: [Frame("hop", 0.3)], cycle: [Frame("sit", 1)])
        XCTAssertEqual(loop.name(at: 100), "sit")
        XCTAssertEqual(loop.change(after: 0), 0.3)
        XCTAssertNil(loop.change(after: 0.3))
        XCTAssertNil(SpriteLoop(cycle: [Frame("sit", 1)]).change(after: 0))
    }

    /// Following change(after:) always gets somewhere, so the timeline that asks for it can't get stuck.
    func testChangesStepThroughEveryLoop() {
        for loop in Cast.allCases.flatMap(loops) + MascotMood.allCases.map(\.loop) {
            var time = 0.0
            for _ in 0..<200 {
                guard let next = loop.change(after: time) else { break }
                XCTAssertGreaterThan(next, time + 0.05)
                time = next
            }
        }
    }

    /// A frame without an image would leave a hole on the screen.
    func testEveryFrameIsDrawn() {
        let assets = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("App/Resources/Assets.xcassets")
        func check(_ image: String) {
            let path = assets.appendingPathComponent("\(image).imageset/Contents.json").path
            XCTAssertTrue(FileManager.default.fileExists(atPath: path), "\(image) isn't drawn")
        }
        for cast in Cast.allCases {
            for loop in loops(cast) { (loop.once + loop.cycle).forEach { check(cast.image($0.name)) } }
        }
        for mood in MascotMood.allCases { (mood.loop.once + mood.loop.cycle).forEach { check(mood.image($0.name)) } }
    }

    func testStillFramesWithReduceMotion() {
        let stills = [CastMood.neutral, .waiting, .thinking, .happy, .sad].map { Cast.ana.loop($0).still }
        XCTAssertEqual(stills, ["", "", "Think", "Happy", "Sad"])
        XCTAssertEqual(MascotMood.allCases.map(\.loop.still), MascotMood.allCases.map(\.rawValue))
    }

    func testStoriesFindTheirSpeakers() {
        XCTAssertEqual(Cast(who: "baka"), .baka)
        XCTAssertEqual(Cast(who: "fleka"), .fleka)
        XCTAssertEqual(Cast(who: "ivana"), .ivana)
        XCTAssertNil(Cast(who: nil))
        XCTAssertNil(Cast(who: "nobody"))
    }

    private func loops(_ cast: Cast) -> [SpriteLoop] {
        [.neutral, .waiting, .thinking, .happy, .sad].flatMap { mood in
            [cast.loop(mood), cast.loop(mood, talking: true), cast.loop(mood, fidgets: true)]
        }
    }
}
