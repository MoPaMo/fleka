import SwiftUI
import FlekaCore

// MARK: - Buttons: everything you can press stands on a thicker bottom edge and sinks when pressed

struct ChunkyButtonStyle: ButtonStyle {
    enum Kind {
        /// Green: check, continue, start.
        case primary
        /// Blue: secondary actions.
        case secondary
        case danger
        case gold
        /// White, for buttons on a coloured card; the text takes the card's colour.
        case white(Color)
    }

    var fill: Color
    var edge: Color
    var text: Color
    var height: CGFloat = 50

    init(_ kind: Kind = .primary, height: CGFloat = 50) {
        self.height = height
        switch kind {
        case .primary: (fill, edge, text) = (Theme.green, Theme.greenEdge, Theme.onGreen)
        case .secondary: (fill, edge, text) = (Theme.blue, Theme.blueEdge, Theme.onBlue)
        case .danger: (fill, edge, text) = (Theme.red, Theme.redEdge, .white)
        case .gold: (fill, edge, text) = (Theme.gold, Theme.goldEdge, Theme.onLight)
        case let .white(color): (fill, edge, text) = (.white, Color.black.opacity(0.2), color)
        }
    }

    init(fill: Color, edge: Color, text: Color = .white, height: CGFloat = 50) {
        self.fill = fill
        self.edge = edge
        self.text = text
        self.height = height
    }

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        ChunkyButton(configuration: configuration, fill: fill, edge: edge, text: text, height: height)
    }

    private struct ChunkyButton: View {
        let configuration: ButtonStyleConfiguration
        let fill: Color
        let edge: Color
        let text: Color
        let height: CGFloat
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            let pressed = configuration.isPressed && isEnabled
            configuration.label
                .font(Theme.font(16, .heavy, relativeTo: .headline))
                .textCase(.uppercase)
                .tracking(0.8)
                .multilineTextAlignment(.center)
                .foregroundStyle(isEnabled ? text : Theme.muted)
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity, minHeight: height)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isEnabled ? fill : Theme.stone)
                        .shadow(color: isEnabled ? edge : .clear, radius: 0, x: 0, y: pressed ? 0 : 4)
                )
                .offset(y: pressed ? 4 : 0)
                .animation(.spring(response: 0.1, dampingFraction: 0.8), value: pressed)
                .onChange(of: configuration.isPressed) { _, down in
                    if down && isEnabled { Haptics.press() }
                }
        }
    }
}

/// An outlined button on the page: for "I don't know", "Skip" and other second choices.
struct OutlineButtonStyle: ButtonStyle {
    var text: Color = Theme.blueText

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .font(Theme.font(16, .heavy, relativeTo: .headline))
            .textCase(.uppercase)
            .tracking(0.8)
            .multilineTextAlignment(.center)
            .foregroundStyle(text)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Theme.bg)
                    .shadow(color: Theme.line, radius: 0, x: 0, y: pressed ? 0 : 4)
            )
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Theme.line, lineWidth: 2))
            .offset(y: pressed ? 4 : 0)
            .animation(.spring(response: 0.1, dampingFraction: 0.8), value: pressed)
            .onChange(of: configuration.isPressed) { _, down in
                if down { Haptics.tap() }
            }
    }
}

/// Shows something at once, without the system's opening animation: for bubbles that answer a tap.
@MainActor
func withoutAnimation(_ change: () -> Void) {
    var transaction = Transaction(animation: nil)
    transaction.disablesAnimations = true
    withTransaction(transaction, change)
}

/// A card or tile that sinks a little when pressed, for rows that carry their own styling.
struct PressableStyle: ButtonStyle {
    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        configuration.label
            .offset(y: configuration.isPressed ? 2 : 0)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.spring(response: 0.1, dampingFraction: 0.8), value: configuration.isPressed)
    }
}

// MARK: - Cards

/// An outlined card: a 2 pt border, thicker at the bottom.
struct OutlinedCard: ViewModifier {
    var padding: CGFloat = 16
    var border: Color = Theme.line
    var fill: Color = Theme.bg
    var radius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(fill)
                    .shadow(color: border, radius: 0, x: 0, y: 2)
            )
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(border, lineWidth: 2))
            .padding(.bottom, 2)
    }
}

extension View {
    func card(padding: CGFloat = 16, border: Color = Theme.line, fill: Color = Theme.bg) -> some View {
        modifier(OutlinedCard(padding: padding, border: border, fill: fill))
    }

    func paperCard(padding: CGFloat = 16) -> some View { card(padding: padding) }

    func sandBackground() -> some View { background(Theme.bg.ignoresSafeArea()) }

    /// Small uppercase label: "UNIT 2", "NEW WORD", "RECENTS".
    func capsLabel(_ color: Color = Theme.inkSoft, size: CGFloat = 14) -> some View {
        font(Theme.font(size, .heavy, relativeTo: .caption))
            .textCase(.uppercase)
            .tracking(1)
            .foregroundStyle(color)
    }
}

