import SwiftUI
import UIKit

/// Fleka's design system: a dark slate page (white in light mode), outlined cards that stand on a
/// thicker bottom edge, bright accents, and heavy rounded type with uppercase buttons and labels.
enum Theme {
    // MARK: Neutrals

    /// The page.
    static let bg = adaptive(light: 0xFFFFFF, dark: 0x131F24)
    /// Filled panels: tooltips, input fields.
    static let surface = adaptive(light: 0xF7F7F7, dark: 0x202F36)
    /// Outlines and the bottom edge of cards.
    static let line = adaptive(light: 0xE5E5E5, dark: 0x37464F)
    static let ink = adaptive(light: 0x3C3C3C, dark: 0xF1F7FB)
    static let inkSoft = adaptive(light: 0x777777, dark: 0xA3B4BD)
    /// Disabled text and placeholders.
    static let muted = adaptive(light: 0xAFAFAF, dark: 0x52656D)
    /// Locked and disabled fills, and their edge.
    static let stone = adaptive(light: 0xE5E5E5, dark: 0x37464F)
    static let stoneDark = adaptive(light: 0xCECECE, dark: 0x27343A)

    // MARK: Accents: fill, the darker edge under it, the text that sits on it, and text on the page

    static let green = adaptive(light: 0x58CC02, dark: 0x93D333)
    static let greenEdge = adaptive(light: 0x58A700, dark: 0x79B933)
    static let onGreen = adaptive(light: 0xFFFFFF, dark: 0x131F24)
    static let greenText = adaptive(light: 0x58A700, dark: 0x93D333)
    static let greenTint = adaptive(light: 0xD7FFB8, dark: 0x1F3A1C)

    static let blue = adaptive(light: 0x1CB0F6, dark: 0x49C0F8)
    static let blueEdge = adaptive(light: 0x1899D6, dark: 0x1D9BD9)
    static let onBlue = adaptive(light: 0xFFFFFF, dark: 0x131F24)
    static let blueText = adaptive(light: 0x1899D6, dark: 0x49C0F8)
    static let blueTint = adaptive(light: 0xDDF4FF, dark: 0x1B3440)

    static let red = adaptive(light: 0xFF4B4B, dark: 0xFF5A5A)
    static let redEdge = adaptive(light: 0xEA2B2B, dark: 0xD93A3A)
    static let redText = adaptive(light: 0xEA2B2B, dark: 0xFF6B6B)
    static let redTint = adaptive(light: 0xFFDFE0, dark: 0x3D2226)

    static let purple = adaptive(light: 0xCE82FF, dark: 0xCE82FF)
    static let purpleEdge = adaptive(light: 0xA568CC, dark: 0xA568CC)
    static let purpleText = adaptive(light: 0xA560E8, dark: 0xCE82FF)

    static let gold = adaptive(light: 0xFFC800, dark: 0xFFC800)
    static let goldEdge = adaptive(light: 0xE0A800, dark: 0xD9A800)
    static let goldText = adaptive(light: 0xCD9900, dark: 0xFFC800)

    static let orange = adaptive(light: 0xFF9600, dark: 0xFF9600)
    static let orangeEdge = adaptive(light: 0xE08600, dark: 0xD97E00)
    static let orangeText = adaptive(light: 0xE07A00, dark: 0xFF9600)

    static let teal = adaptive(light: 0x1CC6A4, dark: 0x2CD3B1)
    static let tealEdge = adaptive(light: 0x14A386, dark: 0x1BA88C)
    static let tealText = adaptive(light: 0x0A8570, dark: 0x2CD3B1)
    static let ice = adaptive(light: 0x5ACBFF, dark: 0x84D8FF)
    /// The review on the path, deep enough for white text.
    static let review = adaptive(light: 0x0DA58A, dark: 0x0DA58A)
    static let reviewEdge = adaptive(light: 0x0A8570, dark: 0x0A8570)

    /// Dark text for gold and other light fills, in both modes.
    static let onLight = Color(UIColor(hex: 0x2B2B2B))

    // MARK: Units: each part of the journey has its colour (deep enough for white titles)

