import XCTest
@testable import FlekaCore

final class ProbeTests: XCTestCase {
    func testProbe() throws {
        let chapters = try ContentTests.loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        var hr: [String: String] = [:]
        for s in chapters.flatMap(\.sentences) { hr[s.id] = s.hr }
        let lessons = CurriculumTests.walk(seed: 21)
        for lesson in lessons where [3, 9, 15, 20, 27].contains(lesson.chapter.number) && [0, 2, 6, 7, 8].contains(lesson.index) && !lesson.step.isOptional {
            print("PROBE ## \(lesson.label) \(lesson.step.title)")
            for item in lesson.items {
                let points = (item.points ?? []).joined(separator: ",")
                print("PROBE \(item.phase).\(item.rank) \(item.kind) b\(item.part) [\(points)] \(hr[item.sentence ?? ""] ?? item.word ?? "")")
            }
        }
        var phase1: [Int: Int] = [:], sizes: [Int: Int] = [:], low: [String] = [], repeats = 0, turned: [String] = []
        for lesson in lessons {
            guard case let .learn(point) = lesson.step else { continue }
            let n = lesson.items.filter { $0.phase == 1 }.count
            phase1[n, default: 0] += 1
            sizes[lesson.items.count, default: 0] += 1
            if n < 3 { low.append("\(point.id)=\(n)") }
            let ids = lesson.items.map(\.sentence)
            for i in ids.indices.dropFirst() where ids[i] != nil && ids[i] == ids[i - 1] { repeats += 1 }
            for bite in 1...point.bites {
                let own = lesson.items.filter { $0.points?.first == point.id && $0.phase == 0 && $0.part == bite }
                if own.map(\.rank) != own.map(\.rank).sorted() { turned.append("\(point.id):" + own.map(\.kind).joined(separator: ">")) }
            }
        }
        print("PROBE whole", phase1.sorted { $0.key < $1.key }, "sizes", sizes.sorted { $0.key < $1.key }, "same sentence twice in a row", repeats)
        print("PROBE low", low)
        print("PROBE turned", turned)
    }
}
