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

    /// The banners you can see, from the top.
    private func banners(_ app: XCUIApplication) -> [XCUIElement] {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Grammar for unit'")).allElementsBoundByIndex
            .filter { $0.frame.minY > 100 && $0.isHittable }.sorted { $0.frame.minY < $1.frame.minY }
    }

    /// Where a unit begins, two banners can be on screen: each opens its own unit.
    func testWhereAUnitBegins() {
        for (chapter, step, wanted) in [(10, 2, [10]), (20, 0, [19, 20]), (20, 3, [20]), (30, 0, [29, 30])] {
            for (index, want) in wanted.enumerated() {
                let app = start(chapter, step), shown = banners(app)
                print("BOOK unit start EC \(chapter) step \(step): banners \(shown.map { "\($0.label) at \(Int($0.frame.minY))" })")
                XCTAssertEqual(shown.count, wanted.count)
                guard shown.indices.contains(index) else { continue }
                shown[index].tap()
                check(app, "banner \(index + 1) at EC \(chapter) step \(step)", opensAt: want)
                app.terminate()
            }
        }
    }

    func testFlagAndTables() {
        let app = start(23, 5)
        for _ in 0..<3 { app.swipeDown(velocity: .fast) }
        sleep(2)
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Croatian, chapter'")).firstMatch.tap()
        check(app, "flag at EC 23, after scrolling away", opensAt: 23)
        app.segmentedControls.buttons["Tables"].tap()
        sleep(1)
        app.segmentedControls.buttons["Chapters"].tap()
        check(app, "back from the tables", opensAt: 23)
    }

    /// Scrolled elsewhere, the book opens what you're looking at.
    func testBookFollowsYourScrolling() {
        let app = start(28, 3)
        for round in 1...3 {
            app.swipeDown(velocity: .fast)
            sleep(2)
            let shown = banners(app), seen = Int(app.staticTexts["seen"].label.dropFirst(2)) ?? 0
            print("BOOK scroll \(round): towns \(towns(app).map { "EC \($0.number) at \(Int($0.y))" }), seen EC \(seen)")
            guard shown.count == 1 else { continue }
            shown[0].tap()
            check(app, "scroll \(round)", opensAt: seen)
            app.buttons["Done"].tap()
            sleep(1)
        }
    }
}
