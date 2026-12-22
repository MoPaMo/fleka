import UIKit

@MainActor
enum Haptics {
    private static var on: Bool { Settings.flag(Settings.haptics) }
    static func success() { if on { UINotificationFeedbackGenerator().notificationOccurred(.success) } }
    static func error() { if on { UINotificationFeedbackGenerator().notificationOccurred(.error) } }
    static func tap() { if on { UIImpactFeedbackGenerator(style: .light).impactOccurred() } }
    static func heavy() { if on { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() } }
}
