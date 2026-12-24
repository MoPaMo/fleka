import Foundation
import FlekaCore

/// What the app and its widgets share, kept in their app group: a snapshot of your streak, and the words and
/// questions the learning widgets draw from. Built into both targets.
enum WidgetShare {
    static let kind = "FlekaStreak"
    private static let key = "streak", deckKey = "deck"

    /// Sideloading signs with your own team and renames the group, so ask the bundle which one it got: AltStore
    /// lists it under ALTAppGroups, and any signer puts it in the provisioning profile. Nil: there is none.
    private static var defaults: UserDefaults? {
        let listed = Bundle.main.object(forInfoDictionaryKey: "ALTAppGroups") as? [String] ?? []
        let group = (listed + profileGroups() + ["group.com.mopamo.fleka"]).first {
            FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: $0) != nil
        }
        return group.flatMap { UserDefaults(suiteName: $0) }
    }

    static func write(_ snapshot: StreakSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults?.set(data, forKey: key)
    }

    static func read() -> StreakSnapshot? {
        defaults?.data(forKey: key).flatMap { try? JSONDecoder().decode(StreakSnapshot.self, from: $0) }
    }

    static func write(_ deck: WidgetDeck) {
        guard let data = try? JSONEncoder().encode(deck) else { return }
        defaults?.set(data, forKey: deckKey)
    }

    static func readDeck() -> WidgetDeck? {
        defaults?.data(forKey: deckKey).flatMap { try? JSONDecoder().decode(WidgetDeck.self, from: $0) }
    }

    private static func profileGroups() -> [String] {
        guard let url = Bundle.main.url(forResource: "embedded", withExtension: "mobileprovision"),
              let text = (try? Data(contentsOf: url)).flatMap({ String(data: $0, encoding: .isoLatin1) }),
              let start = text.range(of: "<?xml"), let end = text.range(of: "</plist>"),
              let plist = String(text[start.lowerBound..<end.upperBound]).data(using: .isoLatin1),
              let profile = try? PropertyListSerialization.propertyList(from: plist, format: nil) as? [String: Any],
              let entitlements = profile["Entitlements"] as? [String: Any] else { return [] }
        return entitlements["com.apple.security.application-groups"] as? [String] ?? []
    }
}
