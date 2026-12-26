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
    @AppStorage(Settings.german) private var german = true
    @AppStorage(Settings.storyPictures) private var storyPictures = false
    @AppStorage(Settings.remindersOn) private var remindersOn = false
    @State private var reminderTime = Settings.reminderDate
    @State private var showChecks = false
    @State private var showFlags = ProcessInfo.processInfo.arguments.contains("-showFlags")
    @State private var importing = false
    /// The file browser is open for a backup folder, not for a progress file.
    @State private var pickingFolder = false
    @State private var backupFolder = Backup.folder
    @State private var backupState = SettingsView.backupState()
    @State private var pendingBackup: CourseProgress?
    @State private var confirmReset = false
    @State private var exportURL: URL?
    @State private var message: String?
    @State private var keyText = ""
    @State private var hasKey = GeminiGrader.hasKey

    private var courseState: String {
        switch content.updateState {
        case .idle: return ""
        case .checking: return "Checking…"
        case .upToDate: return "Up to date"
        case .ready: return "Ready"
        case .needsApp: return "Update Fleka first"
        case .failed: return "Couldn't check"
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Daily goal") {
                    Picker("XP per day", selection: Binding(get: { store.progress.dailyGoal }, set: { store.setDailyGoal($0) })) {
                        ForEach(GoalOption.all) { option in
                            Text("\(option.name) · \(option.id) XP · \(option.time)").tag(option.id)
                        }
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
                    Toggle("Compare with German", isOn: $german)
                } header: {
                    Text("Lessons")
                } footer: {
                    Text("In a lesson, “Can't listen now” and “Can't speak now” pause those exercises for an hour instead.")
                }

                IconSection()

                Section {
                    Toggle("Pictures in stories", isOn: $storyPictures)
                } header: {
                    Text("Stories (trial)")
                } footer: {
                    Text("One picture before a story and one after its last question. They can give away some of what happens.")
                }

                SupertonicSection()

                Section {
                    if hasKey {
                        Label("Gemini key saved on this iPhone", systemImage: "checkmark.seal.fill")
                            .foregroundStyle(Theme.greenText)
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
                    Text("Writing and talking")
                } footer: {
                    Text("Gemini 3.1 Flash-Lite checks what you write, speaks for Grandma and explains your mistakes, on Google's free tier. Create a key in Google AI Studio. The key is kept in this iPhone's Keychain and never leaves it except to call Gemini; your answers are sent to Google, with the list of words you've met.")
                }

                Section {
                    LabeledContent("Chapters", value: "EC 1–\(content.allChapters.last?.number ?? 0)")
                    Button { Task { await content.checkForUpdate(asked: true) } } label: {
                        LabeledContent {
                            Text(courseState)
                        } label: {
                            Text("Check for new chapters").foregroundStyle(Theme.blueText)
                        }
                    }
                    .disabled(content.updateState == .checking)
                    Button("Voice and speech check") { showChecks = true }
                    NavigationLink {
                        FlagsView()
                    } label: {
                        LabeledContent("Flagged items", value: "\(store.progress.flags.count)")
                    }
                } header: {
                    Text("Course")
                } footer: {
                    Text("New chapters download by themselves. To skip ahead, tap a locked step on the path and take its test. Seen a wrong sentence? Tap the flag next to the result in a lesson.")
                }

                Section {
                    if let backupFolder {
                        LabeledContent("Backup folder", value: backupFolder)
                        LabeledContent("Last copy", value: backupState)
                        Button("Stop the backup") {
                            Backup.stop()
                            self.backupFolder = nil
                        }
                    } else {
                        Button {
                            pickingFolder = true
                            importing = true
                        } label: {
                            Label("Back up after every lesson", systemImage: "folder.badge.plus")
                        }
                    }
                    if let exportURL {
                        ShareLink(item: exportURL) { Label("Export progress", systemImage: "square.and.arrow.up") }
                    }
                    Button {
                        pickingFolder = false
                        importing = true
                    } label: {
                        Label("Import progress", systemImage: "square.and.arrow.down")
                    }
                    Button("Reset all progress", role: .destructive) { confirmReset = true }
                } header: {
                    Text("Backup")
                } footer: {
                    Text(backupFolder == nil
                         ? "Your progress is only on this iPhone, and a reinstall deletes it. Pick a folder once, for example in iCloud Drive, and Fleka saves a copy there after every lesson."
                         : "After a reinstall, pick this folder again and Fleka offers you the newest copy. The last ten days you practised are kept.")
                }

                Section("About") {
                    LabeledContent("Version", value: "\(Self.version), course \(content.version)")
                    Link("Easy Croatian, the course Fleka follows", destination: URL(string: "https://www.easy-croatian.com/")!)
                    Link("Source code on GitHub", destination: URL(string: "https://github.com/MoPaMo/fleka")!)
                    Text("Fleka is an unofficial companion to Easy Croatian. Fleka and the rest of the cast are drawn for this app.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg.ignoresSafeArea())
            .tint(Theme.blue)
            .font(Theme.font(17, .medium, relativeTo: .body))
            .navigationTitle("Settings")
            .navigationDestination(isPresented: $showFlags) { FlagsView() }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .onAppear { exportURL = store.exportFile() }
        .onChange(of: store.progress.flags) { _, flags in content.hide(flags) }
        .sheet(isPresented: $showChecks) { ChecksView() }
        .fileImporter(isPresented: $importing, allowedContentTypes: pickingFolder ? [.folder] : [.json]) { result in
            switch result {
            case let .success(folder) where pickingFolder:
                do {
                    try Backup.use(folder)
                    backupFolder = Backup.folder
                    backupState = "Looking for a copy…"
                    Backup.newest { data in Task { @MainActor in found(data) } }
                } catch {
                    message = "Fleka can't save in that folder. Try another one."
                }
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
        .alert(store.progress.lessonsDone == 0 ? "Bring your progress back?" : "Replace your progress?",
               isPresented: Binding(get: { pendingBackup != nil }, set: { if !$0 { pendingBackup = nil } })) {
            Button(store.progress.lessonsDone == 0 ? "Bring it back" : "Replace", role: store.progress.lessonsDone == 0 ? nil : .destructive) {
                if let backup = pendingBackup { store.replace(with: backup, chapters: content.allChapters) }
                pendingBackup = nil
                saveCopy()
            }
            Button("Cancel", role: .cancel) {
                pendingBackup = nil
                saveCopy()
            }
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

    /// The newest copy in a folder you've just picked. If it holds more than this iPhone, you may want it back.
    private func found(_ data: Data?) {
        if let data, let copy = try? JSONDecoder().decode(CourseProgress.self, from: data), copy.lessonsDone > store.progress.lessonsDone {
            backupState = "After the next lesson"
            pendingBackup = copy
        } else {
            saveCopy()
        }
    }

    private func saveCopy() {
        guard Backup.folder != nil else { return }
        backupState = "Saving…"
        store.backUp { Task { @MainActor in backupState = Self.backupState() } }
    }

    /// When the last copy was made, or why it wasn't.
    private static func backupState() -> String {
        if let problem = Backup.problem { return problem }
        return Backup.lastSaved?.formatted(date: .abbreviated, time: .shortened) ?? "After the next lesson"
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
        let next = store.progress.next(in: chapters)
        Reminders.reschedule(progress: store.progress, nextTown: next.map { Journey.stop(chapter: $0.chapter.number).town })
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

/// A stepper over the chapters, with the town and title of the one you pick.
struct StartPointPicker: View {
    let chapters: [Chapter]
    @Binding var number: Int

    var body: some View {
        let chapter = chapters.first { $0.number == number }
        HStack(spacing: 16) {
            StampView(stop: Journey.stop(chapter: number), chapter: number, unit: chapter?.unit ?? 1, collected: true, size: 84)
            VStack(alignment: .leading, spacing: 4) {
                Text("EC \(number)").capsLabel(Theme.unitText(chapter?.unit ?? 1), size: 13)
                Text(Journey.stop(chapter: number).town).font(Theme.heading(26)).foregroundStyle(Theme.ink)
                Text(chapter?.title ?? "").font(Theme.font(15, .semibold, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
                    .lineLimit(2)
                Stepper("Chapter \(number)", value: $number, in: 1...max(1, chapters.count))
                    .labelsHidden()
            }
        }
        .card()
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
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 22) {
                    ForEach(chapters) { chapter in
                        VStack(alignment: .leading, spacing: 10) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("EC \(chapter.number) · \(Journey.stop(chapter: chapter.number).town)")
                                    .capsLabel(.white.opacity(0.85), size: 13)
                                Text(chapter.title).font(Theme.heading(21, relativeTo: .title3)).foregroundStyle(.white)
                            }
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.unitFill(chapter.unit)))
                            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.unitEdge(chapter.unit)).offset(y: 4))
                            .accessibilityElement(children: .combine)
                            .accessibilityAddTraits(.isHeader)
                            VStack(spacing: 0) {
                                ForEach(Array(chapter.grammarPoints.enumerated()), id: \.element.id) { index, grammar in
                                    Button {
                                        pointChapter = chapter
                                        point = grammar
                                    } label: {
                                        HStack(spacing: 12) {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(grammar.title).font(Theme.font(17, .bold, relativeTo: .body)).foregroundStyle(Theme.ink)
                                                if let rule = grammar.rule {
                                                    Text(rule).font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                                                        .multilineTextAlignment(.leading)
                                                }
                                            }
                                            Spacer(minLength: 0)
                                            Image(systemName: "chevron.right").font(.system(size: 14, weight: .heavy)).foregroundStyle(Theme.muted)
                                        }
                                        .padding(14)
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                    if index < chapter.grammarPoints.count - 1 { Divider().overlay(Theme.line) }
                                }
                            }
                            .card(padding: 2)
                            if chapter.tip != nil {
                                Button("Chapter summary") { tipChapter = chapter }
                                    .buttonStyle(OutlineButtonStyle(text: Theme.unitText(chapter.unit)))
                            }
                        }
                    }
                }
                .padding(20)
            }
            .background(Theme.bg.ignoresSafeArea())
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
