import SwiftUI

/// Big rounded button with a solid "3D" edge that presses down.
struct ChunkyButtonStyle: ButtonStyle {
    var fill: Color = Theme.sea
    var edge: Color = Theme.seaDark

    func makeBody(configuration: ButtonStyleConfiguration) -> some View {
        ChunkyButton(configuration: configuration, fill: fill, edge: edge)
    }

    private struct ChunkyButton: View {
        let configuration: ButtonStyleConfiguration
        let fill: Color
        let edge: Color
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            let pressed = configuration.isPressed
            configuration.label
                .font(Theme.rounded(.headline))
                .foregroundStyle(isEnabled ? Color.white : Color.secondary)
                .frame(maxWidth: .infinity, minHeight: 52)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isEnabled ? fill : Color(.systemGray5))
                        .shadow(color: isEnabled ? edge : Color(.systemGray3), radius: 0, x: 0, y: pressed ? 0 : 4)
                )
                .offset(y: pressed ? 4 : 0)
                .animation(.spring(response: 0.2, dampingFraction: 0.6), value: pressed)
        }
    }
}

struct LessonProgressBar: View {
    let value: Double

    var body: some View {
        GeometryReader { geo in
            let fraction = CGFloat(min(max(value, 0.0), 1.0))
            let width: CGFloat = max(14, geo.size.width * fraction)
            ZStack(alignment: .leading) {
                Capsule().fill(Color(.systemGray5))
                Capsule()
                    .fill(Theme.green)
                    .frame(width: width)
            }
        }
        .frame(height: 14)
        .animation(.spring(response: 0.45, dampingFraction: 0.75), value: value)
    }
}

/// Fleka the Dalmatian, gently bouncing.
struct Mascot: View {
    var cheering = false
    @State private var bounce = false

    var body: some View {
        Image("Fleka")
            .resizable()
            .scaledToFit()
            .rotationEffect(.degrees(cheering ? (bounce ? -5 : 5) : 0))
            .scaleEffect(bounce ? 1.04 : 1)
            .onAppear {
                withAnimation(.easeInOut(duration: cheering ? 0.45 : 1.1).repeatForever(autoreverses: true)) {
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
                    .fill(hidden ? Color(.systemGray5) : Color(.systemBackground))
                    .shadow(color: hidden ? .clear : Color(.systemGray4), radius: 0, x: 0, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color(.systemGray4), lineWidth: hidden ? 0 : 1.5)
            )
    }
}

/// A selectable answer for pick-the-form and ending exercises.
struct OptionButton: View {
    let text: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(Theme.rounded(.title3, .semibold))
                .frame(maxWidth: .infinity, minHeight: 54)
                .foregroundStyle(selected ? Theme.sea : Color.primary)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(selected ? Theme.sea.opacity(0.12) : Color(.systemBackground))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(selected ? Theme.sea : Color(.systemGray4), lineWidth: 2)
                )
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
                    .frame(width: 76, height: 64)
            }
            .buttonStyle(ChunkyButtonStyle())
            .frame(width: 76)
            Button { play(true) } label: {
                Image(systemName: "tortoise.fill").font(.title3)
                    .frame(width: 56, height: 48)
            }
            .buttonStyle(ChunkyButtonStyle())
            .frame(width: 56)
        }
    }
}
