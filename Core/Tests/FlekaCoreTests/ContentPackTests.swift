import Foundation
import XCTest
@testable import FlekaCore

/// Course packs: a new chapter arrives, damaged or unfitting packs change nothing. And the pictures in them.
final class ContentPackTests: XCTestCase {
    /// Stands in for GitHub and counts what was asked for.
    private actor Server {
        var files: [String: Data]
        private(set) var asked: [String] = []
        init(_ files: [String: Data]) { self.files = files }
        func get(_ path: String) throws -> Data {
            asked.append(path)
            guard let data = files[path] else { throw URLError(.fileDoesNotExist) }
            return data
        }
    }

    private static let contentURL = ContentTests.chaptersURL.deletingLastPathComponent()
    private static let hash: @Sendable (Data) -> String = { data in
        String(data.reduce(UInt64(14_695_981_039_346_656_037)) { ($0 ^ UInt64($1)) &* 1_099_511_628_211 }, radix: 16)
    }
    private var folder = URL(fileURLWithPath: NSTemporaryDirectory())

    override func setUpWithError() throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("packs-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDown() { try? FileManager.default.removeItem(at: folder) }

    private func chapter(_ number: Int, points: [String] = ["one", "two"], title: String = "Title") -> Data {
        let id = String(format: "ec%02d", number)
        let list = points.map { "{\"id\": \"\(id).\($0)\", \"title\": \"\($0)\"}" }.joined(separator: ",")
        return Data("""
        {"id": "\(id)", "number": \(number), "title": "\(title)", "unit": 1, "unitName": "U", "grammarPoints": [\(list)],
         "sentences": [], "exercises": []}
        """.utf8)
    }

    private func pack(_ version: Int, format: Int = 1, _ files: [String: Data]) throws -> [String: Data] {
        let list = files.mapValues { ContentPack.File(sha256: Self.hash($0), size: $0.count) }
        var out = files
        out["pack.json"] = try JSONEncoder().encode(ContentPack(format: format, version: version, files: list))
        return out
    }

    private func onDisk(_ files: [String: Data]) throws -> ContentFolder {
        let home = folder.appendingPathComponent("app")
        for (path, data) in files {
            let url = home.appendingPathComponent(path)
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try data.write(to: url)
        }
        return try XCTUnwrap(ContentFolder(at: home))
    }

    private func installer(_ server: Server) -> ContentInstaller {
        ContentInstaller(root: folder.appendingPathComponent("Course"), fetch: { try await server.get($0) }, hash: Self.hash)
    }

    private var first: [String: Data] { ["chapters/ec01.json": chapter(1), "pictures/dog-face.png": Data([1, 2, 3])] }

    func testANewChapterArrivesAndOnlyChangesAreDownloaded() async throws {
        let app = try onDisk(try pack(1, first))
        var next = first
        next["chapters/ec02.json"] = chapter(2)
        next["pictures/key.png"] = Data([9])
        let server = Server(try pack(2, next))
        let installer = installer(server)
        guard case let .installed(new) = try await installer.update(from: app) else { return XCTFail("not installed") }
        XCTAssertEqual(try new.chapters().map(\.id), ["ec01", "ec02"])
        XCTAssertEqual(try Data(contentsOf: new.picture("dog-face")), Data([1, 2, 3]), "kept from the app")
        let asked = await server.asked
        XCTAssertEqual(asked, ["pack.json", "chapters/ec02.json", "pictures/key.png"])
        XCTAssertEqual(installer.newest(), new)
        let again = try await installer.update(from: new)
        XCTAssertEqual(again, .upToDate)
        installer.tidy(keeping: new)
        XCTAssertEqual(installer.newest(), new)
        installer.tidy(keeping: app)
        XCTAssertNil(installer.newest(), "a newer app brings its own course")
    }

    func testADamagedFileChangesNothing() async throws {
        let app = try onDisk(try pack(1, first))
        var files = try pack(2, first.merging(["chapters/ec02.json": chapter(2)]) { $1 })
        files["chapters/ec02.json"] = chapter(2, title: "Tampered")
        let installer = installer(Server(files))
        do {
            _ = try await installer.update(from: app)
            XCTFail("installed a damaged file")
        } catch {
            XCTAssertEqual(error as? ContentInstaller.Failure, .damaged("chapters/ec02.json"))
        }
        XCTAssertNil(installer.newest())
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.appendingPathComponent("Course/draft").path))
    }

    func testPacksThatNeedANewerAppAreLeftAlone() async throws {
        let app = try onDisk(try pack(1, first))
        let moved = try pack(2, ["chapters/ec01.json": chapter(1, points: ["two", "one"])])
        let outcome = try await installer(Server(moved)).update(from: app)
        XCTAssertEqual(outcome, .needsApp, "steps of a chapter you may have done were moved")
        let later = Data("{\"format\": 99, \"version\": 3, \"files\": \"something else\"}".utf8)
        let format = try await installer(Server(["pack.json": later])).update(from: app)
        XCTAssertEqual(format, .needsApp)
        let gap = try pack(2, first.merging(["chapters/ec03.json": chapter(3)]) { $1 })
        do {
            _ = try await installer(Server(gap)).update(from: app)
            XCTFail("a chapter is missing")
        } catch { XCTAssertEqual(error as? ContentInstaller.Failure, .incomplete) }
    }

    func testAPackCantWriteElsewhere() {
        for path in ["../chapters.json", "chapters/../x.json", "chapters/.json", "pictures/a.json", "grammar/a.png", "chapters/a/b.json", "x.json", "/chapters/a.json"] {
            XCTAssertFalse(ContentPack(format: 1, version: 1, files: [path: .init(sha256: "", size: 1)]).isSafe, path)
        }
        XCTAssertTrue(ContentPack(format: 1, version: 1, files: ["pictures/t-shirt.png": .init(sha256: "", size: 1)]).isSafe)
    }

    func testTheShippedCourseIsAPack() throws {
        let shipped = try XCTUnwrap(ContentFolder(at: Self.contentURL))
        let chapters = try shipped.chapters()
        XCTAssertEqual(chapters, try ContentTests.loadChapters())
        XCTAssertEqual(chapters.map { $0.withSpokenItems() }, chapters, "added once")
        XCTAssertTrue(chapters.dropFirst().allSatisfy { chapter in
            [.fill, .heard, .say].allSatisfy { kind in chapter.exercises.contains { $0.type == kind } }
        })
        XCTAssertEqual(shipped.pack.format, ContentPack.supportedFormat)
        let words = try shipped.chapters().flatMap { $0.words ?? [] }
        for name in Set(words.compactMap(\.pic)) {
            XCTAssertNotNil(shipped.pack.files["pictures/\(name).png"], "no picture \(name)")
        }
        for chapter in chapters {
            guard let story = chapter.story else { continue }
            for name in [story.scene, story.ending] {
                let name = try XCTUnwrap(name, "\(chapter.id) has no pictures")
                XCTAssertNotNil(shipped.pack.files["pictures/\(name).png"], "no picture \(name)")
            }
        }
    }

    func testAPictureQuestionIsAboutOneWord() throws {
        let chapters = try ContentTests.loadChapters()
        let vocabulary = Vocabulary(chapters: chapters)
        let analyzer = ErrorAnalyzer(chapters: chapters)
        XCTAssertGreaterThan(vocabulary.pictures.count, 60)
        var generator = SeededGenerator(seed: 3)
        for word in vocabulary.pictures {
            for naming in [false, true] {
                let question = try XCTUnwrap(LessonPlanner.pictureQuestion(word, naming: naming, known: vocabulary.pictures, all: vocabulary.pictures,
                                                                           using: &generator), word.lemma)
                XCTAssertEqual(vocabulary.pictured(in: question), word)
                XCTAssertEqual(question.prompt, question.answer == word.name ? word.pic : word.name)
                let options = try XCTUnwrap(question.options)
                XCTAssertEqual(Set(options).count, 4, question.id)
                XCTAssertTrue(options.contains(try XCTUnwrap(question.answer)), question.id)
                for other in vocabulary.pictures where other.lemma != word.lemma && other.looksLike(word) {
                    XCTAssertFalse(options.contains(other.name) || options.contains(other.pic ?? ""), "\(question.id): \(other.lemma) looks the same")
                }
                XCTAssertEqual(analyzer.tested(question), [SpotKey.word(word.lemma).raw])
            }
        }
        // With few words of its kind known, the pictures are the options: words you haven't met would give it away.
        let dog = try XCTUnwrap(vocabulary.pictures.first { $0.lemma == "pas" })
        let early = try XCTUnwrap(LessonPlanner.pictureQuestion(dog, naming: true, known: [dog], all: vocabulary.pictures, using: &generator))
        XCTAssertEqual(early.prompt, "pas")

        let missed = Attempt(exercise: early, right: false, findings: analyzer.findings(for: early, typed: nil, result: nil, known: []))
        XCTAssertTrue(Blame.results([missed]).isEmpty, "no grammar rule is rated")
        var progress = CourseProgress()
        var summary = LessonSummary(xp: 5)
        summary.attempts = [missed]
        progress.finish(summary, now: Date())
        XCTAssertEqual(Array(progress.lookups.keys), ["pas"], "it joins your words")
        XCTAssertNotNil(progress.lookedUpWords(chapters: chapters).first?.sentence, "with an example")
    }

    func testAtMostOnePictureALesson() {
        let lessons = CurriculumTests.walk(seed: 5)
        for lesson in lessons { XCTAssertLessThanOrEqual(lesson.items.filter { $0.type == .picture }.count, 1, lesson.label) }
        XCTAssertGreaterThan(lessons.filter { $0.items.contains { $0.type == .picture } }.count, 60, "pictures are common")
    }
}
