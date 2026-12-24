import SwiftUI
import WidgetKit
import FlekaCore

@main
struct FlekaWidgetBundle: WidgetBundle {
    var body: some Widget {
        StreakHomeWidget()
        WordWidget()
        QuizWidget()
    }
}

/// Your streak on the Home Screen, small or medium.
struct StreakHomeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: WidgetShare.kind, provider: StreakProvider()) { entry in
            StreakView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(colors: entry.widget.mood.colors, startPoint: .top, endPoint: .bottom)
                }
        }
        .configurationDisplayName("Streak")
        .description("Your streak, and a dog who cares about it.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

struct StreakEntry: TimelineEntry {
    let date: Date
    let widget: StreakWidget
    /// False until the app has shared your progress with the widget.
    let linked: Bool

    init(_ snapshot: StreakSnapshot?, at date: Date) {
        self.date = date
        let empty = StreakSnapshot(streak: 0, lastPracticeDay: nil, freezes: 0)
        widget = StreakWidget(snapshot ?? empty, now: date)
        linked = snapshot != nil
    }

    var midnight: Date {
        let calendar = Calendar.current
        return calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: date)) ?? date
    }
}

struct StreakProvider: TimelineProvider {
    func placeholder(in context: Context) -> StreakEntry { StreakEntry(sample, at: .now) }

    func getSnapshot(in context: Context, completion: @escaping (StreakEntry) -> Void) {
        // The widget gallery shows a sample until there is something real.
        completion(StreakEntry(WidgetShare.read() ?? (context.isPreview ? sample : nil), at: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<StreakEntry>) -> Void) {
        let snapshot = WidgetShare.read()
        let now = Date.now
        let entries = ([now] + StreakWidget.changes(after: now)).map { StreakEntry(snapshot, at: $0) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private var sample: StreakSnapshot {
        let today = CourseProgress.day(.now, .current)
        return StreakSnapshot(streak: 12, lastPracticeDay: today, freezes: 1, practisedDays: [today])
    }
}

struct StreakView: View {
    @Environment(\.widgetFamily) private var family
    let entry: StreakEntry

    private var widget: StreakWidget { entry.widget }

    var body: some View {
        if family == .systemSmall { small } else { medium }
    }

    private var small: some View {
        ZStack {
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                fleka.padding(.horizontal, 4)
            }
            VStack(spacing: 0) {
                if entry.linked { count(size: 26) }
                line.multilineTextAlignment(.center)
                countdown.multilineTextAlignment(.center)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 8)
            .padding(.top, 8)
        }
    }

    private var medium: some View {
        HStack(alignment: .bottom, spacing: 0) {
            VStack(alignment: .leading, spacing: 2) {
                if entry.linked { count(size: 28, unit: widget.streak == 1 ? " day" : " days") }
                line
                countdown
                Spacer(minLength: 0)
                if entry.linked { week }
            }
            .padding([.top, .leading, .bottom], 14)
            Spacer(minLength: 0)
            fleka.frame(maxWidth: 176)
        }
    }

    private var fleka: some View {
        Image(decorative: widget.mood.art)
            .resizable()
            .inFullColour()
            .scaledToFit()
    }

    /// The flame and the number: the flame is only lit once you've practised today.
    private func count(size: CGFloat, unit: String = "") -> some View {
        HStack(spacing: 4) {
            Image("WidgetFlame")
                .renderingMode(widget.practisedToday ? .original : .template)
                .resizable()
                .inFullColour()
                .scaledToFit()
                .foregroundStyle(.white.opacity(0.7))
                .frame(height: size)
            Text("\(widget.streak)\(unit)")
                .font(.system(size: size, weight: .heavy, design: .rounded))
        }
        .foregroundStyle(.white)
        .lineLimit(1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(widget.streak)-day streak")
    }

    private var line: some View {
        Text(entry.linked ? widget.line : "Open Fleka once")
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    /// Time left until midnight, ticking, when it's the last chance.
    @ViewBuilder private var countdown: some View {
        if widget.mood == .lastChance {
            Text(timerInterval: entry.date...entry.midnight, countsDown: true)
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white.opacity(0.8))
        }
    }

    private var week: some View {
        HStack(spacing: 5) {
            ForEach(Array(widget.week.enumerated()), id: \.offset) { _, day in
                VStack(spacing: 4) {
                    Text(day.letter)
                        .font(.system(size: 11, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white.opacity(0.75))
                    mark(day.mark).frame(width: 23, height: 23)
                }
            }
        }
    }

    /// A paw print for a day you practised, a snowflake for a frozen one.
    @ViewBuilder private func mark(_ mark: StreakWidget.Mark) -> some View {
        switch mark {
        case .done: stamp("pawprint.fill", on: .white)
        case .frozen: stamp("snowflake", on: Color(hex: 0x9FE0FF))
        case .open: Circle().strokeBorder(.white, lineWidth: 2)
        case .missed: Circle().fill(.white.opacity(0.22))
        }
    }

    /// A disc with the symbol cut out of it, so it still reads on a tinted Home Screen.
    private func stamp(_ symbol: String, on colour: Color) -> some View {
        Circle()
            .fill(colour)
            .overlay {
                Image(systemName: symbol)
                    .font(.system(size: 12, weight: .black))
                    .blendMode(.destinationOut)
            }
            .compositingGroup()
    }
}

extension StreakWidget.Mood {
    var art: String {
        switch self {
        case .calm: "WidgetCalm"
        case .nudge: "WidgetNudge"
        case .urgent: "WidgetUrgent"
        case .lastChance: "WidgetLast"
        case .done: "WidgetDone"
        case .frozen: "WidgetFrozen"
        case .asleep: "WidgetAsleep"
        }
    }

    /// The background, top and bottom: it warms up as the day runs out.
    var colors: [Color] {
        let pair: (UInt32, UInt32) = switch self {
        case .calm: (0x1CB0F6, 0x1479B8)
        case .nudge: (0xA560E8, 0x7438B8)
        case .urgent: (0xF08A24, 0xC2491D)
        case .lastChance: (0x8F1D2C, 0x2E0A18)
        case .done: (0x58CC02, 0x3F9402)
        case .frozen: (0x2F8FD0, 0x1D5D94)
        case .asleep: (0x3D505A, 0x202F36)
        }
        return [Color(hex: pair.0), Color(hex: pair.1)]
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255)
    }
}

extension Image {
    /// Keeps a picture in its own colours when the Home Screen is tinted or clear.
    @ViewBuilder func inFullColour() -> some View {
        if #available(iOS 18.0, *) {
            widgetAccentedRenderingMode(.fullColor)
        } else {
            self
        }
    }
}
