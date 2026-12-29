import SwiftUI
import UniformTypeIdentifiers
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
    @State private var importing = false
    @State private var importFailed = false

    private let pages = 5

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                Button {
                    page = max(0, page - 1)
                } label: {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Theme.muted)
                        .frame(width: 36, height: 36)
                }
                .opacity(page == 0 ? 0 : 1)
                .disabled(page == 0)
                .accessibilityLabel("Back")
                LessonProgressBar(value: Double(page + 1) / Double(pages))
                    .frame(height: 16)
                    .accessibilityElement()
                    .accessibilityLabel("Step \(page + 1) of \(pages)")
            }
            .padding(.horizontal, 16)
            .padding(.top, 10)
            .opacity(page == 0 ? 0 : 1)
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
                .padding(.horizontal, 20)
                .padding(.vertical, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
                .id(page)
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity), removal: .opacity))
            }
            .scrollIndicators(.hidden)
            VStack(spacing: 0) {
                Rectangle().fill(Theme.line).frame(height: 2)
                buttons.padding(20)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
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
        VStack(spacing: 18) {
            Text("Bok! Ja sam Fleka.")
                .font(Theme.heading(24, relativeTo: .title2))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 26)
                .background(DownBubbleShape().fill(Theme.bg))
                .overlay(DownBubbleShape().stroke(Theme.line, lineWidth: 2))
            Mascot(mood: .cheer).frame(height: 190)
            Text("I'll take you across Croatia, one grammar point at a time. Every chapter of Easy Croatian is a town, and every town has a stamp for your passport.")
                .font(Theme.font(18, .medium, relativeTo: .body))
                .foregroundStyle(Theme.inkSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 14) {
                feature("text.book.closed.fill", Theme.blue, Theme.blueEdge, "Grammar in small steps, then practised")
                feature("arrow.triangle.2.circlepath", Theme.green, Theme.greenEdge, "Reviews come back right before you'd forget")
                feature("mic.fill", Theme.purple, Theme.purpleEdge, "Speak, listen and write, not just tap")
            }
            .card()
        }
        .frame(maxWidth: .infinity)
    }

    private func feature(_ icon: String, _ color: Color, _ edge: Color, _ text: String) -> some View {
        HStack(spacing: 14) {
            IconBadge(symbol: icon, color: color, edge: edge, size: 40)
            Text(text).font(Theme.font(16, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    private func ask(_ question: String, _ cast: Cast = .fleka) -> some View {
        SpeakerLine(cast: cast, height: 140) {
            Text(question)
                .font(Theme.font(19, .bold, relativeTo: .title3))
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var goalPage: some View {
        VStack(alignment: .leading, spacing: 12) {
            ask("How much do you want to practise each day?")
            ForEach(GoalOption.all) { option in
                OptionCard(selected: goal == option.id) {
                    goal = option.id
                } label: {
                    HStack {
                        Text(option.time).font(Theme.font(18, .bold, relativeTo: .headline))
                        Spacer()
                        Text(option.name).font(Theme.font(16, .medium, relativeTo: .subheadline))
                            .foregroundStyle(goal == option.id ? Theme.blueText : Theme.inkSoft)
                    }
                }
                .accessibilityLabel("\(option.name), \(option.time), \(option.id) XP a day")
            }
            Text("A short lesson earns 10 to 20 XP. You can change this any time.")
                .font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
                .padding(.top, 4)
        }
    }

    private var startPage: some View {
        VStack(alignment: .leading, spacing: 12) {
            ask("How much Croatian do you know?")
            OptionCard(selected: !knowsSome) {
                knowsSome = false
            } label: {
                choiceLabel("leaf.fill", Theme.green, Theme.greenEdge, "I'm new to Croatian", "Start in \(Journey.stop(chapter: 1).town) with the alphabet.")
            }
            OptionCard(selected: knowsSome) {
                knowsSome = true
                if startChapter == 1 { startChapter = min(2, max(1, content.chapters.count)) }
            } label: {
                choiceLabel("book.fill", Theme.blue, Theme.blueEdge, "I've read some Easy Croatian", "Pick the chapter you're on.")
            }
            if knowsSome {
                StartPointPicker(chapters: content.chapters, number: $startChapter)
                Text("Chapters before EC \(startChapter) count as done. Their grammar comes back in warm-ups and reviews.")
                    .font(Theme.font(15, .medium, relativeTo: .footnote)).foregroundStyle(Theme.inkSoft)
            }
        }
    }

    private func choiceLabel(_ icon: String, _ color: Color, _ edge: Color, _ title: String, _ subtitle: String) -> some View {
        HStack(spacing: 14) {
            IconBadge(symbol: icon, color: color, edge: edge, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Theme.font(18, .bold, relativeTo: .headline))
                Text(subtitle).font(Theme.font(15, .medium, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
            }
            Spacer(minLength: 0)
        }
    }

    private var reminderPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            ask("Shall I remind you to practise?")
            HStack(spacing: 14) {
                IconBadge(symbol: "bell.badge.fill", color: Theme.orange, edge: Theme.orangeEdge, size: 52)
                Text("Practising at the same time each day keeps a streak alive far longer. Fleka sends one reminder, and none once you've practised.")
                    .font(Theme.font(16, .medium, relativeTo: .body)).foregroundStyle(Theme.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
            }
            DatePicker("Remind me at", selection: $reminderTime, displayedComponents: .hourAndMinute)
                .font(Theme.font(18, .bold, relativeTo: .headline))
                .foregroundStyle(Theme.ink)
                .card()
        }
    }

    private var voicePage: some View {
        VStack(alignment: .leading, spacing: 16) {
            SpeakerLine(cast: .fleka, height: 140) {
                HStack(spacing: 6) {
                    SpeakerGlyph(size: 22) { speaker.say("Dobar dan! Ja sam Fleka.", by: .fleka) }
                        .accessibilityLabel("Play")
                    Text("Dobar dan! Ja sam Fleka.")
                        .font(Theme.font(19, .bold, relativeTo: .title3))
                        .foregroundStyle(Theme.ink)
                }
            }
            Text("Fleka speaks with your iPhone's Croatian voice, offline.")
                .font(Theme.font(16, .medium, relativeTo: .body)).foregroundStyle(Theme.inkSoft)
            Button {
                speaker.say("Dobar dan! Ja sam Fleka.", by: .fleka)
            } label: {
                Label("Play", systemImage: "speaker.wave.2.fill")
            }
            .buttonStyle(ChunkyButtonStyle(.secondary))
            if let voice = speaker.croatianVoice {
                Label("Voice: \(voice.name)", systemImage: "checkmark.circle.fill")
                    .font(Theme.font(16, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.greenText)
            } else {
                Text("No Croatian voice yet. Download one under Settings → Accessibility → Spoken Content → Voices → Croatian.")
                    .font(Theme.font(16, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.redText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("Speaking exercises use the microphone and Apple's speech recognition. iOS asks for permission the first time you speak.")
                .font(Theme.font(14, .medium, relativeTo: .footnote)).foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - Buttons

    @ViewBuilder private var buttons: some View {
        switch page {
        case 0:
            VStack(spacing: 12) {
                Button("Get started") { page += 1 }
                    .buttonStyle(ChunkyButtonStyle())
                Button("I have a backup") { importing = true }
                    .buttonStyle(OutlineButtonStyle())
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in
                guard case let .success(file) = result else { return }
                do {
                    store.replace(with: try store.readBackup(at: file), chapters: content.allChapters)
                    onboarded = true
                    done()
                } catch {
                    importFailed = true
                }
            }
            .alert("That file isn't a Fleka progress file.", isPresented: $importFailed) { Button("OK", role: .cancel) {} }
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
                .buttonStyle(ChunkyButtonStyle())
        default:
            Button("Continue") {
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

/// A selectable outlined card: blue border and tint when chosen.
struct OptionCard<Label: View>: View {
    let selected: Bool
    let action: () -> Void
    @ViewBuilder var label: () -> Label

    var body: some View {
        Button {
            action()
            Haptics.tap()
        } label: {
            label()
                .foregroundStyle(selected ? Theme.blueText : Theme.ink)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(selected ? Theme.blueTint : Theme.bg))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(selected ? Theme.blue : Theme.line, lineWidth: 2))
                .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(selected ? Theme.blue : Theme.line).offset(y: 3))
        }
        .buttonStyle(PressableStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// A speech bubble with its tail at the bottom centre, for a line above a character.
struct DownBubbleShape: Shape {
    var radius: CGFloat = 16
    var tail: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        let bottom = rect.maxY - tail
        let r = min(radius, (bottom - rect.minY) / 2)
        let mid = rect.midX
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + r, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        p.addArc(center: CGPoint(x: rect.maxX - r, y: rect.minY + r), radius: r,
                 startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: rect.maxX, y: bottom - r))
        p.addArc(center: CGPoint(x: rect.maxX - r, y: bottom - r), radius: r,
                 startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        p.addLine(to: CGPoint(x: mid + tail, y: bottom))
        p.addLine(to: CGPoint(x: mid, y: rect.maxY))
        p.addLine(to: CGPoint(x: mid - tail, y: bottom))
        p.addLine(to: CGPoint(x: rect.minX + r, y: bottom))
        p.addArc(center: CGPoint(x: rect.minX + r, y: bottom - r), radius: r,
                 startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + r))
        p.addArc(center: CGPoint(x: rect.minX + r, y: rect.minY + r), radius: r,
                 startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        p.closeSubpath()
        return p
    }
}

struct GoalOption: Identifiable {
    let id: Int
    let name: String
    let time: String

    static let all = [
        GoalOption(id: 10, name: "Casual", time: "5 min a day"),
        GoalOption(id: 20, name: "Regular", time: "10 min a day"),
        GoalOption(id: 30, name: "Serious", time: "15 min a day"),
        GoalOption(id: 50, name: "Intense", time: "25 min a day"),
    ]
}
