import SwiftUI
import UniformTypeIdentifiers
import FlekaCore

struct SettingsView: View {
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var content: ContentStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Settings.sounds) private var sounds = true
    @AppStorage(Settings.haptics) private var haptics = true
    @AppStorage(Settings.speaking) private var speaking = true
    @AppStorage(Settings.listening) private var listening = true
    @AppStorage(Settings.remindersOn) private var remindersOn = false
    @State private var reminderTime = Settings.reminderDate
    @State private var showChecks = false
    @State private var showStartPoint = false
    @State private var importing = false
    @State private var pendingBackup: CourseProgress?
    @State private var confirmReset = false
    @State private var exportURL: URL?
    @State private var message: String?
    @State private var keyText = ""
    @State private var hasKey = GeminiGrader.hasKey

    var body: some View {
        NavigationStack {
            Form {
                Section("Daily goal") {
                    Picker("XP per day", selection: Binding(get: { store.progress.dailyGoal }, set: { store.setDailyGoal($0) })) {
                        Text("Casual · 10 XP · about 5 min").tag(10)
                        Text("Regular · 20 XP · about 10 min").tag(20)
                        Text("Serious · 30 XP · about 15 min").tag(30)
                        Text("Intense · 50 XP · about 25 min").tag(50)
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }

                Section {
                    Toggle("Daily reminder", isOn: $remindersOn)
                        .onChange(of: remindersOn) { _, on in
                            if on { Task { await enableReminders() } } else { reschedule() }
                        }
                    if remindersOn {
                        DatePicker("Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
                            .onChange(of: reminderTime) { _, date in
                                Settings.reminderDate = date
                                reschedule()
                            }
                    }
                } header: {
                    Text("Reminder")
                } footer: {
                    Text("One notification a day, skipped once you've practised.")
                }

                Section {
                    Toggle("Sound effects", isOn: $sounds)
                    Toggle("Haptics", isOn: $haptics)
                    Toggle("Listening exercises", isOn: $listening)
                    Toggle("Speaking exercises", isOn: $speaking)
                } header: {
                    Text("Lessons")
                } footer: {
                    Text("In a lesson, “Can't listen now” and “Can't speak now” pause those exercises for an hour instead.")
                }

                Section {
                    if hasKey {
                        Label("Gemini key saved on this iPhone", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(Theme.olive)
                        Button("Remove key", role: .destructive) {
                            Keychain.delete(account: GeminiGrader.keyAccount)
                            hasKey = false
                        }
                    } else {
                        SecureField("Paste your Gemini API key", text: $keyText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        Button("Save key") {
                            let key = keyText.trimmingCharacters(in: .whitespacesAndNewlines)
                            hasKey = Keychain.save(key, account: GeminiGrader.keyAccount)
                            keyText = ""
                        }
                        .disabled(keyText.trimmingCharacters(in: .whitespacesAndNewlines).count < 20)
                    }
                } header: {
                    Text("Writing feedback")
                } footer: {
                    Text("Writing tasks are checked by Gemini 3.1 Flash-Lite on Google's free tier. Create a key in Google AI Studio. The key is kept in this iPhone's Keychain and never leaves it except to call Gemini; what you write is sent to Google for checking.")
                }

                Section {
                    Button("Change where I start") { showStartPoint = true }
                    Button("Voice and speech check") { showChecks = true }
                } header: {
                    Text("Course")
                }

                Section {
                    if let exportURL {
                        ShareLink(item: exportURL) { Label("Export progress", systemImage: "square.and.arrow.up") }
                    }
                    Button { importing = true } label: { Label("Import progress", systemImage: "square.and.arrow.down") }
                    Button("Reset all progress", role: .destructive) { confirmReset = true }
                } header: {
                    Text("Backup")
                } footer: {
                    Text("Progress lives only on this iPhone. Export it before you reinstall Fleka, then import it again.")
                }

                Section("About") {
                    LabeledContent("Version", value: Self.version)
                    Link("Easy Croatian, the course Fleka follows", destination: URL(string: "https://www.easy-croatian.com/")!)
                    Link("Source code on GitHub", destination: URL(string: "https://github.com/MoPaMo/fleka")!)
                    Text("Fleka is an unofficial companion to Easy Croatian. Display type: Fraunces, under the SIL Open Font License.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.sand.ignoresSafeArea())
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .onAppear { exportURL = store.exportFile() }
        .sheet(isPresented: $showChecks) { ChecksView() }
        .sheet(isPresented: $showStartPoint) {
            StartPointView(chapters: content.chapters) { number in
                store.start(atChapter: number, chapters: content.chapters)
                showStartPoint = false
                message = number > 1 ? "EC 1 to \(number - 1) are marked as done. Your journey continues in \(Journey.stop(chapter: number).town)." : nil
            }
        }
        .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
            switch result {
            case let .success(file):
                do {
                    pendingBackup = try store.readBackup(at: file)
                } catch {
                    message = "That file isn't a Fleka progress file."
                }
            case .failure:
                break
            }
        }
        .alert("Replace your progress?", isPresented: Binding(get: { pendingBackup != nil }, set: { if !$0 { pendingBackup = nil } })) {
            Button("Replace", role: .destructive) {
                if let backup = pendingBackup { store.replace(with: backup) }
                pendingBackup = nil
            }
            Button("Cancel", role: .cancel) { pendingBackup = nil }
        } message: {
            if let backup = pendingBackup {
                Text("The file has \(backup.xp) XP, \(backup.lessonsDone) lessons and \(backup.stamps.count) stamps. Your current progress on this iPhone will be replaced.")
            }
        }
        .alert("Reset all progress?", isPresented: $confirmReset) {
            Button("Reset", role: .destructive) { store.reset() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("XP, streak, stamps, achievements and reviews are deleted. This can't be undone unless you exported a backup.")
        }
        .alert(message ?? "", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
            Button("OK", role: .cancel) {}
        }
    }

    static var version: String {
        let info = Bundle.main.infoDictionary
        let short = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        return "\(short) (\(build))"
    }

    private func enableReminders() async {
        if await Reminders.requestPermission() {
            reschedule()
        } else {
            remindersOn = false
            message = "Notifications are off for Fleka. Turn them on in the Settings app to get reminders."
        }
    }

    private func reschedule() {
        let chapters = content.chapters
        let next = chapters.first { store.progress.isUnlocked($0, in: chapters) && !store.progress.isDone($0) }
        Reminders.reschedule(progress: store.progress, nextTown: next.map { Journey.stop(chapter: $0.number).town })
    }
}

extension Settings {
    /// The reminder time as a Date today, for DatePicker.
    static var reminderDate: Date {
        get {
            let minutes = reminderTime
            return Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
        }
        set {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            reminderTime = (parts.hour ?? 19) * 60 + (parts.minute ?? 0)
        }
    }
}

/// Pick the chapter to continue from; everything before it counts as done.
struct StartPointView: View {
    let chapters: [Chapter]
    let choose: (Int) -> Void
    @State private var number = 1
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 18) {
                Text("Already read some of Easy Croatian? Pick the chapter you're on. Earlier chapters are marked as done, their grammar as learned and their towns as stamped.")
                    .font(Theme.rounded(.body, .medium))
                    .foregroundStyle(Theme.inkSoft)
                StartPointPicker(chapters: chapters, number: $number)
                Spacer()
                Button(number == 1 ? "Start at the beginning" : "Continue from EC \(number)") { choose(number) }
                    .buttonStyle(ChunkyButtonStyle())
            }
            .padding(20)
            .background(Theme.sand.ignoresSafeArea())
            .navigationTitle("Where to start")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
        }
    }
}

/// A stepper over the chapters, with the town and title of the one you pick.
struct StartPointPicker: View {
    let chapters: [Chapter]
    @Binding var number: Int

    var body: some View {
        let chapter = chapters.first { $0.number == number }
        HStack(spacing: 16) {
            StampView(stop: Journey.stop(chapter: number), chapter: number, unit: chapter?.unit ?? 1, collected: true, size: 84)
            VStack(alignment: .leading, spacing: 4) {
                Text("EC \(number)").font(Theme.rounded(.caption, .heavy)).foregroundStyle(Theme.sea)
                Text(Journey.stop(chapter: number).town).font(Theme.display(26)).foregroundStyle(Theme.ink)
                Text(chapter?.title ?? "").font(Theme.rounded(.subheadline, .semibold)).foregroundStyle(Theme.inkSoft)
                    .lineLimit(2)
                Stepper("Chapter \(number)", value: $number, in: 1...max(1, chapters.count))
                    .labelsHidden()
            }
        }
        .paperCard()
    }
}

// MARK: - Guidebook

struct GuidebookView: View {
    let chapters: [Chapter]
    @Environment(\.dismiss) private var dismiss
    @State private var point: GrammarPoint?
    @State private var pointChapter: Chapter?
    @State private var tipChapter: Chapter?

    var body: some View {
        NavigationStack {
            List {
                ForEach(chapters) { chapter in
                    Section {
                        ForEach(chapter.grammarPoints) { grammar in
                            Button {
                                pointChapter = chapter
                                point = grammar
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(grammar.title).font(Theme.rounded(.body, .semibold)).foregroundStyle(Theme.ink)
                                    if let rule = grammar.rule {
                                        Text(rule).font(Theme.rounded(.footnote, .regular)).foregroundStyle(Theme.inkSoft)
                                    }
                                }
                            }
                        }
                        if chapter.tip != nil {
                            Button("Chapter summary") { tipChapter = chapter }
                                .font(Theme.rounded(.subheadline, .bold))
                        }
                    } header: {
                        Text("\(Journey.stop(chapter: chapter.number).town) · EC \(chapter.number) · \(chapter.title)")
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.sand.ignoresSafeArea())
            .navigationTitle("Guidebook")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .sheet(item: $point) { grammar in
            TeachView(point: grammar, sentence: { id in pointChapter?.sentence(id) }, isReview: true) { point = nil }
        }
        .sheet(item: $tipChapter) { chapter in
            if let tip = chapter.tip { TipView(tip: tip, chapter: chapter) }
        }
    }
}
