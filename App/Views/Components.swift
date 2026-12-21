import SwiftUI

/// Big rounded button with a solid "3D" edge that presses down.
struct ChunkyButtonStyle: ButtonStyle {
    var fill: Color = Theme.sea
    var edge: Color = Theme.seaDark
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
                .foregroundStyle(isEnabled ? text : Color.secondary)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isEnabled ? fill : Theme.locked)
                        .shadow(color: isEnabled ? edge : Theme.lockedDark, radius: 0, x: 0, y: pressed ? 0 : 4)
                )
                .offset(y: pressed ? 4 : 0)
                .animation(.spring(response: 0.2, dampingFraction: 0.6), value: pressed)
        }
    }
}

/// A quieter button: outlined, for "I don't know", "Skip" and the like.
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .font(Theme.rounded(.headline))
            .foregroundStyle(Color.secondary)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color(.systemBackground))
                    .shadow(color: Theme.line, radius: 0, x: 0, y: pressed ? 0 : 4)
            )
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 2))
            .offset(y: pressed ? 4 : 0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: pressed)
    }
}

struct LessonProgressBar: View {
    let value: Double

    var body: some View {
        GeometryReader { geo in
            let fraction = CGFloat(min(max(value, 0.0), 1.0))
            let width: CGFloat = max(16, geo.size.width * fraction)
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.locked.opacity(0.6))
                Capsule()
                    .fill(Theme.green)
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
    }
}

/// Fleka the Dalmatian, in four moods, gently bouncing.
struct Mascot: View {
    enum Mood: String {
        case neutral = "Fleka", happy = "FlekaHappy", oops = "FlekaOops", cheer = "FlekaCheer"
    }

    var mood: Mood = .neutral
    @State private var bounce = false

    var body: some View {
        Image(mood.rawValue)
            .resizable()
            .scaledToFit()
            .rotationEffect(.degrees(mood == .cheer ? (bounce ? -6 : 6) : 0))
            .scaleEffect(bounce ? 1.05 : 1)
            .onAppear {
                withAnimation(.easeInOut(duration: mood == .cheer ? 0.4 : 1.1).repeatForever(autoreverses: true)) {
                    bounce = true
                }
            }
            .accessibilityLabel("Fleka the Dalmatian")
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

    var body: some View {
        Text(text)
            .font(Theme.rounded(.title3, .semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .foregroundStyle(hidden ? Color.clear : Color.primary)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(hidden ? Theme.locked.opacity(0.5) : Color(.systemBackground))
                    .shadow(color: hidden ? .clear : Theme.line, radius: 0, x: 0, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Theme.line, lineWidth: hidden ? 0 : 2)
            )
    }
}

/// A selectable answer. After checking, it turns green or red.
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
        case .correct: return Theme.green
        case .wrong: return Theme.red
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
                .foregroundStyle(look == .idle ? Color.primary : tint)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(look == .idle ? Color(.systemBackground) : tint.opacity(0.14))
                        .shadow(color: tint.opacity(look == .idle ? 1 : 0.6), radius: 0, x: 0, y: 3)
                )
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(tint, lineWidth: 2))
        }
        .buttonStyle(.plain)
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
            Button { play(true) } label: {
                Image(systemName: "tortoise.fill").font(.title3)
                    .frame(width: 60, height: 52)
            }
            .buttonStyle(ChunkyButtonStyle())
            .frame(width: 60)
        }
    }
}

/// A ring that fills up: the daily goal.
struct ProgressRing: View {
    let value: Double
    var color: Color = Theme.flame
    var lineWidth: CGFloat = 6

    var body: some View {
        ZStack {
            Circle().stroke(Theme.locked.opacity(0.6), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: CGFloat(min(max(value, 0), 1)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: value)
    }
}

/// A simple horizontal bar for quests and goals.
struct QuestBar: View {
    let value: Double
    var color: Color = Theme.sun

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.locked.opacity(0.6))
                Capsule().fill(color).frame(width: max(10, geo.size.width * CGFloat(min(max(value, 0), 1))))
            }
        }
        .frame(height: 12)
    }
}

/// Confetti for finished lessons: a burst that falls for a few seconds, then stops drawing.
struct ConfettiView: View {
    private struct Piece {
        let x: Double, vx: Double, vy: Double, spin: Double, size: Double, color: Int
    }

    private static let colors: [Color] = [Theme.green, Theme.sun, Theme.sea, Theme.red, Theme.flame, Theme.violet]
    @State private var start = Date()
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
    }
}
