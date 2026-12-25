import SwiftUI
import FlekaCore

struct ChecksView: View {
    @EnvironmentObject var speaker: Speaker
    @StateObject var recognizer = SpeechRecognizer()

    var body: some View {
        NavigationStack {
            List {
                Section("Croatian voice (offline)") {
                    if let voice = speaker.croatianVoice {
                        Text("Voice: \(voice.name), \(Speaker.qualityName(voice.quality)) quality")
                        if voice.quality == .default {
                            Text("For a clearer voice, download a higher-quality Croatian voice under Settings → Accessibility → Spoken Content → Voices → Croatian, then reopen Fleka.")
                                .foregroundStyle(Theme.inkSoft)
                        }
                    } else {
                        Text("No Croatian voice on this iPhone yet. Download one under Settings → Accessibility → Spoken Content → Voices → Croatian.")
                            .foregroundStyle(Theme.redText)
                    }
                    Button("Play “Dobar dan, ja sam Fleka.”") {
                        speaker.say("Dobar dan, ja sam Fleka.", by: .fleka)
                    }
                    Button("Play it slowly") {
                        speaker.say("Dobar dan, ja sam Fleka.", by: .fleka, slow: true)
                    }
                }
                Section("Speech recognition (needs internet)") {
                    Button(recognizer.isListening ? "Stop" : "Tap, then say “Dobar dan”") {
                        Task {
                            if recognizer.isListening { recognizer.finish() } else { await recognizer.start() }
                        }
                    }
                    Text(recognizer.transcript.isEmpty ? "…" : recognizer.transcript)
                        .font(Theme.font(19, .medium, relativeTo: .title3))
                    switch recognizer.state {
                    case .denied:
                        Text("Allow microphone and speech recognition for Fleka in Settings.").foregroundStyle(Theme.redText)
                    case let .unavailable(message):
                        Text(message).foregroundStyle(Theme.redText)
                    default:
                        EmptyView()
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg.ignoresSafeArea())
            .tint(Theme.blue)
            .navigationTitle("Checks")
        }
        .onDisappear { recognizer.stop() }
    }
}
