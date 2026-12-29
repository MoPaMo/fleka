import AVFoundation
import FlekaCore

// The app's own PhoneVoice: does it give a file for each sentence, how fast, and at which loudness?
@main struct Main {
    @MainActor static func main() async throws {
        setvbuf(stdout, nil, _IONBF, 0)
        let out = URL(fileURLWithPath: CommandLine.arguments[1])
        try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        guard let voice = AVSpeechSynthesisVoice.speechVoices().first(where: { $0.language.lowercased().hasPrefix("hr") }) else { return print("no Croatian voice") }
        let phone = PhoneVoice()
        let lines = [
            ("a", "Dobar dan, ja sam Fleka."), ("b", "Kuća je velika i stara."), ("c", "Vlak dolazi svaki dan. Točno u ponoć."),
            ("d", "Umorna sam i gladna sam."), ("e", "Hvala na knjizi! A gdje je kolač?"), ("f", "mačka"), ("g", "Ne vidim ga."),
            ("h", "Želim ovu."), ("i", "Jučer sam bila u gradu s bratom, ali nismo kupili ništa."), ("j", "noć"),
        ]
        func say(_ name: String, _ text: String, slow: Bool = false) async throws {
            let start = Date(), wav = await phone.wav(text, voice: voice, slow: slow)
            print(String(format: "%@: %d bytes after %.3f s", name, wav?.count ?? -1, Date().timeIntervalSince(start)))
            if let wav {
                try wav.write(to: out.appendingPathComponent(name + ".wav"))
                let player = try AVAudioPlayer(data: wav)
                print(String(format: "   plays %.2f s", player.duration))
            }
        }
        for (name, text) in lines { try await say(name, text) }
        try await say("c-again", lines[2].1)
        try await say("c-slow", lines[2].1, slow: true)
        // Three quick taps.
        async let one = phone.wav("Prva rečenica je dosta duga, zar ne?", voice: voice, slow: false)
        async let two = phone.wav("Druga.", voice: voice, slow: false)
        async let three = phone.wav("Treća rečenica.", voice: voice, slow: false)
        let sizes = await [one, two, three].map { $0?.count ?? -1 }
        print("three at once: \(sizes)")
        // Nothing to say: must come back, and not break the voice for the rest.
        let start = Date(), empty = await phone.wav("…", voice: voice, slow: false)
        print(String(format: "only dots: %d bytes after %.3f s", empty?.count ?? -1, Date().timeIntervalSince(start)))
        try await say("a-after-dots", lines[0].1)
    }
}
