import SwiftUI
import UIKit

/// Colours that work in light and dark mode, and the rounded type used everywhere.
enum Theme {
    static let sea = adaptive(light: 0x1B74C9, dark: 0x5AB0F5)
    static let seaDark = adaptive(light: 0x135A9E, dark: 0x2F7FC2)
    static let green = adaptive(light: 0x58CC02, dark: 0x5DD40A)
    static let greenDark = adaptive(light: 0x46A302, dark: 0x3F9A00)
    static let red = adaptive(light: 0xFF4B4B, dark: 0xFF6363)
    static let redDark = adaptive(light: 0xD93434, dark: 0xC93A3A)
    static let sun = adaptive(light: 0xFFC800, dark: 0xFFD23F)
    static let sunDark = adaptive(light: 0xE0A400, dark: 0xCC9A00)
    static let flame = adaptive(light: 0xFF9600, dark: 0xFFA43A)
    static let ice = adaptive(light: 0x2FB4F0, dark: 0x7FD3FA)
    static let violet = adaptive(light: 0x9B5DE5, dark: 0xC29BFF)
    static let card = Color(.secondarySystemBackground)
    static let line = Color(.systemGray4)
    static let locked = Color(.systemGray4)
    static let lockedDark = Color(.systemGray3)
    static let muted = Color(.systemGray)

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    static func rounded(_ style: Font.TextStyle, _ weight: Font.Weight = .bold) -> Font {
        .system(style, design: .rounded, weight: weight)
    }

    static let correctTitles = ["Točno!", "Bravo!", "Super!", "Odlično!", "Savršeno!"]

    static func praise(combo: Int) -> String {
        correctTitles[min(max(combo - 1, 0), correctTitles.count - 1)]
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        let red = CGFloat((hex >> 16) & 0xFF) / 255
        let green = CGFloat((hex >> 8) & 0xFF) / 255
        let blue = CGFloat(hex & 0xFF) / 255
        self.init(red: red, green: green, blue: blue, alpha: 1)
    }
}

/// Markdown-lite for teaching text: **bold** marks the part that matters and is coloured.
func rich(_ markdown: String, accent: Color = Theme.sea) -> AttributedString {
    let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
    var string = (try? AttributedString(markdown: markdown, options: options)) ?? AttributedString(markdown)
    var strong: [Range<AttributedString.Index>] = []
    for run in string.runs {
        if let intent = run.inlinePresentationIntent, intent.contains(.stronglyEmphasized) {
            strong.append(run.range)
        }
    }
    for range in strong {
        string[range][AttributeScopes.SwiftUIAttributes.ForegroundColorAttribute.self] = accent
    }
    return string
}
