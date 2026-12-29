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

    /// Where the path stands after the start: the towns on screen, the step that's next, and the chapter the app takes for the one in the middle.
    func testWhereThePathStarts() {
        for (chapter, step) in [(10, 2), (17, 0), (23, 1), (23, 5), (28, 3), (31, 3), (35, 2)] {
            let app = start(chapter, step)
            for wait in [0, 3] {
                sleep(UInt32(wait))
                let next = app.buttons.matching(NSPredicate(format: "value == 'next'")).allElementsBoundByIndex.map { "\($0.label) at \(Int($0.frame.midY))" }
                let seen = app.staticTexts["seen"].exists ? app.staticTexts["seen"].label : "?"
                print("BOOK start EC \(chapter) step \(step), after \(2 + wait) s: towns \(towns(app).map { "EC \($0.number) at \(Int($0.y))" }), next: \(next), seen: \(seen), window \(Int(app.windows.firstMatch.frame.height))")
            }
            app.terminate()
        }
    }
}
