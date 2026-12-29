import XCTest
@testable import FlekaCore

/// The grammar book: it arrives with the course, its links lead somewhere, and forms you haven't had yet are marked.
final class GrammarBookTests: XCTestCase {
    private func shipped() throws -> (GrammarBook, [Chapter]) {
        let folder = try XCTUnwrap(ContentFolder(at: ContentTests.chaptersURL.deletingLastPathComponent()))
        return (folder.grammar(), try folder.chapters())
    }

    func testTheBookIsComplete() throws {
        let (book, chapters) = try shipped()
        XCTAssertGreaterThan(book.topics.count, 15)
        XCTAssertEqual(Set(book.topics.map(\.id)).count, book.topics.count, "every page once")
        let points = Set(chapters.flatMap { $0.grammarPoints.map(\.id) })
        for topic in book.topics {
            XCTAssertFalse(topic.points.isEmpty, topic.id)
            XCTAssertTrue(points.isSuperset(of: topic.points), "\(topic.id) links to a point that isn't there")
            XCTAssertFalse(topic.tables.isEmpty && topic.rules.isEmpty, topic.id)
            for table in topic.tables {
                XCTAssertTrue(table.rows.allSatisfy { $0.count == table.head.count }, "\(topic.id): uneven table")
            }
        }
    }

    func testLinksFromLessons() throws {
        let (book, _) = try shipped()
        XCTAssertTrue(book.topics(for: "ec20.of").contains { $0.id == "endings" })
        XCTAssertTrue(book.topics(for: "ec24").contains { $0.id == "past" }, "a whole chapter")
        XCTAssertTrue(book.topics(for: "ec2").isEmpty, "ec2 isn't ec20")
    }

    func testFormsFromLaterChaptersAreMarked() throws {
        let (book, _) = try shipped()
        let table = try XCTUnwrap(book.topics.first { $0.id == "masculine" }?.tables.first)
        XCTAssertEqual(table.rows.map { $0[0].t }, ["N", "A", "G", "DL", "I"])
        XCTAssertFalse(table.rows[2][1].isKnown(at: 19))
        XCTAssertTrue(table.rows[2][1].isKnown(at: 20), "the genitive comes in EC 20")
        XCTAssertEqual(table.later(than: 30), [35, 36, 44])
        XCTAssertEqual(GrammarBook.names(of: [35, 36, 44]), "EC 35, 36 and 44")
        XCTAssertEqual(GrammarBook.names(of: [35]), "EC 35")
        XCTAssertEqual(GrammarBook.names(of: [35, 100]), "EC 35 and later")
        XCTAssertEqual(GrammarBook.names(of: [100]), "a later chapter")
    }

    func testWhatATapSays() {
        func spoken(_ text: String) -> String? { GrammarBook.Cell(t: text, ec: nil).spoken }
        XCTAssertEqual(spoken("grad**om**"), "gradom")
        XCTAssertEqual(spoken("nov**i** / nov**og**"), "novi")
        XCTAssertNil(spoken("**-om**"))
        XCTAssertNil(spoken("= N"))
    }

    func testAPackWithoutABook() {
        XCTAssertTrue(GrammarBook().topics.isEmpty)
        XCTAssertTrue(GrammarBook().topics(for: "ec20.of").isEmpty)
    }
}
