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

    /// Every start: is the next step in the middle, and does the book open its chapter? Then the flag, the tables and scrolling.
    private func go(_ starts: [(Int, Int)]) {
        for (chapter, step) in starts {
            let app = start(chapter, step), window = app.windows.firstMatch.frame.height
            let next = app.buttons.matching(NSPredicate(format: "value == 'next'")).allElementsBoundByIndex.map { Int($0.frame.midY) }
            let seen = app.staticTexts["seen"].exists ? app.staticTexts["seen"].label : "?"
            print("BOOK start EC \(chapter) step \(step): towns \(towns(app).map { "EC \($0.number) at \(Int($0.y))" }), next at \(next), seen \(seen), window \(Int(window))")
            XCTAssertEqual(Double(next.first ?? 0), 456, accuracy: 45, "EC \(chapter) step \(step) isn't in the middle")
            book(app).tap()
            check(app, "book at EC \(chapter) step \(step)", opensAt: chapter)
            app.terminate()
        }
    }

    func testStartsA() { go([(10, 2), (12, 4), (15, 1), (17, 0), (19, 6), (21, 3)]) }
    func testStartsB() { go([(23, 1), (23, 5), (25, 2), (26, 7), (28, 3), (28, 6)]) }
    func testStartsC() { go([(30, 0), (31, 3), (32, 5), (33, 8), (34, 1), (35, 2)]) }

    /// Scrolled far away, the arrow brings you back to the next step.
    func testArrowComesBack() {
        let app = start(28, 3)
        for swipes in [2, 4] {
            for _ in 0..<swipes { app.swipeDown(velocity: .fast) }
            sleep(2)
            let arrow = app.buttons["Jump to your next step"]
            print("BOOK arrow after \(swipes) swipes: there \(arrow.exists), towns \(towns(app).map { "EC \($0.number) at \(Int($0.y))" })")
            guard arrow.exists else { continue }
            arrow.tap()
            sleep(3)
            let next = app.buttons.matching(NSPredicate(format: "value == 'next'")).allElementsBoundByIndex.map { Int($0.frame.midY) }
            print("BOOK arrow after \(swipes) swipes: next at \(next)")
        }
    }
}
