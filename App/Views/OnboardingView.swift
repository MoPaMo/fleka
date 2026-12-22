import SwiftUI
import FlekaCore

/// First launch: welcome, daily goal, where to start, a reminder, and the voice check.
struct OnboardingView: View {
    let done: () -> Void
    @EnvironmentObject var store: ProgressStore
    @EnvironmentObject var content: ContentStore
    @EnvironmentObject var speaker: Speaker
    @AppStorage(Settings.onboarded) private var onboarded = false
    @AppStorage(Settings.remindersOn) private var remindersOn = false
    @State private var page = 0
    @State private var goal = 20
    @State private var knowsSome = false
    @State private var startChapter = 1
    @State private var reminderTime = Settings.reminderDate

    private let pages = 5

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                ForEach(0..<pages, id: \.self) { i in
                    Capsule().fill(i <= page ? Theme.sea : Theme.stone).frame(height: 6)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .accessibilityElement()
            .accessibilityLabel("Step \(page + 1) of \(pages)")
            ScrollView {
                Group {
                    switch page {
                    case 0: welcome
                    case 1: goalPage
                    case 2: startPage
                    case 3: reminderPage
                    default: voicePage
                    }
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .id(page)
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            }
            buttons
                .padding(20)
        }
        .background(Theme.sand.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.25), value: page)
        .onAppear {
            goal = store.progress.dailyGoal
            if let flag = ProcessInfo.processInfo.arguments.firstIndex(of: "-onboardingPage"),
               flag + 1 < ProcessInfo.processInfo.arguments.count,
               let number = Int(ProcessInfo.processInfo.arguments[flag + 1]) {
                page = min(max(number, 0), pages - 1)
            }
        }
    }

    // MARK: - Pages

    private var welcome: some View {
        VStack(alignment: .leading, spacing: 18) {
            Mascot(mood: .cheer).frame(height: 190).frame(maxWidth: .infinity)
            Text("Bok! Ja sam Fleka.").font(Theme.display(36, relativeTo: .largeTitle)).foregroundStyle(Theme.ink)
            Text("I'll take you along the Croatian coast, one grammar point at a time. Every chapter of Easy Croatian is a town to visit, and every town has a stamp for your passport.")
                .font(Theme.rounded(.title3, .medium))
                .foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 12) {
                feature("text.book.closed.fill", Theme.sea, "Grammar explained in small steps, then practised")
                feature("arrow.triangle.2.circlepath", Theme.olive, "Reviews come back right before you'd forget")
                feature("mic.fill", Theme.terracotta, "Speak, listen and write, not just tap")
            }
            .paperCard()
        }
    }

    private func feature(_ icon: String, _ color: Color, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.headline).foregroundStyle(color).frame(width: 26)
            Text(text).font(Theme.rounded(.subheadline, .semibold)).foregroundStyle(Theme.ink)
        }
    }

    private var goalPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How much a day?").font(Theme.display(32)).foregroundStyle(Theme.ink)
            Text("A short lesson earns 10 to 20 XP. You can change this any time.")
                .font(Theme.rounded(.body, .medium)).foregroundStyle(Theme.inkSoft)
            ForEach(GoalOption.all) { option in
                Button {
                    goal = option.id
                    Haptics.tap()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(option.name).font(Theme.rounded(.headline)).foregroundStyle(Theme.ink)
                            Text(option.time).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                        }
                        Spacer()
                        Text("\(option.id) XP").font(Theme.rounded(.headline)).foregroundStyle(goal == option.id ? Theme.sea : Theme.inkSoft)
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(goal == option.id ? Theme.foam : Theme.paper))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(goal == option.id ? Theme.sea : Theme.line, lineWidth: 2))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(goal == option.id ? .isSelected : [])
            }
        }
    }

    private var startPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Where do you start?").font(Theme.display(32)).foregroundStyle(Theme.ink)
            choice(selected: !knowsSome, title: "I'm new to Croatian", subtitle: "Start in Zagreb with the alphabet.") {
                knowsSome = false
            }
            choice(selected: knowsSome, title: "I've read some of Easy Croatian", subtitle: "Pick the chapter you're on.") {
                knowsSome = true
                if startChapter == 1 { startChapter = min(2, max(1, content.chapters.count)) }
            }
            if knowsSome {
                StartPointPicker(chapters: content.chapters, number: $startChapter)
                Text("Chapters before EC \(startChapter) count as done. Their grammar comes back in reviews.")
                    .font(Theme.rounded(.footnote, .medium)).foregroundStyle(Theme.inkSoft)
            }
        }
    }

    private func choice(selected: Bool, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                    .font(.title2).foregroundStyle(selected ? Theme.sea : Theme.stoneDark)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Theme.rounded(.headline)).foregroundStyle(Theme.ink)
                    Text(subtitle).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
                }
                Spacer()
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(selected ? Theme.foam : Theme.paper))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(selected ? Theme.sea : Theme.line, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var reminderPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(systemName: "bell.badge.fill")
                .font(.system(size: 54, weight: .bold))
                .foregroundStyle(Theme.terracotta)
            Text("A nudge at the right time").font(Theme.display(32)).foregroundStyle(Theme.ink)
            Text("People who practise at the same time each day keep their streak far longer. Fleka sends one reminder, and none once you've practised.")
                .font(Theme.rounded(.body, .medium)).foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
            DatePicker("Remind me at", selection: $reminderTime, displayedComponents: .hourAndMinute)
                .font(Theme.rounded(.headline))
                .paperCard()
        }
    }

    private var voicePage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Image(systemName: "speaker.wave.3.fill")
                .font(.system(size: 50, weight: .bold))
                .foregroundStyle(Theme.sea)
            Text("Listen to Fleka").font(Theme.display(32)).foregroundStyle(Theme.ink)
            Text("Fleka speaks with your iPhone's Croatian voice, offline.")
                .font(Theme.rounded(.body, .medium)).foregroundStyle(Theme.inkSoft)
            Button {
                speaker.say("Dobar dan! Ja sam Fleka.")
            } label: {
                Label("Play “Dobar dan! Ja sam Fleka.”", systemImage: "play.fill")
            }
            .buttonStyle(ChunkyButtonStyle())
            if let voice = speaker.croatianVoice {
                Label("Voice: \(voice.name)", systemImage: "checkmark.circle.fill")
                    .font(Theme.rounded(.subheadline, .semibold)).foregroundStyle(Theme.olive)
            } else {
                Text("No Croatian voice yet. Download one under Settings → Accessibility → Spoken Content → Voices → Croatian.")
                    .font(Theme.rounded(.subheadline, .semibold)).foregroundStyle(Theme.coral)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("Speaking exercises use the microphone and Apple's speech recognition. iOS asks for permission the first time you speak.")
                .font(Theme.rounded(.footnote, .medium)).foregroundStyle(Theme.inkSoft)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Buttons

    @ViewBuilder private var buttons: some View {
        switch page {
        case 3:
            VStack(spacing: 12) {
                Button("Remind me") {
                    Task {
                        Settings.reminderDate = reminderTime
                        remindersOn = await Reminders.requestPermission()
                        page += 1
                    }
                }
                .buttonStyle(ChunkyButtonStyle())
                Button("Not now") { page += 1 }
                    .buttonStyle(OutlineButtonStyle())
            }
        case pages - 1:
            Button("Start the journey") { finish() }
                .buttonStyle(ChunkyButtonStyle(fill: Theme.terracottaFill, edge: Theme.terracottaFillEdge))
        default:
            Button(page == 0 ? "Let's go" : "Continue") {
                if page == 1 { store.setDailyGoal(goal) }
                page += 1
            }
            .buttonStyle(ChunkyButtonStyle())
        }
    }

    private func finish() {
        if knowsSome && startChapter > 1 {
            store.start(atChapter: startChapter, chapters: content.chapters)
        }
        onboarded = true
        done()
    }
}

struct GoalOption: Identifiable {
    let id: Int
    let name: String
    let time: String

    static let all = [
        GoalOption(id: 10, name: "Casual", time: "About 5 minutes"),
        GoalOption(id: 20, name: "Regular", time: "About 10 minutes"),
        GoalOption(id: 30, name: "Serious", time: "About 15 minutes"),
        GoalOption(id: 50, name: "Intense", time: "About 25 minutes"),
    ]
}