/// A tab's title bar, pinned above the scroll view so content never runs under the clock.
struct TabHeader<Trailing: View>: View {
    let title: String
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .center) {
            Text(title)
                .font(Theme.heading(28))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            trailing()
        }
        .frame(minHeight: 44)
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 8)
        .background(Theme.bg.ignoresSafeArea(edges: .top))
    }
}

extension TabHeader where Trailing == EmptyView {
    init(title: String) {
        self.title = title
        self.trailing = { EmptyView() }
    }
}

/// "Skill practice", "Daily quests": a section heading.
struct SectionTitle: View {
    let text: String
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(text).font(Theme.heading(24, relativeTo: .title2)).foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            if let trailing {
                Text(trailing).font(Theme.font(15, .bold, relativeTo: .subheadline)).foregroundStyle(Theme.inkSoft)
            }
        }
    }
}

// MARK: - Badges and icons

/// A round, raised icon with a shine: the practice rows' illustrations.
struct IconBadge: View {
    let symbol: String
    let color: Color
    let edge: Color
    var size: CGFloat = 64

    var body: some View {
        ZStack {
            Circle().fill(edge).offset(y: size * 0.06)
            Circle().fill(color)
            Circle().fill(.white.opacity(0.28))
                .frame(width: size * 0.3, height: size * 0.3)
                .offset(x: -size * 0.2, y: -size * 0.2)
            Image(systemName: symbol)
                .font(.system(size: size * 0.4, weight: .heavy))
                .foregroundStyle(.white)
                .shadow(color: edge, radius: 0, x: 0, y: 2)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// "30+", "NEW": a red pill on a card's corner.
struct CountBadge: View {
    let text: String
    var color: Color = Theme.red

    var body: some View {
        Text(text)
            .font(Theme.font(14, .heavy, relativeTo: .caption))
            .textCase(.uppercase)
            .tracking(0.6)
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(color))
            .overlay(Capsule().strokeBorder(Theme.bg, lineWidth: 2))
    }
}

/// "NEW WORD", "NEW GRAMMAR": a small icon and a coloured label above a title.
struct Tag: View {
    let text: String
    var symbol: String = "sparkles"
    var color: Color = Theme.purpleText

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .heavy))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(color))
            Text(text).capsLabel(color, size: 16)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A treasure chest: closed, with the lid just lifting, or open.
struct ChestImage: View {
    var open = false
    var ajar = false

    var body: some View {
        Image(open ? "ChestOpen" : ajar ? "ChestAjar" : "Chest").resizable().scaledToFit().accessibilityHidden(true)
    }
}

/// The streak flame with its face, flickering; its grey outline until you've practised today.
struct FlameView: View {
    var lit = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let flicker = SpriteLoop(cycle: [.init("", 0.55), .init("2", 0.45)])

    var body: some View {
        Group {
            if lit && !reduceMotion {
                SpriteView(loop: Self.flicker) { "FlameFace" + $0 }
            } else {
                Image("FlameFace").resizable().renderingMode(lit ? .original : .template).scaledToFit().foregroundStyle(Theme.stone)
            }
        }
        .accessibilityHidden(true)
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
                    .fill(Theme.green)
                    .frame(width: width)
                    .overlay(alignment: .top) {
                        Capsule().fill(Color.white.opacity(0.3))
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

/// Fleka the Dalmatian in his captain's cap, in five moods: a small hop when he turns up, then he breathes and wags his tail.
struct Mascot: View {
    var mood: MascotMood = .neutral
    @State private var landed = false
    @State private var breathe = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Group {
            if reduceMotion {
                Image(mood.image(mood.loop.still)).resizable().scaledToFit()
            } else {
                SpriteView(loop: mood.loop, image: mood.image)
            }
        }
        .scaleEffect(x: 1, y: breathe ? 1.012 : 1, anchor: .bottom)
        .scaleEffect(landed || reduceMotion ? 1 : 0.92, anchor: .bottom)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.55)) { landed = true }
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) { breathe = true }
        }
        .accessibilityHidden(true)
    }
}

