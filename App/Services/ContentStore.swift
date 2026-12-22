import Foundation
import FlekaCore

/// Loads the chapters and the audio manifest that ship inside the app bundle.
@MainActor
final class ContentStore: ObservableObject {
    @Published private(set) var chapters: [Chapter] = []
    @Published private(set) var loadError: String?
    @Published private(set) var vocabulary = Vocabulary(chapters: [])
    private(set) var analyzer = ErrorAnalyzer(chapters: [])
    private var audioFiles: [String: String] = [:]

    init() {
        load()
    }

    func load() {
        let urls = Bundle.main.urls(forResourcesWithExtension: "json", subdirectory: "chapters") ?? []
        var loaded: [Chapter] = []
        for url in urls {
            do {
                loaded.append(try JSONDecoder().decode(Chapter.self, from: Data(contentsOf: url)))
            } catch {
                loadError = "\(url.lastPathComponent): \(error)"
            }
        }
        chapters = loaded.sorted { $0.number < $1.number }
        vocabulary = Vocabulary(chapters: chapters)
        analyzer = ErrorAnalyzer(chapters: chapters)

        if let url = Bundle.main.url(forResource: "manifest", withExtension: "json", subdirectory: "audio"),
           let data = try? Data(contentsOf: url),
           let manifest = try? JSONDecoder().decode([String: AudioEntry].self, from: data) {
            audioFiles = manifest.mapValues(\.file)
        }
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
