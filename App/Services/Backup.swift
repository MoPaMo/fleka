import Foundation
import FlekaCore

/// Copies your progress into a folder you picked in Files, such as one in iCloud Drive: a file a day, and the last ten stay.
/// Unlike the progress on this iPhone, they survive a reinstall. A copy that holds more lessons than this iPhone is never touched:
/// it may be all that's left of them.
enum Backup {
    private static let bookmarkKey = "backupBookmark", folderKey = "backupFolder", dateKey = "backupDate", problemKey = "backupProblem"
    private static let queue = DispatchQueue(label: "com.mopamo.fleka.backup")
    private static let prefix = "Fleka progress ", kept = 10
    private static var defaults: UserDefaults { .standard }

    /// The folder's name, or nil while there is none.
    static var folder: String? { defaults.string(forKey: folderKey) }
    static var lastSaved: Date? { defaults.object(forKey: dateKey) as? Date }
    /// Why the last copy didn't work.
    static var problem: String? { defaults.string(forKey: problemKey) }

    /// "Fleka progress 2026-12-24.json": the names sort by day.
    static func fileName(_ day: String) -> String { prefix + day + ".json" }

    /// Remembers a folder picked in Files, with the right to write to it.
    static func use(_ folder: URL) throws {
        let scoped = folder.startAccessingSecurityScopedResource()
        defer { if scoped { folder.stopAccessingSecurityScopedResource() } }
        defaults.set(try folder.bookmarkData(options: .minimalBookmark), forKey: bookmarkKey)
        defaults.set(folder.lastPathComponent, forKey: folderKey)
        defaults.removeObject(forKey: problemKey)
    }

    /// Leaves the files where they are.
    static func stop() {
        for key in [bookmarkKey, folderKey, dateKey, problemKey] { defaults.removeObject(forKey: key) }
    }

    /// Saves in the background, since a folder in iCloud Drive may take a moment.
    static func save(_ data: Data, day: String, done: (@Sendable () -> Void)? = nil) {
        guard let bookmark = defaults.data(forKey: bookmarkKey) else { return }
        queue.async {
            do {
                try write(data, day: day, bookmark: bookmark)
                defaults.set(Date(), forKey: dateKey)
                defaults.removeObject(forKey: problemKey)
            } catch {
                defaults.set(error.localizedDescription, forKey: problemKey)
            }
            if let done { DispatchQueue.main.async(execute: done) }
        }
    }

    /// The newest copy in the folder; nil if there is none. One in iCloud Drive may have to be downloaded first.
    static func newest(done: @escaping @Sendable (Data?) -> Void) {
        guard let bookmark = defaults.data(forKey: bookmarkKey) else { return done(nil) }
        queue.async {
            let copy = try? inFolder(bookmark) { folder in copies(in: folder).lazy.compactMap(read).first }
            DispatchQueue.main.async { done(copy ?? nil) }
        }
    }

    private static func write(_ data: Data, day: String, bookmark: Data) throws {
        try inFolder(bookmark) { folder in
            let lessons = CourseProgress.lessons(in: data) ?? 0
            func holdsMore(_ file: URL) -> Bool { read(file).flatMap(CourseProgress.lessons(in:)).map { $0 > lessons } ?? false }
            var target = folder.appendingPathComponent(fileName(day))
            // After a reinstall, today's file may be from before it.
            if FileManager.default.fileExists(atPath: target.path), holdsMore(target) {
                target = folder.appendingPathComponent(fileName(day + " new"))
            }
            var refused: NSError?
            var failed: Error?
            NSFileCoordinator().coordinate(writingItemAt: target, options: .forReplacing, error: &refused) { file in
                do { try data.write(to: file, options: .atomic) } catch { failed = error }
            }
            if let problem = refused ?? failed { throw problem }
            for file in copies(in: folder).dropFirst(kept) where !holdsMore(file) { try? FileManager.default.removeItem(at: file) }
        }
    }

    private static func inFolder<T>(_ bookmark: Data, _ work: (URL) throws -> T) throws -> T {
        var isStale = false
        let folder = try URL(resolvingBookmarkData: bookmark, bookmarkDataIsStale: &isStale)
        guard folder.startAccessingSecurityScopedResource() else { throw CocoaError(.fileWriteNoPermission) }
        defer { folder.stopAccessingSecurityScopedResource() }
        if isStale, let fresh = try? folder.bookmarkData(options: .minimalBookmark) { defaults.set(fresh, forKey: bookmarkKey) }
        return try work(folder)
    }

    /// Fleka's files in the folder, the newest first.
    private static func copies(in folder: URL) -> [URL] {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        return files.filter { $0.lastPathComponent.hasPrefix(prefix) && $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    private static func read(_ file: URL) -> Data? {
        var data: Data?
        NSFileCoordinator().coordinate(readingItemAt: file, options: [], error: nil) { data = try? Data(contentsOf: $0) }
        return data
    }
}
