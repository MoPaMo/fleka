import SwiftUI
import UIKit

/// Jadran: the colours of the Adriatic coast (sea, sand, terracotta roofs, sun, olives, lavender),
/// a soft serif for display type, and SF Rounded for everything you read and tap.
enum Theme {
    // Surfaces and ink
    static let sand = adaptive(light: 0xF7F1E6, dark: 0x0B1A24)
    static let paper = adaptive(light: 0xFFFDF8, dark: 0x13283B)
    static let line = adaptive(light: 0xE4D9C5, dark: 0x234560)
    static let ink = adaptive(light: 0x1F2A33, dark: 0xF3EAD8)
    static let inkSoft = adaptive(light: 0x5E6A72, dark: 0xA9B7C2)

    // Sea
    static let sea = adaptive(light: 0x0E5A8A, dark: 0x4BA8E6)
    static let seaDark = adaptive(light: 0x0A4167, dark: 0x1F6FA3)
    static let water = adaptive(light: 0xD7ECF6, dark: 0x0F3149)
    static let foam = adaptive(light: 0xEDF7FB, dark: 0x16405E)

    // Accents
    static let terracotta = adaptive(light: 0xD9573B, dark: 0xF07A5C)
    static let terracottaDark = adaptive(light: 0xA63B24, dark: 0xB4503A)
    static let sun = adaptive(light: 0xF2B33D, dark: 0xF5C55A)
    static let sunDark = adaptive(light: 0xB9800F, dark: 0xB98A2A)
    static let olive = adaptive(light: 0x5B9A2A, dark: 0x8DC452)
    static let oliveDark = adaptive(light: 0x3E6D1A, dark: 0x5E8C31)
    static let coral = adaptive(light: 0xD64535, dark: 0xF0705E)
    static let coralDark = adaptive(light: 0xA32F22, dark: 0xB24A3C)
    static let lavender = adaptive(light: 0x7E6BB8, dark: 0xB3A4E6)
    static let lavenderDark = adaptive(light: 0x5A4B8F, dark: 0x7D6DB8)
    static let stone = adaptive(light: 0xE8DFCE, dark: 0x1C3549)
    static let stoneDark = adaptive(light: 0xC9BCA3, dark: 0x2B4E6B)
    static let ice = adaptive(light: 0x3FA9E0, dark: 0x7CCBF0)

    // Fills that carry white text or icons: the same in light mode, deeper in dark mode,
    // where the accent colours above are brightened for text on navy.
    static let seaFill = adaptive(light: 0x0E5A8A, dark: 0x2878B8)
    static let seaFillEdge = adaptive(light: 0x0A4167, dark: 0x1A5687)
    static let terracottaFill = adaptive(light: 0xD9573B, dark: 0xC8553A)
    static let terracottaFillEdge = adaptive(light: 0xA63B24, dark: 0x8E3826)
    static let oliveFill = adaptive(light: 0x5B9A2A, dark: 0x4E8A24)
    static let oliveFillEdge = adaptive(light: 0x3E6D1A, dark: 0x33601A)
    static let coralFill = adaptive(light: 0xD64535, dark: 0xC9483A)
    static let coralFillEdge = adaptive(light: 0xA32F22, dark: 0x8C2F25)
    static let lavenderFill = adaptive(light: 0x7E6BB8, dark: 0x6E5CB0)
    static let lavenderFillEdge = adaptive(light: 0x5A4B8F, dark: 0x4D3F87)
    /// Dark text for sun-yellow buttons, in both modes.
    static let onSun = Color(UIColor(hex: 0x1F2A33))

    // Achievement tiers
    static let bronze = adaptive(light: 0xB9733F, dark: 0xD08E5B)
    static let silver = adaptive(light: 0x8D9BA6, dark: 0xB4C1CB)
    static let gold = adaptive(light: 0xE0A21E, dark: 0xF2BE45)

    // Names the lesson screens grew up with
    static let green = olive
    static let greenDark = oliveDark
    static let red = coral
    static let redDark = coralDark
    static let flame = terracotta
    static let violet = lavender
    static let card = paper
    static let locked = stone
    static let lockedDark = stoneDark
    static let muted = inkSoft

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    static func rounded(_ style: Font.TextStyle, _ weight: Font.Weight = .bold) -> Font {
        .system(style, design: .rounded, weight: weight)
    }

    /// The display face (Fraunces, renamed Fleka Display): titles, town names, big numbers.
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .custom("FlekaDisplay-Bold", size: size, relativeTo: style)
    }

    static func tierColor(_ tier: Int) -> Color {
        switch tier {
        case 1: return bronze
        case 2: return silver
        case 3: return gold
        default: return stoneDark
        }
    }

    /// A region's colour as a fill behind white text.
    static func regionFill(_ unit: Int) -> Color {
        switch unit {
        case 1: return seaFill
        case 2: return terracottaFill
        case 3: return lavenderFill
        case 4: return oliveFill
        default: return seaFillEdge
        }
    }

    /// One accent per region of the journey.
    static func regionColor(_ unit: Int) -> Color {
        switch unit {
        case 1: return sea
        case 2: return terracotta
        case 3: return lavender
        case 4: return olive
        default: return seaDark
        }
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

/// Markdown-lite for teaching text: **bold** marks the part that matters and is coloured;
/// *italic* marks English examples. SF Rounded has no italic face, so those runs switch to
/// the default design in italic, at the same text style.
func rich(_ markdown: String, accent: Color = Theme.sea, style: Font.TextStyle = .body,
          weight: Font.Weight = .medium) -> AttributedString {
    let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
    var string = (try? AttributedString(markdown: markdown, options: options)) ?? AttributedString(markdown)
    var strong: [Range<AttributedString.Index>] = []
    var italic: [Range<AttributedString.Index>] = []
    for run in string.runs {
        guard let intent = run.inlinePresentationIntent else { continue }
        if intent.contains(.stronglyEmphasized) { strong.append(run.range) }
        if intent.contains(.emphasized) { italic.append(run.range) }
    }
    for range in strong {
        string[range][AttributeScopes.SwiftUIAttributes.ForegroundColorAttribute.self] = accent
    }
    for range in italic {
        string[range][AttributeScopes.SwiftUIAttributes.FontAttribute.self] =
            Font.system(style, design: .default, weight: weight).italic()
    }
    return string
}