    static func unitFill(_ unit: Int) -> Color {
        switch (max(unit, 1) - 1) % 6 {
        case 0: return adaptive(light: 0x46A302, dark: 0x46A302)
        case 1: return adaptive(light: 0xA560E8, dark: 0xA560E8)
        case 2: return adaptive(light: 0x1899D6, dark: 0x1899D6)
        case 3: return adaptive(light: 0xE07A00, dark: 0xE07A00)
        case 4: return adaptive(light: 0x0DA58A, dark: 0x0DA58A)
        default: return adaptive(light: 0xE03131, dark: 0xE03131)
        }
    }

    static func unitEdge(_ unit: Int) -> Color {
        switch (max(unit, 1) - 1) % 6 {
        case 0: return adaptive(light: 0x378001, dark: 0x378001)
        case 1: return adaptive(light: 0x8447C2, dark: 0x8447C2)
        case 2: return adaptive(light: 0x1478AA, dark: 0x1478AA)
        case 3: return adaptive(light: 0xB36100, dark: 0xB36100)
        case 4: return adaptive(light: 0x0A8570, dark: 0x0A8570)
        default: return adaptive(light: 0xB32626, dark: 0xB32626)
        }
    }

    /// A unit's colour as text or an icon on the page.
    static func unitText(_ unit: Int) -> Color {
        switch (max(unit, 1) - 1) % 6 {
        case 0: return greenText
        case 1: return purpleText
        case 2: return blueText
        case 3: return orangeText
        case 4: return adaptive(light: 0x0DA58A, dark: 0x2CD3B1)
        default: return redText
        }
    }

    // MARK: Achievement tiers

    static let bronze = adaptive(light: 0xCD7F32, dark: 0xD9904A)
    static let silver = adaptive(light: 0x9AA6B2, dark: 0xB4C1CB)

    static func tierColor(_ tier: Int) -> Color {
        switch tier {
        case 1: return bronze
        case 2: return silver
        case 3: return gold
        default: return stone
        }
    }

    // MARK: Type

    /// SF Rounded at a point size that still follows Dynamic Type.
    static func font(_ size: CGFloat, _ weight: Font.Weight = .bold, relativeTo style: Font.TextStyle = .body) -> Font {
        let scaled = UIFontMetrics(forTextStyle: style.uiStyle).scaledValue(for: size)
        return .system(size: scaled, weight: weight, design: .rounded)
    }

    static func rounded(_ style: Font.TextStyle, _ weight: Font.Weight = .bold) -> Font {
        .system(style, design: .rounded, weight: weight)
    }

    /// Headings: heavy rounded.
    static func heading(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        font(size, .heavy, relativeTo: style)
    }

    /// Older name for headings.
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        heading(size, relativeTo: style)
    }

    static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    static let correctTitles = ["Točno!", "Bravo!", "Super!", "Odlično!", "Savršeno!"]

    static func praise(combo: Int) -> String {
        correctTitles[min(max(combo - 1, 0), correctTitles.count - 1)]
    }

    // MARK: Older names, mapped onto the system above

    static let sand = bg
    static let paper = bg
    static let sea = blueText
    static let seaFill = blue
    static let seaFillEdge = blueEdge
    static let olive = greenText
    static let oliveDark = greenEdge
    static let oliveFill = green
    static let oliveFillEdge = greenEdge
    static let coral = redText
    static let coralDark = redEdge
    static let coralFill = red
    static let coralFillEdge = redEdge
    static let terracotta = orangeText
    static let terracottaFill = orange
    static let terracottaFillEdge = orangeEdge
    static let sun = gold
    static let sunDark = goldText
    static let onSun = onLight
    static let lavender = purpleText
    static let lavenderFill = purple
    static let lavenderFillEdge = purpleEdge
    static let violet = purpleText
    static let foam = blueTint
    static let flame = orangeText
    static let card = bg
    static let locked = stone
}

extension Font.TextStyle {
    var uiStyle: UIFont.TextStyle {
        switch self {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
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
func rich(_ markdown: String, accent: Color = Theme.blueText, style: Font.TextStyle = .body,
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
