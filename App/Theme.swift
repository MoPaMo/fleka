import SwiftUI

enum Theme {
    static let sea = Color(red: 0.106, green: 0.435, blue: 0.659)
    static let seaDark = Color(red: 0.067, green: 0.322, blue: 0.502)
    static let green = Color(red: 0.345, green: 0.737, blue: 0.196)
    static let greenDark = Color(red: 0.247, green: 0.576, blue: 0.118)
    static let red = Color(red: 0.898, green: 0.29, blue: 0.302)
    static let redDark = Color(red: 0.722, green: 0.176, blue: 0.196)
    static let sun = Color(red: 1.0, green: 0.757, blue: 0.2)
    static let flame = Color(red: 1.0, green: 0.55, blue: 0.1)

    static func rounded(_ style: Font.TextStyle, _ weight: Font.Weight = .bold) -> Font {
        .system(style, design: .rounded, weight: weight)
    }

    static let correctTitles = ["Točno!", "Bravo!", "Super!", "Odlično!", "Savršeno!"]

    static func praise(combo: Int) -> String {
        correctTitles[min(max(combo - 1, 0), correctTitles.count - 1)]
    }
}
