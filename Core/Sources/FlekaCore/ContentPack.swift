import Foundation

/// What a course pack holds: chapters, pictures and the grammar book, each with its fingerprint. Written by tools/content/build.py.
public struct ContentPack: Codable, Sendable, Equatable {
    public struct File: Codable, Sendable, Equatable {
        public let sha256: String
        public let size: Int
    }

    /// Packs with a higher format need a newer app.
    public static let supportedFormat = 3

    public let format: Int
    /// Goes up with every change.
    public let version: Int
    public let files: [String: File]

    /// Only plain names in the three known folders, and nothing huge: a pack can't write anywhere else.
    var isSafe: Bool {
        files.allSatisfy { path, file in
            let parts = path.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
            guard parts.count == 2, (1...5_000_000).contains(file.size) else { return false }
            let name = parts[1]
            let end = ["chapters": ".json", "pictures": ".png", "grammar": ".json"][parts[0]]
            guard let end, name.hasSuffix(end), name.count > end.count else { return false }
            return name.dropLast(end.count).allSatisfy { $0.isASCII && ($0.isLowercase || $0.isNumber || $0 == "-") }
        }
    }
}

/// A course pack on disk: the one inside the app, or one downloaded later.
public struct ContentFolder: Sendable, Equatable {
    public let url: URL
    public let pack: ContentPack

    public init?(at url: URL) {
        guard let data = try? Data(contentsOf: url.appendingPathComponent("pack.json")),
              let pack = try? JSONDecoder().decode(ContentPack.self, from: data),
              pack.format <= ContentPack.supportedFormat, pack.isSafe else { return nil }
        self.url = URL(fileURLWithPath: url.path, isDirectory: true)
        self.pack = pack
    }

    public func file(_ path: String) -> URL { url.appendingPathComponent(path) }

    public func picture(_ name: String) -> URL { file("pictures/\(name).png") }

    /// The grammar book; empty if the pack has none.
    public func grammar() -> GrammarBook {
        guard pack.files["grammar/book.json"] != nil, let data = try? Data(contentsOf: file("grammar/book.json")) else { return GrammarBook() }
        return (try? JSONDecoder().decode(GrammarBook.self, from: data)) ?? GrammarBook()
    }

    /// Every chapter in order. Throws if one can't be read or a number is missing.
    public func chapters() throws -> [Chapter] {
        let chapters = try pack.files.keys.filter { $0.hasPrefix("chapters/") }
            .map { try JSONDecoder().decode(Chapter.self, from: Data(contentsOf: file($0))).withSpokenItems() }
            .sorted { $0.number < $1.number }
        guard !chapters.isEmpty, chapters.enumerated().allSatisfy({ $1.number == $0 + 1 }) else { throw ContentInstaller.Failure.incomplete }
        return chapters
    }
}

/// Fetches a newer course pack: downloads what changed, checks every file, and only then puts the pack in place.
public struct ContentInstaller: Sendable {
    public enum Failure: Error, Equatable { case unsafe, damaged(String), incomplete }

    public enum Outcome: Sendable, Equatable {
        case upToDate
        case installed(ContentFolder)
        /// The new pack changes steps you may have done, or is in a newer format.
        case needsApp
    }

    let root: URL
    let fetch: @Sendable (String) async throws -> Data
    let hash: @Sendable (Data) -> String

    /// `root` is where packs are kept, `fetch` gets a file of the published pack, `hash` is SHA-256 in hex.
    public init(root: URL, fetch: @escaping @Sendable (String) async throws -> Data, hash: @escaping @Sendable (Data) -> String) {
        self.root = root
        self.fetch = fetch
        self.hash = hash
    }

    /// The newest downloaded pack.
    public func newest() -> ContentFolder? {
        let folders = (try? FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)) ?? []
        return folders.filter { Int($0.lastPathComponent) != nil }.compactMap(ContentFolder.init(at:)).max { $0.pack.version < $1.pack.version }
    }

    /// Removes everything but the pack in use.
    public func tidy(keeping current: ContentFolder?) {
        for folder in (try? FileManager.default.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)) ?? []
        where folder.lastPathComponent != current?.url.lastPathComponent || current?.url.deletingLastPathComponent().path != root.path {
            try? FileManager.default.removeItem(at: folder)
        }
    }

    public func update(from current: ContentFolder) async throws -> Outcome {
        let manifest = try await fetch("pack.json")
        // Read the format first: a later one may look different.
        struct Head: Decodable { let format: Int; let version: Int }
        let head = try JSONDecoder().decode(Head.self, from: manifest)
        guard head.version > current.pack.version else { return .upToDate }
        guard head.format <= ContentPack.supportedFormat else { return .needsApp }
        let pack = try JSONDecoder().decode(ContentPack.self, from: manifest)
        guard pack.isSafe else { throw Failure.unsafe }

        let files = FileManager.default
        let draft = root.appendingPathComponent("draft")
        try? files.removeItem(at: draft)
        for folder in ["chapters", "pictures", "grammar"] {
            try files.createDirectory(at: draft.appendingPathComponent(folder), withIntermediateDirectories: true)
        }
        defer { try? files.removeItem(at: draft) }
        for (path, file) in pack.files.sorted(by: { $0.key < $1.key }) {
            let target = draft.appendingPathComponent(path)
            if current.pack.files[path] == file, (try? files.copyItem(at: current.file(path), to: target)) != nil { continue }
            let data = try await fetch(path)
            guard data.count == file.size, hash(data) == file.sha256 else { throw Failure.damaged(path) }
            try data.write(to: target)
        }
        try manifest.write(to: draft.appendingPathComponent("pack.json"))

        guard let new = ContentFolder(at: draft) else { throw Failure.incomplete }
        guard ContentInstaller.fits(try new.chapters(), over: try current.chapters()) else { return .needsApp }
        let home = root.appendingPathComponent(String(pack.version))
        try? files.removeItem(at: home)
        try files.moveItem(at: draft, to: home)
        guard let installed = ContentFolder(at: home) else { throw Failure.incomplete }
        return .installed(installed)
    }

    /// Progress is saved as steps done per chapter, so the steps of chapters you have must stay the same.
    static func fits(_ new: [Chapter], over old: [Chapter]) -> Bool {
        func shape(_ chapter: Chapter) -> [String] { chapter.grammarPoints.map(\.id) + (chapter.phrases.map { [$0.point.id] } ?? []) }
        let steps = Dictionary(uniqueKeysWithValues: new.map { ($0.id, shape($0)) })
        return old.allSatisfy { steps[$0.id] == shape($0) }
    }
}
