import Foundation
import XCTest
@testable import FlekaCore

final class CyrillicTests: XCTestCase {
    func testThirtyLettersEachOnce() {
        XCTAssertEqual(Cyrillic.letters.count, 30)
        XCTAssertEqual(Set(Cyrillic.letters.map(\.cyr)).count, 30)
        XCTAssertEqual(Set(Cyrillic.letters.map(\.latin)).count, 30)
    }

    func testWriting() {
        XCTAssertEqual(Cyrillic.write("ljubav"), "љубав")
        XCTAssertEqual(Cyrillic.write("Njemačka"), "Њемачка")
        XCTAssertEqual(Cyrillic.write("DŽEP"), "ЏЕП")
        XCTAssertEqual(Cyrillic.write("đak, ćuti!"), "ђак, ћути!")
        XCTAssertEqual(Cyrillic.write("injekcija"), "инјекција")
        XCTAssertEqual(Cyrillic.write("nadživjeti"), "надживјети")
        XCTAssertNil(Cyrillic.write("taxi"))
    }

    func testReadingCountsEveryHook() {
        let item = Cyrillic.Item(latin: "kuća", cyr: "кућа", en: "house", lemma: "kuća")
        XCTAssertTrue(item.isRead(as: " Kuća "))
        XCTAssertFalse(item.isRead(as: "kuca"))
        XCTAssertFalse(item.isRead(as: "kuča"))
    }

    func testEveryCourseWordCanBeWritten() throws {
        let words = try ContentTests.loadChapters().flatMap { $0.words ?? [] }
        for word in words { XCTAssertNotNil(Cyrillic.write(word.form), word.form) }
    }

    func testRoundsFromTheCourse() throws {
        let words = try ContentTests.loadChapters().flatMap { $0.words ?? [] }
        var random = SystemRandomNumberGenerator()
        for group in [1, 2, 3, 4, 5, nil] as [Int?] {
            for _ in 0..<20 {
                let steps = Cyrillic.round(group: group, words: words, seen: [], using: &random)
                let learned = Cyrillic.groups.filter { $0.id <= (group ?? 5) }.flatMap(\.letters)
                let allowed = Set(learned.flatMap { Array($0.cyr) })
                var letters = 0, reads = 0, writes = 0
                for step in steps {
                    switch step {
                    case let .letter(letter, options):
                        letters += 1
                        XCTAssertEqual(Set(options).count, 4)
                        XCTAssertTrue(options.contains(letter.latin))
                    case let .read(item):
                        reads += 1
                        XCTAssertTrue(item.cyr.lowercased().allSatisfy(allowed.contains), item.cyr)
                    case let .write(item, tiles):
                        writes += 1
                        var left = tiles
                        for character in item.cyr.lowercased() {
                            let index = try XCTUnwrap(left.firstIndex(of: String(character)), item.cyr)
                            left.remove(at: index)
                        }
                        XCTAssertTrue(tiles.allSatisfy { $0.allSatisfy(allowed.contains) }, item.cyr)
                    }
                }
                XCTAssertEqual(letters, Cyrillic.groups.first { $0.id == group }?.letters.count ?? 0)
                XCTAssertEqual(reads, group == nil ? 10 : 8)
                XCTAssertEqual(writes, group == nil ? 5 : 4)
            }
        }
    }

    func testEveryNewLetterTurnsUpInAWord() throws {
        let words = try ContentTests.loadChapters().flatMap { $0.words ?? [] }
        let items = Cyrillic.items(words)
        var random = SystemRandomNumberGenerator()
        for group in Cyrillic.groups {
            let steps = Cyrillic.round(group: group.id, words: words, seen: [], using: &random)
            let shown = steps.map { step -> String in
                switch step {
                case .letter: return ""
                case let .read(item), let .write(item, _): return item.cyr.lowercased()
                }
            }.joined()
            let earlier = Set(Cyrillic.groups.filter { $0.id <= group.id }.flatMap(\.letters).flatMap { Array($0.cyr) })
            for letter in group.letters {
                // Only if some course word has it among the letters learned by then.
                let possible = items.contains { $0.cyr.lowercased().contains(letter.cyr) && $0.cyr.lowercased().allSatisfy(earlier.contains) }
                if possible { XCTAssertTrue(shown.contains(letter.cyr), "group \(group.id): \(letter.cyr)") }
            }
        }
    }
}
