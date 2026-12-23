import Foundation
import XCTest
@testable import FlekaCore

final class WalkPrint: XCTestCase {
    func testPrint() throws {
        let chapters = try ContentTests.loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        let lessons = CurriculumTests.walk(seed: 4)
        for lesson in lessons where lesson.chapter.number >= 10 {
            if case .story = lesson.step { continue }
            var kinds: [String: Int] = [:], sentences: [String: Int] = [:]
            for item in lesson.items { kinds[item.kind, default: 0] += 1; if let s = item.sentence { sentences[s, default: 0] += 1 } }
            var beside = 0
            for (a, b) in zip(lesson.items, lesson.items.dropFirst()) where a.sentence != nil && a.sentence == b.sentence { beside += 1 }
            var run = 1, longest = 1
            for (a, b) in zip(lesson.items, lesson.items.dropFirst()) { run = a.kind == b.kind ? run + 1 : 1; longest = max(longest, run) }
            let typed = lesson.items.filter { ["fill", "translate", "listen"].contains($0.kind) }.count
            print("STAT|\(lesson.label)|\(lesson.items.count)|typed \(typed)|same sentence \(sentences.values.filter { $0 > 1 }.reduce(0) { $0 + $1 - 1 }) beside \(beside)|run \(longest)|" + kinds.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value)" }.joined(separator: ", "))
            if [10, 22, 26, 30].contains(lesson.chapter.number) {
                for item in lesson.items {
                    print("ITEM|\(lesson.label)|\(item.kind)|\(item.prompt ?? "")|\(item.en ?? "")|\(item.hint ?? "")|\((item.options ?? item.tiles ?? item.pairs?.map { $0.joined(separator: "=") } ?? []).joined(separator: " / "))|\(item.answer ?? item.answers?.first ?? "")")
                }
            }
        }
        for word in vocabulary.pictures { print("PIC|\(word.name)|\(word.pic ?? "")") }
    }
}
