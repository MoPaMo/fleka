import SwiftUI
import FlekaCore

// MARK: - Buttons

/// Big rounded button with a solid edge that presses down. Sea blue unless told otherwise.
struct ChunkyButtonStyle: ButtonStyle {
    var fill: Color = Theme.seaFill
    var edge: Color = Theme.seaFillEdge
    var text: Color = .white

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        ChunkyButton(configuration: configuration, fill: fill, edge: edge, text: text)
    }

    private struct ChunkyButton: View {
        let configuration: ButtonStyleConfiguration
        let fill: Color
        let edge: Color
        let text: Color
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            let pressed = configuration.isPressed
            configuration.label
                .font(Theme.rounded(.headline))
                .foregroundStyle(isEnabled ? text : Theme.inkSoft)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isEnabled ? fill : Theme.stone)
                        .shadow(color: isEnabled ? edge : Theme.stoneDark, radius: 0, x: 0, y: pressed ? 0 : 4)
                )
                .offset(y: pressed ? 4 : 0)
                .animation(.spring(response: 0.2, dampingFraction: 0.6), value: pressed)
        }
    }
}

/// A quieter button on paper: for "I don't know", "Skip" and secondary actions.
struct OutlineButtonStyle: ButtonStyle {
    var text: Color = Theme.inkSoft

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .font(Theme.rounded(.headline))
            .foregroundStyle(text)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.paper)
                    .shadow(color: Theme.line, radius: 0, x: 0, y: pressed ? 0 : 4)
            )
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 2))
            .offset(y: pressed ? 4 : 0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: pressed)
    }
}

/// Plain pressable card (no styling of its own): scales a little when pressed.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

// MARK: - Surfaces and titles

/// A paper card: off-white with a hairline and a solid sand-coloured edge, like a postcard on a table.
struct PaperCard: ViewModifier {
    var padding: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Theme.paper)
                    .shadow(color: Theme.line, radius: 0, x: 0, y: 3)
            )
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Theme.line, lineWidth: 1.5))
    }
}

extension View {
    func paperCard(padding: CGFloat = 16) -> some View { modifier(PaperCard(padding: padding)) }

    /// The sand page behind every tab.
    func sandBackground() -> some View { background(Theme.sand.ignoresSafeArea()) }


}

/// A screen or section title in the display face, with an optional line under it.
struct DisplayTitle: View {
    let text: String
    var subtitle: String?
    var size: CGFloat = 30

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(text)
                .font(Theme.display(size))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            if let subtitle {
                Text(subtitle).font(Theme.rounded(.subheadline, .medium)).foregroundStyle(Theme.inkSoft)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A tab's title bar: pinned above the scroll view, sand under the status bar, so content never
/// scrolls under the clock.
struct TabHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .center) {
            Text(title)
                .font(Theme.display(30))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            trailing()
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 8)
        .background(Theme.sand.ignoresSafeArea(edges: .top))
        .overlay(alignment: .bottom) { Rectangle().fill(Theme.line.opacity(0.7)).frame(height: 1) }
    }
}

extension TabHeader where Trailing == EmptyView {
    init(title: String) {
        self.title = title
        self.trailing = { EmptyView() }
    }
}

/// A gentle sine wave, for banners.
struct WaveShape: Shape {
    var waves: Double = 3
    var amplitude: CGFloat = 5

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        let steps = 60
        for i in 0...steps {
            let x = rect.minX + rect.width * CGFloat(i) / CGFloat(steps)
            let angle = Double(i) / Double(steps) * waves * 2 * .pi
            path.addLine(to: CGPoint(x: x, y: rect.midY + amplitude * CGFloat(sin(angle))))
        }
        return path
    }
}

// MARK: - Lesson pieces

struct LessonProgressBar: View {
    let value: Double

    var body: some View {
        GeometryReader { geo in
            let fraction = CGFloat(min(max(value, 0.0), 1.0))
            let width: CGFloat = max(16, geo.size.width * fraction)
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.stone)
                Capsule()
                    .fill(Theme.olive)
                    .frame(width: width)
                    .overlay(alignment: .top) {
                        Capsule().fill(Color.white.opacity(0.35))
                            .frame(width: max(0, width - 16), height: 4)
                            .padding(.top, 3)
                    }
            }
        }
        .frame(height: 16)
        .animation(.spring(response: 0.45, dampingFraction: 0.75), value: value)
        .accessibilityElement()
        .accessibilityLabel("Lesson progress")
        .accessibilityValue("\(Int((min(max(value, 0), 1) * 100).rounded())) percent")
    }
}

/// Fleka the Dalmatian in her sailor cap, in four moods, gently bouncing.
struct Mascot: View {
    enum Mood: String {
        case neutral = "Fleka", happy = "FlekaHappy", oops = "FlekaOops", cheer = "FlekaCheer"
    }

