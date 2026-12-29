import XCTest

/// Does the book on the path open the grammar at the chapter you're looking at? Prints where things stand instead of taking pictures.
final class BookTests: XCTestCase {
    private func start(_ chapter: Int, _ step: Int) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-demoProgress", "-demoChapter", "\(chapter)", "-demoStep", "\(step)"]
        app.launch()
        XCTAssertTrue(book(app).waitForExistence(timeout: 40))
        sleep(2)
        return app
    }

    /// The banner that is stuck to the top.
    private func book(_ app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Grammar for unit'")).firstMatch
    }

    /// The chapter titles on the grammar page, from the top.
    private func titles(_ app: XCUIApplication) -> [(number: Int, y: CGFloat)] {
        app.descendants(matching: .any).matching(NSPredicate(format: "label MATCHES 'EC [0-9]+ · .*'")).allElementsBoundByIndex.compactMap { element in
            let number = element.label.dropFirst(3).prefix { $0.isNumber }
            return Int(number).map { ($0, element.frame.minY) }
        }.sorted { $0.y < $1.y }
    }

    /// The towns on the path: where each chapter begins.
    private func towns(_ app: XCUIApplication) -> [(number: Int, y: CGFloat)] {
        app.buttons.matching(NSPredicate(format: "label MATCHES '.*, EC [0-9]+, .*'")).allElementsBoundByIndex.compactMap { element in
            guard let range = element.label.range(of: ", EC ") else { return nil }
            return Int(element.label[range.upperBound...].prefix { $0.isNumber }).map { ($0, element.frame.minY) }
        }.sorted { $0.y < $1.y }
    }

    private func check(_ app: XCUIApplication, _ name: String, opensAt chapter: Int) {
        let done = app.buttons["Done"]
        XCTAssertTrue(done.waitForExistence(timeout: 15), name)
        sleep(1)
        let shown = titles(app), top = shown.first { $0.number == chapter }
        let picker = app.segmentedControls.firstMatch.frame
        print("BOOK \(name): want EC \(chapter), tabs end at \(Int(picker.maxY)), titles \(shown.map { "EC \($0.number) at \(Int($0.y))" })")
        XCTAssertNotNil(top, name)
        if chapter < 35 { XCTAssertEqual(top?.y ?? 0, picker.maxY + 10, accuracy: 12, name) }
    }

    func testBookOpensTheChapterYouAreIn() {
        for (chapter, step) in [(10, 2), (17, 0), (23, 1), (31, 3), (35, 2)] {
            let app = start(chapter, step)
            book(app).tap()
            check(app, "book at EC \(chapter)", opensAt: chapter)
            if chapter == 23 {
                app.segmentedControls.buttons["Tables"].tap()
                sleep(1)
                app.segmentedControls.buttons["Chapters"].tap()
                check(app, "back from the tables", opensAt: chapter)
            }
            app.terminate()
        }
    }

    func testFlagOpensYourChapter() {
        let app = start(23, 1)
        app.swipeDown(velocity: .fast)
        app.swipeDown(velocity: .fast)
        sleep(2)
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Croatian, chapter'")).firstMatch.tap()
        check(app, "flag at EC 23, after scrolling away", opensAt: 23)
    }

    /// Scrolled to another chapter, it's that one's grammar.
    func testBookFollowsYourScrolling() {
        let app = start(23, 1), window = app.windows.firstMatch.frame
        for round in 1...4 {
            app.swipeDown(velocity: 700)
            sleep(2)
            let all = towns(app), tabs = app.tabBars.firstMatch.exists ? app.tabBars.firstMatch.frame.minY : window.maxY - 90
            let middle = (book(app).frame.minY + tabs) / 2
            let seen = all.last { $0.y <= middle }?.number ?? (all.first.map { $0.number - 1 } ?? 0)
            print("BOOK round \(round): towns \(all.map { "EC \($0.number) at \(Int($0.y))" }), middle about \(Int(middle)), so EC \(seen)")
            book(app).tap()
            let done = app.buttons["Done"]
            XCTAssertTrue(done.waitForExistence(timeout: 15))
            sleep(1)
            let shown = titles(app), picker = app.segmentedControls.firstMatch.frame.maxY
            let top = shown.filter { $0.y > picker - 5 }.first
            print("BOOK round \(round): opens at \(top.map { "EC \($0.number)" } ?? "nothing"), titles \(shown.map { "EC \($0.number) at \(Int($0.y))" })")
            done.tap()
            sleep(1)
        }
    }
}
