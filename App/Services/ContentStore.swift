import CryptoKit
import FlekaCore
import SwiftUI

/// The course: chapters, pictures and the audio manifest. They ship inside the app; newer ones come as a course pack
/// from GitHub, so a new chapter needs no app update.
@MainActor
final class ContentStore: ObservableObject {
    enum UpdateState: Equatable { case idle, checking, upToDate, ready, needsApp, failed }

    @Published private(set) var chapters: [Chapter] = []
    @Published private(set) var loadError: String?
    @Published private(set) var vocabulary = Vocabulary(chapters: [])
    @Published private(set) var updateState = UpdateState.idle
    /// A downloaded pack that waits until no lesson is open.
    @Published private(set) var pending: ContentFolder?
    /// Chapters that just arrived, for the note on the path.
    @Published var news: [Chapter] = []
    /// Every item, flagged ones included; `chapters` leaves those out.
    private(set) var allChapters: [Chapter] = []
    private(set) var analyzer = ErrorAnalyzer(chapters: [])
    /// Tables and rules to look things up.
    private(set) var grammar = GrammarBook()
    private var audioFiles: [String: String] = [:]
    private var folder: ContentFolder?
    private let pictures = NSCache<NSString, UIImage>()
    private let installer: ContentInstaller

    var version: Int { folder?.pack.version ?? 0 }

    init() {
        let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        installer = ContentInstaller(root: support.appendingPathComponent("Course", isDirectory: true),
                                     fetch: { try await ContentStore.download($0) },
                                     hash: { SHA256.hash(data: $0).map { String(format: "%02x", $0) }.joined() })
        load()
    }

    /// Uses the newest pack that can be read: a downloaded one, or the one inside the app.
    private func load() {
        let bundled = Bundle.main.resourceURL.flatMap(ContentFolder.init(at:))
        let folders = [installer.newest(), bundled].compactMap { $0 }.sorted { $0.pack.version > $1.pack.version }
        for candidate in folders {
            do {
                use(candidate, chapters: try candidate.chapters())
                loadError = nil
                installer.tidy(keeping: candidate)
                break
            } catch {
                loadError = "The course can't be read: \(error)"
            }
        }
        if folders.isEmpty { loadError = "The course is missing." }

        if let url = Bundle.main.url(forResource: "manifest", withExtension: "json", subdirectory: "audio"),
           let data = try? Data(contentsOf: url),
           let manifest = try? JSONDecoder().decode([String: AudioEntry].self, from: data) {
            audioFiles = manifest.mapValues(\.file)
        }
    }

    private func use(_ folder: ContentFolder, chapters loaded: [Chapter]) {
        self.folder = folder
        pictures.removeAllObjects()
        grammar = folder.grammar()
        allChapters = loaded
        chapters = loaded
        vocabulary = Vocabulary(chapters: loaded)
        analyzer = ErrorAnalyzer(chapters: loaded)
    }

    // MARK: - New chapters

    private static let lastCheck = "courseChecked"

    /// Looks for a newer course on GitHub, a few times a day at most unless you ask.
    func checkForUpdate(asked: Bool = false) async {
        let checked = Date(timeIntervalSince1970: UserDefaults.standard.double(forKey: Self.lastCheck))
        guard let folder, updateState != .checking, pending == nil, asked || Date().timeIntervalSince(checked) > 6 * 3600 else { return }
        updateState = .checking
        do {
            let outcome = try await installer.update(from: folder)
            UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: Self.lastCheck)
            switch outcome {
            case .upToDate: updateState = .upToDate
            case .needsApp: updateState = .needsApp
            case let .installed(new):
                pending = new
                updateState = .ready
            }
        } catch {
            // Nothing has changed on the phone; the next check tries again.
            updateState = .failed
        }
    }

    /// Switches to the downloaded course. Call it only while no lesson is open.
    func usePending() {
        guard let new = pending else { return }
        pending = nil
        guard let loaded = try? new.chapters() else { return updateState = .failed }
        let known = Set(allChapters.map(\.id))
        use(new, chapters: loaded)
        news = loaded.filter { !known.contains($0.id) }
        updateState = .upToDate
    }

    nonisolated private static func download(_ path: String) async throws -> Data {
        guard let url = URL(string: "https://raw.githubusercontent.com/MoPaMo/fleka/course/" + path) else { throw URLError(.badURL) }
        let request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 20)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        return data
    }

    // MARK: - Pictures, audio and flags

    func picture(_ name: String) -> UIImage? {
        if let known = pictures.object(forKey: name as NSString) { return known }
        guard let folder, let image = UIImage(contentsOfFile: folder.picture(name).path) else { return nil }
        pictures.setObject(image, forKey: name as NSString)
        return image
    }

    /// Takes flagged items out of practice, except those an update has fixed.
    func hide(_ flags: [ItemFlag]) {
        let open = flags.filter { !$0.isFixed(in: allChapters, lexicon: analyzer.lexicon) }
        chapters = allChapters.map { $0.hiding(open) }
    }

    /// Recorded audio for a sentence, if the pipeline has voiced it yet.
    func audioURL(for sentenceID: String?) -> URL? {
        guard let sentenceID, let file = audioFiles[sentenceID] else { return nil }
        let name = (file as NSString).deletingPathExtension
        return Bundle.main.url(forResource: name, withExtension: "mp3", subdirectory: "audio")
    }

    private struct AudioEntry: Decodable {
        let file: String
    }
}