    var mood: Mood = .neutral
    @State private var bounce = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image(mood.rawValue)
            .resizable()
            .scaledToFit()
            .rotationEffect(.degrees(mood == .cheer && !reduceMotion ? (bounce ? -6 : 6) : 0))
            .scaleEffect(bounce && !reduceMotion ? 1.05 : 1)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: mood == .cheer ? 0.4 : 1.1).repeatForever(autoreverses: true)) {
                    bounce = true
                }
            }
            .accessibilityHidden(true)
    }
}

/// Wraps its children onto new lines, like words in a sentence.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, width: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            width = max(width, x - spacing)
        }
        return CGSize(width: width, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

/// A word tile for the sentence builder.
struct WordTile: View {
    let text: String
    var hidden = false
    var tint: Color? = nil

    var body: some View {
        Text(text)
            .font(Theme.rounded(.title3, .semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .foregroundStyle(hidden ? Color.clear : (tint ?? Theme.ink))
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(hidden ? Theme.stone.opacity(0.7) : (tint.map { $0.opacity(0.12) } ?? Theme.paper))
                    .shadow(color: hidden ? .clear : (tint ?? Theme.line), radius: 0, x: 0, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(tint ?? Theme.line, lineWidth: hidden ? 0 : 2)
            )
            .accessibilityHidden(hidden)
    }
}

/// A selectable answer. After checking, it turns olive or coral.
struct OptionButton: View {
    enum Look { case idle, selected, correct, wrong }

    let text: AttributedString
    let look: Look
    let action: () -> Void

    init(text: String, look: Look, action: @escaping () -> Void) {
        self.text = AttributedString(text)
        self.look = look
        self.action = action
    }

    init(rich text: AttributedString, look: Look, action: @escaping () -> Void) {
        self.text = text
        self.look = look
        self.action = action
    }

    private var tint: Color {
        switch look {
        case .idle: return Theme.line
        case .selected: return Theme.sea
        case .correct: return Theme.olive
        case .wrong: return Theme.coral
        }
    }

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(Theme.rounded(.title3, .semibold))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, minHeight: 56)
                .foregroundStyle(look == .idle ? Theme.ink : tint)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(look == .idle ? Theme.paper : tint.opacity(0.14))
                        .shadow(color: tint.opacity(look == .idle ? 1 : 0.6), radius: 0, x: 0, y: 3)
                )
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(tint, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(look == .selected ? .isSelected : [])
        .accessibilityValue(look == .correct ? "correct" : look == .wrong ? "wrong" : "")
    }
}

/// Speaker buttons: normal speed and slow.
struct ListenButtons: View {
    let play: (_ slow: Bool) -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button { play(false) } label: {
                Image(systemName: "speaker.wave.2.fill").font(.title)
                    .frame(width: 84, height: 70)
            }
            .buttonStyle(ChunkyButtonStyle())
            .frame(width: 84)
            .accessibilityLabel("Play")
            Button { play(true) } label: {
                Image(systemName: "tortoise.fill").font(.title3)
                    .frame(width: 60, height: 52)
            }
            .buttonStyle(ChunkyButtonStyle())
            .frame(width: 60)
            .accessibilityLabel("Play slowly")
        }
    }
}

/// A ring that fills up: the daily goal, a level.
struct ProgressRing: View {
    let value: Double
    var color: Color = Theme.terracotta
    var lineWidth: CGFloat = 6

    var body: some View {
        ZStack {
            Circle().stroke(Theme.stone, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(value, 0), 1)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: value)
    }
}

/// A simple horizontal bar for quests, levels and goals.
struct QuestBar: View {
    let value: Double
    var color: Color = Theme.sun
    var height: CGFloat = 12

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.stone)
                Capsule().fill(color).frame(width: max(height, geo.size.width * CGFloat(min(max(value, 0), 1))))
            }
        }
        .frame(height: height)
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: value)
    }
}

// MARK: - Celebration

/// Confetti for finished lessons: a burst that falls for a few seconds, then stops drawing.
/// Left out entirely when Reduce Motion is on.
struct ConfettiView: View {
    private struct Piece {
        let x: Double, vx: Double, vy: Double, spin: Double, size: Double, color: Int
    }

    private static let colors: [Color] = [Theme.sea, Theme.sun, Theme.terracotta, Theme.olive, Theme.lavender, Theme.ice]
    @State private var start = Date()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let pieces: [Piece] = {
        var state: UInt64 = 0x2545_F491_4F6C_DD1D
        func next() -> Double {
            state = state &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return Double(state >> 11) / Double(1 << 53)
        }
        return (0..<110).map { _ in
            Piece(x: next(), vx: (next() - 0.5) * 220, vy: -(next() * 520 + 260), spin: (next() - 0.5) * 12,
                  size: next() * 7 + 6, color: Int(next() * 6))
        }
    }()

