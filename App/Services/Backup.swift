import Foundation

/// Copies your progress into a folder you picked in Files, such as one in iCloud Drive: a file a day, and the last ten stay.
/// Unlike the progress on this iPhone, they survive a reinstall.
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

    private static func write(_ data: Data, day: String, bookmark: Data) throws {
        var isStale = false
        let folder = try URL(resolvingBookmarkData: bookmark, bookmarkDataIsStale: &isStale)
        guard folder.startAccessingSecurityScopedResource() else { throw CocoaError(.fileWriteNoPermission) }
        defer { folder.stopAccessingSecurityScopedResource() }
        if isStale, let fresh = try? folder.bookmarkData(options: .minimalBookmark) { defaults.set(fresh, forKey: bookmarkKey) }

        var refused: NSError?
        var failed: Error?
        NSFileCoordinator().coordinate(writingItemAt: folder.appendingPathComponent(fileName(day)), options: .forReplacing, error: &refused) { file in
            do { try data.write(to: file, options: .atomic) } catch { failed = error }
        }
        if let problem = refused ?? failed { throw problem }

        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        let old = files.filter { $0.lastPathComponent.hasPrefix(prefix) && $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }.dropFirst(kept)
        for file in old { try? FileManager.default.removeItem(at: file) }
    }
}