/// Wraps its children onto new lines, like words in a sentence; rows can be centred. A child that is wider than
/// the whole layout is squeezed into it, so it never pushes the screen apart.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    var lineSpacing: CGFloat? = nil
    var centered = false

    private func rows(_ subviews: Subviews, maxWidth: CGFloat) -> [[(index: Int, size: CGSize)]] {
        var rows: [[(index: Int, size: CGSize)]] = [[]]
        var x: CGFloat = 0
        for (index, subview) in subviews.enumerated() {
            var size = subview.sizeThatFits(.unspecified)
            if size.width > maxWidth {
                size = subview.sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
                size.width = min(size.width, maxWidth)
            }
            // Half a point of slack: placing can get a hair less than was measured, and must wrap the same.
            if x > 0, x + size.width > maxWidth + 0.5 {
                rows.append([])
                x = 0
            }
            rows[rows.count - 1].append((index, size))
            x += size.width + spacing
        }
        return rows
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        let rows = rows(subviews, maxWidth: maxWidth)
        let gap = lineSpacing ?? spacing
        var width: CGFloat = 0
        var height: CGFloat = 0
        for (i, row) in rows.enumerated() {
            let rowWidth = row.reduce(0) { $0 + $1.size.width } + spacing * CGFloat(max(row.count - 1, 0))
            width = max(width, rowWidth)
            height += (row.map(\.size.height).max() ?? 0) + (i > 0 ? gap : 0)
        }
        return CGSize(width: centered && proposal.width != nil ? maxWidth : width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let gap = lineSpacing ?? spacing
        var y = bounds.minY
        for row in rows(subviews, maxWidth: bounds.width) {
            let rowWidth = row.reduce(0) { $0 + $1.size.width } + spacing * CGFloat(max(row.count - 1, 0))
            var x = centered ? bounds.minX + (bounds.width - rowWidth) / 2 : bounds.minX
            let rowHeight = row.map(\.size.height).max() ?? 0
            for item in row {
                subviews[item.index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(item.size))
                x += item.size.width + spacing
            }
            y += rowHeight + gap
        }
    }
}

/// A word tile for the sentence builder. A used tile leaves a grey placeholder of the same size.
struct WordTile: View {
    let text: String
    var hidden = false
    var tint: Color? = nil

    var body: some View {
        let border = tint ?? Theme.line
        Text(text)
            .font(Theme.font(19, .semibold, relativeTo: .title3))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .foregroundStyle(hidden ? Color.clear : (tint ?? Theme.ink))
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(hidden ? Theme.stone : (tint.map { $0.opacity(0.12) } ?? Theme.bg))
                    .shadow(color: hidden ? .clear : border, radius: 0, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(hidden ? Color.clear : border, lineWidth: 2)
            )
            .padding(.bottom, 2)
            .accessibilityHidden(hidden)
    }
}

/// A selectable answer: an outlined card that turns blue when picked, then green or red.
struct OptionButton: View {
    enum Look {
        case idle, selected, correct, wrong

        var border: Color {
            switch self {
            case .idle: return Theme.line
            case .selected: return Theme.blue
            case .correct: return Theme.green
            case .wrong: return Theme.red
            }
        }

        var fill: Color {
            switch self {
            case .idle: return Theme.bg
            case .selected: return Theme.blueTint
            case .correct: return Theme.greenTint
            case .wrong: return Theme.redTint
            }
        }
    }

    let text: AttributedString
    /// Shown instead of the text, which VoiceOver still reads.
    let picture: String?
    let look: Look
    /// Takes the height of its row, with at most two lines: for the pairs game.
    let fills: Bool
    let action: () -> Void

    init(text: String, picture: String? = nil, look: Look, fills: Bool = false, action: @escaping () -> Void) {
        self.text = AttributedString(text)
        self.picture = picture
        self.look = look
        self.fills = fills
        self.action = action
    }

    init(rich text: AttributedString, look: Look, action: @escaping () -> Void) {
        self.text = text
        picture = nil
        self.look = look
        self.fills = false
        self.action = action
    }

    private var ink: Color {
        switch look {
        case .idle: return Theme.ink
        case .selected: return Theme.blueText
        case .correct: return Theme.greenText
        case .wrong: return Theme.redText
        }
    }

    var body: some View {
        Button(action: action) {
            Group {
                if let picture {
                    PictureView(name: picture, size: 48).padding(.vertical, 6)
                } else {
                    Text(text)
                        .font(Theme.font(19, .semibold, relativeTo: .title3))
                        .multilineTextAlignment(.center)
                        .lineLimit(fills ? 2 : nil)
                        .minimumScaleFactor(fills ? 0.7 : 1)
                        .padding(.horizontal, fills ? 10 : 16)
                        .padding(.vertical, 14)
                }
            }
                .frame(maxWidth: .infinity, minHeight: fills ? 64 : 58, maxHeight: fills ? .infinity : nil)
                .foregroundStyle(ink)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(look.fill)
                        .shadow(color: look.border, radius: 0, x: 0, y: 2)
                )
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(look.border, lineWidth: 2))
                .padding(.bottom, 2)
        }
        .buttonStyle(PressableStyle())
        .accessibilityLabel(Text(text))
        .accessibilityAddTraits(look == .selected ? .isSelected : [])
        .accessibilityValue(look == .correct ? "correct" : look == .wrong ? "wrong" : "")
    }
}

