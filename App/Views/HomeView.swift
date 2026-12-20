import SwiftUI
import FlekaCore

struct HomeView: View {
    @EnvironmentObject var content: ContentStore
    @AppStorage("xp") var xp = 0
    @AppStorage("streak") var streak = 0
    @State var activeChapter: Chapter?
    @State var showChecks = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HStack {
                    Label("\(streak)", systemImage: "flame.fill").foregroundStyle(Theme.flame)
                    Spacer()
                    Label("\(xp) XP", systemImage: "star.fill").foregroundStyle(Theme.sun)
                }
                .font(Theme.rounded(.headline))

                Mascot().frame(height: 190).padding(.top, 12)
                Text("Bok! Ja sam Fleka.").font(Theme.rounded(.largeTitle))
                Text("Phase 0 build: one sample lesson, plus checks for the Croatian voice and speech recognition.")
                    .font(Theme.rounded(.subheadline, .medium))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                ForEach(content.chapters) { chapter in
                    Button {
                        activeChapter = chapter
                    } label: {
                        Label("Start: \(chapter.title)", systemImage: "play.fill")
                    }
                    .buttonStyle(ChunkyButtonStyle(fill: Theme.green, edge: Theme.greenDark))
                }

                Button {
                    showChecks = true
                } label: {
                    Label("Voice and speech check", systemImage: "waveform")
                }
                .buttonStyle(ChunkyButtonStyle())

                if let error = content.loadError {
                    Text(error).font(.footnote).foregroundStyle(Theme.red)
                }
            }
            .padding(24)
        }
        .fullScreenCover(item: $activeChapter) { chapter in
            LessonView(chapter: chapter)
        }
        .sheet(isPresented: $showChecks) {
            ChecksView()
        }
        .onAppear {
            // CI screenshots: launch with -screenshotLesson to open the first lesson.
            if ProcessInfo.processInfo.arguments.contains("-screenshotLesson") {
                activeChapter = content.chapters.first
            }
        }
    }
}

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
                                .foregroundStyle(.secondary)
                        }
                    } else {
                        Text("No Croatian voice on this iPhone yet. Download one under Settings → Accessibility → Spoken Content → Voices → Croatian.")
                            .foregroundStyle(Theme.red)
                    }
                    Button("Play “Dobar dan, ja sam Fleka.”") {
                        speaker.say("Dobar dan, ja sam Fleka.")
                    }
                    Button("Play it slowly") {
                        speaker.say("Dobar dan, ja sam Fleka.", slow: true)
                    }
                }
                Section("Speech recognition (needs internet)") {
                    Button(recognizer.isListening ? "Stop" : "Tap, then say “Dobar dan”") {
                        Task {
                            if recognizer.isListening { recognizer.finish() } else { await recognizer.start() }
                        }
                    }
                    Text(recognizer.transcript.isEmpty ? "…" : recognizer.transcript)
                        .font(Theme.rounded(.title3, .medium))
                    switch recognizer.state {
                    case .denied:
                        Text("Allow microphone and speech recognition for Fleka in Settings.").foregroundStyle(Theme.red)
                    case let .unavailable(message):
                        Text(message).foregroundStyle(Theme.red)
                    default:
                        EmptyView()
                    }
                }
            }
            .navigationTitle("Checks")
        }
        .onDisappear { recognizer.stop() }
    }
}
