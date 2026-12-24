import Foundation
import XCTest
@testable import FlekaCore

final class StreakWidgetTests: XCTestCase {
    var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }()

    /// A moment in December 2026; the 23rd is a Wednesday.
    func at(_ day: Int, _ hour: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
    }

    func look(_ snapshot: StreakSnapshot, _ day: Int, _ hour: Int) -> StreakWidget {
        StreakWidget(snapshot, now: at(day, hour), calendar: calendar)
    }

    func testMoodRisesThroughAnUnpractisedDay() {
        let snapshot = StreakSnapshot(streak: 4, lastPracticeDay: "2026-12-22", freezes: 0)
        XCTAssertEqual(look(snapshot, 23, 9).mood, .calm)
        XCTAssertEqual(look(snapshot, 23, 15).mood, .nudge)
        XCTAssertEqual(look(snapshot, 23, 20).mood, .urgent)
        XCTAssertEqual(look(snapshot, 23, 23).mood, .lastChance)
        XCTAssertEqual(look(snapshot, 23, 23).line, "Auuu! Save it!")
        XCTAssertEqual(look(snapshot, 23, 23).streak, 4)
        XCTAssertEqual(look(snapshot, 24, 9).mood, .asleep, "no freeze: the streak is gone the next morning")
        XCTAssertEqual(look(snapshot, 24, 9).streak, 0)
    }

    func testAFreezeCoversAMissedDay() {
        let snapshot = StreakSnapshot(streak: 4, lastPracticeDay: "2026-12-21", freezes: 1)
        XCTAssertEqual(look(snapshot, 23, 9).mood, .frozen)
        XCTAssertEqual(look(snapshot, 23, 9).streak, 4)
        XCTAssertEqual(look(snapshot, 23, 9).week.suffix(3).map(\.mark), [.done, .frozen, .open])
        XCTAssertEqual(look(snapshot, 23, 23).line, "Auuu! Save it!", "the one freeze is already spent on the 22nd")
        XCTAssertEqual(look(snapshot, 24, 9).streak, 0)

        let spare = StreakSnapshot(streak: 4, lastPracticeDay: "2026-12-22", freezes: 1)
        XCTAssertEqual(look(spare, 23, 23).line, "Save that freeze!")
    }

    func testPractisedTodayAndTheWeek() {
        let snapshot = StreakSnapshot(streak: 2, lastPracticeDay: "2026-12-23", freezes: 0,
                                      practisedDays: ["2026-12-19", "2026-12-22", "2026-12-23"])
        let widget = look(snapshot, 23, 23)
        XCTAssertEqual(widget.mood, .done)
        XCTAssertTrue(widget.practisedToday)
        XCTAssertEqual(widget.week.map(\.letter), ["S", "S", "M", "T", "W"])
        XCTAssertEqual(widget.week.map(\.mark), [.done, .missed, .missed, .done, .done])
    }

    func testSnapshotFromProgressAndBeforeTheFirstLesson() {
        var progress = CourseProgress()
        XCTAssertEqual(look(StreakSnapshot(progress), 23, 9).line, "Light a flame!")
        progress.finishLesson(chapterID: "ec02", step: 0, xp: 20, results: [:], now: at(23, 8), calendar: calendar)
        let snapshot = StreakSnapshot(progress)
        XCTAssertEqual(snapshot.practisedDays, ["2026-12-23"])
        XCTAssertEqual(look(snapshot, 23, 9).mood, .done)
        XCTAssertEqual(look(snapshot, 23, 9).streak, 1)
    }

    func testChangesComeAtTheMoodHoursAndMidnight() {
        XCTAssertEqual(StreakWidget.changes(after: at(23, 15), calendar: calendar, days: 2),
                       [at(23, 19), at(23, 22), at(24, 0), at(24, 14), at(24, 19), at(24, 22)])
    }
}
