import UIKit

/// Haptic feedback, unless switched off in Settings.
///
/// The generators are kept, prepared ahead of time and attached to the app's window, as UIKit asks
/// since iOS 17.5, so a tap is felt at once instead of after the Taptic Engine wakes up.
@MainActor
enum Haptics {
    private static var on: Bool { Settings.flag(Settings.haptics) }

    @MainActor
    private final class Engine {
        let view: UIView?
        let light: UIImpactFeedbackGenerator
        let medium: UIImpactFeedbackGenerator
        let heavy: UIImpactFeedbackGenerator
        let notify: UINotificationFeedbackGenerator
        let selection: UISelectionFeedbackGenerator

        init(view: UIView?) {
            self.view = view
            if #available(iOS 17.5, *), let view {
                light = UIImpactFeedbackGenerator(style: .light, view: view)
                medium = UIImpactFeedbackGenerator(style: .medium, view: view)
                heavy = UIImpactFeedbackGenerator(style: .heavy, view: view)
                notify = UINotificationFeedbackGenerator(view: view)
                selection = UISelectionFeedbackGenerator(view: view)
            } else {
                light = UIImpactFeedbackGenerator(style: .light)
                medium = UIImpactFeedbackGenerator(style: .medium)
                heavy = UIImpactFeedbackGenerator(style: .heavy)
                notify = UINotificationFeedbackGenerator()
                selection = UISelectionFeedbackGenerator()
            }
        }

        private var point: CGPoint {
            guard let view else { return .zero }
            return CGPoint(x: view.bounds.midX, y: view.bounds.midY)
        }

        func prepare() {
            light.prepare()
            medium.prepare()
            notify.prepare()
            selection.prepare()
        }

        func impact(_ generator: UIImpactFeedbackGenerator, intensity: CGFloat) {
            if #available(iOS 17.5, *), view != nil {
                generator.impactOccurred(intensity: intensity, at: point)
            } else {
                generator.impactOccurred(intensity: intensity)
            }
            generator.prepare()
        }

        func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
            if #available(iOS 17.5, *), view != nil {
                notify.notificationOccurred(type, at: point)
            } else {
                notify.notificationOccurred(type)
            }
            notify.prepare()
        }

        func selectionChanged() {
            if #available(iOS 17.5, *), view != nil {
                selection.selectionChanged(at: point)
            } else {
                selection.selectionChanged()
            }
            selection.prepare()
        }
    }

    private static var engine: Engine?

    /// The generators for the key window, made again if the window changed.
    private static var current: Engine {
        let window = UIApplication.shared.connectedScenes
            .compactMap { ($0 as? UIWindowScene)?.keyWindow }
            .first
        if let engine, engine.view === window { return engine }
        let made = Engine(view: window)
        engine = made
        return made
    }

    /// Wakes the Taptic Engine, e.g. when a lesson starts.
    static func prepare() {
        guard on else { return }
        current.prepare()
    }

    /// A tile, an option or a card.
    static func tap() {
        guard on else { return }
        current.impact(current.light, intensity: 1)
    }

    /// A big button going down.
    static func press() {
        guard on else { return }
        current.impact(current.medium, intensity: 0.75)
    }

    /// Switching tabs, pages or a toggle.
    static func select() {
        guard on else { return }
        current.selectionChanged()
    }

    static func success() {
        guard on else { return }
        current.notification(.success)
    }

    static func error() {
        guard on else { return }
        current.notification(.error)
    }

    static func heavy() {
        guard on else { return }
        current.impact(current.heavy, intensity: 1)
    }

    /// A finished lesson, a new stamp, a level: a knock, then a success buzz.
    static func celebrate() {
        guard on else { return }
        current.impact(current.heavy, intensity: 1)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { success() }
    }
}