    var body: some View {
        if !reduceMotion {
            TimelineView(.animation) { timeline in
                Canvas { context, size in
                    let t = timeline.date.timeIntervalSince(start)
                    guard t < 4.5 else { return }
                    for piece in pieces {
                        let x = piece.x * size.width + piece.vx * t
                        let y = size.height * 0.35 + piece.vy * t + 0.5 * 900 * t * t
                        guard y < size.height + 20 else { continue }
                        var copy = context
                        copy.translateBy(x: x, y: y)
                        copy.rotate(by: .radians(piece.spin * t))
                        let rect = CGRect(x: -piece.size / 2, y: -piece.size / 4, width: piece.size, height: piece.size / 2)
                        copy.fill(Path(roundedRect: rect, cornerRadius: 1.5), with: .color(Self.colors[piece.color % Self.colors.count]))
                    }
                }
            }
            .allowsHitTesting(false)
            .ignoresSafeArea()
            .accessibilityHidden(true)
        }
    }
}

// MARK: - Journey and badges

/// A passport stamp for a town: a dashed outer ring, an inner ring, the town's icon and name.
struct StampView: View {
    let stop: JourneyStop
    let chapter: Int
    let unit: Int
    var date: String?
    var collected: Bool
    var size: CGFloat = 96

    private var ink: Color { collected ? Theme.regionColor(unit) : Theme.stoneDark }

    var body: some View {
        ZStack {
            Circle()
                .fill(collected ? ink.opacity(0.08) : Theme.paper)
            Circle()
                .strokeBorder(ink, style: StrokeStyle(lineWidth: size * 0.03, dash: [size * 0.06, size * 0.035]))
            Circle()
                .strokeBorder(ink.opacity(collected ? 0.9 : 0.6), lineWidth: size * 0.022)
                .padding(size * 0.09)
            VStack(spacing: size * 0.02) {
                Image(systemName: collected ? stop.icon : "lock.fill")
                    .font(.system(size: size * 0.24, weight: .bold))
                Text(stop.town.uppercased())
                    .font(.system(size: size * 0.115, weight: .heavy, design: .rounded))
                    .tracking(size * 0.008)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(collected ? (shortDate ?? "EC \(chapter)") : "EC \(chapter)")
                    .font(.system(size: size * 0.085, weight: .bold, design: .rounded))
                    .opacity(0.8)
            }
            .foregroundStyle(ink)
            .padding(.horizontal, size * 0.16)
        }
        .frame(width: size, height: size)
        .rotationEffect(.degrees(collected ? Double((chapter * 37) % 17) - 8 : 0))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(collected ? "\(stop.town) stamp, collected" : "\(stop.town) stamp, not collected yet")
    }

    private var shortDate: String? {
        guard let date, let day = CourseProgress.date(date, .current) else { return nil }
        return day.formatted(.dateTime.day().month(.abbreviated))
    }
}

/// An achievement medal: tier colour, icon, and three pips for bronze, silver and gold.
struct MedalView: View {
    let status: AchievementStatus
    var size: CGFloat = 64

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(status.tier > 0 ? Theme.tierColor(status.tier) : Theme.stone)
                    .shadow(color: status.tier > 0 ? Theme.tierColor(status.tier).opacity(0.5) : Theme.stoneDark, radius: 0, x: 0, y: 3)
                Circle()
                    .strokeBorder(Color.white.opacity(status.tier > 0 ? 0.55 : 0.3), lineWidth: 3)
                    .padding(5)
                Image(systemName: status.icon)
                    .font(.system(size: size * 0.38, weight: .bold))
                    .foregroundStyle(status.tier > 0 ? Color.white : Theme.stoneDark)
                    .shadow(color: .black.opacity(status.tier > 0 ? 0.3 : 0), radius: 0, x: 0, y: 1.5)
            }
            .frame(width: size, height: size)
            HStack(spacing: 3) {
                ForEach(1...3, id: \.self) { tier in
                    Circle().fill(tier <= status.tier ? Theme.tierColor(tier) : Theme.stone).frame(width: 6, height: 6)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(status.title), \(tierName(status.tier))")
    }

    private func tierName(_ tier: Int) -> String {
        ["not earned yet", "bronze", "silver", "gold"][min(max(tier, 0), 3)]
    }
}

/// Your level in a sun-coloured roundel.
struct LevelBadge: View {
    let level: PlayerLevel
    var size: CGFloat = 52

    var body: some View {
        ZStack {
            ProgressRing(value: level.fraction, color: Theme.sun, lineWidth: size * 0.09)
            Circle().fill(Theme.seaFill).padding(size * 0.14)
            Text("\(level.number)")
                .font(Theme.display(size * 0.38, relativeTo: .headline))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Level \(level.number), \(level.titleEn), \(level.toNext) XP to the next level")
    }
}

/// A small stat: icon, number and label.
struct StatTile: View {
    let icon: String
    let value: String
    let label: String
    var color: Color = Theme.sea

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3.weight(.bold))
                .foregroundStyle(color)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 0) {
                Text(value).font(Theme.display(22, relativeTo: .title3)).foregroundStyle(Theme.ink)
                Text(label).font(Theme.rounded(.caption, .semibold)).foregroundStyle(Theme.inkSoft)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.paper))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 1.5))
        .accessibilityElement(children: .combine)
    }
}
