import SwiftUI
import FlekaCore

/// The switch for the Supertonic voice in Settings, with its download.
struct SupertonicSection: View {
    @EnvironmentObject var speaker: Speaker
    @EnvironmentObject var voice: SupertonicVoice
    @AppStorage(Settings.supertonic) private var isOn = false

    var body: some View {
        Section {
            Toggle("Supertonic voice", isOn: $isOn)
                .onChange(of: isOn) { _, on in
                    if on { voice.start() } else { voice.pause() }
                }
            switch voice.state {
            case .missing:
                if isOn { Button("Download it, \(SupertonicVoice.megabytes) MB") { voice.start() } }
            case let .downloading(share):
                ProgressView(value: share) {
                    Text("Downloading, \(Int(share * Double(SupertonicVoice.megabytes))) of \(SupertonicVoice.megabytes) MB")
                }
            case .preparing:
                ProgressView { Text("Fitting it to this iPhone, which can take a minute") }
            case let .failed(reason):
                Text("The download stopped: \(reason)").foregroundStyle(Theme.redText)
                Button("Go on with the download") { voice.start() }
            case .ready:
                Button("Play “Stol je nov. Soba je jako lijepa!”") { speaker.say("Stol je nov. Soba je jako lijepa!", by: .ana) }
                if !isOn {
                    Button("Delete the download", role: .destructive) { voice.delete() }
                }
            }
        } header: {
            Text("Voice (trial)")
        } footer: {
            Text("More natural voices that run on this iPhone, a different one for every character. They need one download of \(SupertonicVoice.megabytes) MB; keep Fleka open meanwhile. After that they work offline. With the switch off, or until they're ready, you hear the iPhone's voice.")
        }
    }
}
