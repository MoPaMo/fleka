import SwiftUI

/// The icons Fleka can have on the Home Screen, drawn by APP_ICONS in tools/art/draw_fleka.py under the same names.
enum HomeIcon: String, CaseIterable, Identifiable {
    case closeUp = "AppIcon"
    case captain = "AppIconCaptain"
    case swimmer = "AppIconSwimmer"
    case laughing = "AppIconLaughing"
    case scarf = "AppIconScarf"
    case first = "AppIconFirst"

    var id: String { rawValue }

    var name: String {
        switch self {
        case .closeUp: return "Close-up"
        case .captain: return "Captain"
        case .swimmer: return "Swimmer"
        case .laughing: return "Laughing"
        case .scarf: return "Scarf"
        case .first: return "Classic"
        }
    }

    /// What iOS shows now. It remembers the choice itself, and has no name for the app's own icon.
    @MainActor static var current: HomeIcon {
        UIApplication.shared.alternateIconName.flatMap(HomeIcon.init(rawValue:)) ?? .closeUp
    }

    @MainActor func use() async throws {
        try await UIApplication.shared.setAlternateIconName(self == .closeUp ? nil : rawValue)
    }
}

/// The app icon section in Settings: tap a picture and the Home Screen changes.
struct IconSection: View {
    @State private var current = HomeIcon.closeUp
    @State private var failed = false

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        Section {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(HomeIcon.allCases) { icon in
                    Button { choose(icon) } label: { tile(icon) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(icon.name)
                        .accessibilityAddTraits(icon == current ? .isSelected : [])
                }
            }
            .padding(.vertical, 8)
        } header: {
            Text("App icon")
        } footer: {
            if failed { Text("iOS didn't change the icon. Try again.").foregroundStyle(Theme.redText) }
        }
        .onAppear { current = HomeIcon.current }
    }

    private func tile(_ icon: HomeIcon) -> some View {
        let chosen = icon == current
        return VStack(spacing: 8) {
            Image("Preview" + icon.rawValue)
                .resizable()
                .scaledToFit()
                .frame(width: 72, height: 72)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay {
                    // The close-up is white, so it needs an edge on a white page.
                    RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Theme.line, lineWidth: 1)
                }
                .padding(4)
                .overlay {
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(chosen ? Theme.blue : .clear, lineWidth: 3)
                }
            Text(icon.name)
                .font(Theme.font(15, chosen ? .bold : .medium, relativeTo: .footnote))
                .foregroundStyle(chosen ? Theme.blueText : Theme.ink)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }

    private func choose(_ icon: HomeIcon) {
        guard icon != current else { return }
        Haptics.select()
        Task { @MainActor in
            do {
                try await icon.use()
                current = icon
                failed = false
            } catch {
                failed = true
            }
        }
    }
}