/// The big speaker button and the slow one, for listening exercises.
struct ListenButtons: View {
    let play: (_ slow: Bool) -> Void

    var body: some View {
        HStack(alignment: .bottom, spacing: 16) {
            Button { play(false) } label: {
                Image(systemName: "speaker.wave.2.fill").font(.system(size: 40, weight: .bold))
            }
            .buttonStyle(ChunkyButtonStyle(.secondary, height: 120))
            .frame(width: 120)
            .accessibilityLabel("Play")
            Button { play(true) } label: {
                Image(systemName: "tortoise.fill").font(.system(size: 26, weight: .bold))
            }
            .buttonStyle(ChunkyButtonStyle(.secondary, height: 76))
            .frame(width: 76)
            .accessibilityLabel("Play slowly")
        }
        .frame(maxWidth: .infinity)
    }
}

/// A ring that fills up: the daily goal, a level, the next step.
struct ProgressRing: View {
    let value: Double
    var color: Color = Theme.gold
    var lineWidth: CGFloat = 6
    var track: Color = Theme.stone

    var body: some View {
        ZStack {
            Circle().stroke(track, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(value, 0), 1)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: value)
    }
}

/// A thick bar for quests, levels and goals, with "1 / 2" written inside if you like.
struct QuestBar: View {
    let value: Double
    var color: Color = Theme.gold
    var height: CGFloat = 14
    var label: String? = nil

    var body: some View {
        let fraction = min(max(value, 0), 1)
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.stone)
                if fraction > 0 {
                    Capsule()
                        .fill(color)
                        .frame(width: max(height, geo.size.width * CGFloat(fraction)))
                        .overlay(alignment: .top) {
                            Capsule().fill(Color.white.opacity(0.28))
                                .frame(height: max(2, height * 0.22))
                                .padding(.horizontal, height * 0.5)
                                .padding(.top, height * 0.18)
                        }
                }
            }
            .overlay {
                if let label {
                    Text(label)
                        .font(Theme.font(max(12, height * 0.62), .heavy, relativeTo: .caption))
                        .monospacedDigit()
                        .foregroundStyle(fraction >= 0.5 ? Color.white : Theme.inkSoft)
                        .shadow(color: .black.opacity(fraction >= 0.5 ? 0.18 : 0), radius: 0, x: 0, y: 1)
                }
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

    private static let colors: [Color] = [Theme.blue, Theme.gold, Theme.orange, Theme.green, Theme.purple, Theme.red]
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

    private var ink: Color { collected ? Theme.unitText(unit) : Theme.muted }

    var body: some View {
        ZStack {
            Circle()
                .fill(collected ? ink.opacity(0.1) : Theme.bg)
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
    var pips = true

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(status.tier > 0 ? Theme.tierColor(status.tier) : Theme.stone)
                    .shadow(color: status.tier > 0 ? Color.black.opacity(0.25) : Theme.stoneDark, radius: 0, x: 0, y: 3)
                Circle()
                    .strokeBorder(Color.white.opacity(status.tier > 0 ? 0.55 : 0.25), lineWidth: 3)
                    .padding(5)
                Image(systemName: status.icon)
                    .font(.system(size: size * 0.38, weight: .bold))
                    .foregroundStyle(status.tier > 0 ? Color.white : Theme.muted)
                    .shadow(color: .black.opacity(status.tier > 0 ? 0.3 : 0), radius: 0, x: 0, y: 1.5)
            }
            .frame(width: size, height: size)
            if pips {
                HStack(spacing: 3) {
                    ForEach(1...3, id: \.self) { tier in
                        Circle().fill(tier <= status.tier ? Theme.tierColor(tier) : Theme.stone).frame(width: 6, height: 6)
                    }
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

/// Your level in a gold ring.
struct LevelBadge: View {
    let level: PlayerLevel
    var size: CGFloat = 52

    var body: some View {
        ZStack {
            ProgressRing(value: level.fraction, color: Theme.gold, lineWidth: size * 0.1)
            Circle().fill(Theme.blueEdge).padding(size * 0.15)
            Text("\(level.number)")
                .font(Theme.heading(size * 0.38, relativeTo: .headline))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Level \(level.number), \(level.titleEn), \(level.toNext) XP to the next level")
    }
}

/// A stat in an outlined tile: icon, number and label.
struct StatTile: View {
    let icon: String
    let value: String
    let label: String
    var color: Color = Theme.blueText

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.title3.weight(.heavy))
                .foregroundStyle(color)
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 0) {
                Text(value).font(Theme.heading(21, relativeTo: .title3)).foregroundStyle(Theme.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Text(label).font(Theme.font(14, .semibold, relativeTo: .caption)).foregroundStyle(Theme.inkSoft)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
        .card(padding: 12)
        .accessibilityElement(children: .combine)
    }
}
