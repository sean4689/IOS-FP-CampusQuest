import SwiftUI

enum MagicTheme {

    // MARK: - Background (deep dark)

    static let background = LinearGradient(
        colors: [
            Color(hex: 0x2B1D16),
            Color(hex: 0x3A2920),
            Color(hex: 0x4A3428)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    // MARK: - Surface (light cards)

    static let parchment     = Color.white
    static let parchmentDeep = Color(hex: 0xE8D8B5)  // #E8D8B5
    static let panel         = Color(hex: 0xE8D8B5)  // #E8D8B5

    // MARK: - Text on cards (dark)

    static let ink      = Color(hex: 0x2B1D16)  // #2B1D16
    static let mutedInk = Color(hex: 0x4A3428)  // #4A3428

    // MARK: - Text on background (light)

    static let lightText     = Color(hex: 0xF4E7C1)
    static let lightTextMuted = Color(hex: 0xE8D8B5).opacity(0.7)

    // MARK: - Accents

    static let gold      = Color(hex: 0xD4AF37)  // #D4AF37
    static let goldLight = Color(hex: 0xC88A2A)   // #C88A2A
    static let ruby      = Color(red: 0.60, green: 0.14, blue: 0.11)
    static let emerald   = Color(red: 0.18, green: 0.50, blue: 0.32)

    static let urgentRed = Color(red: 0.85, green: 0.15, blue: 0.10)

    // MARK: - Shadows

    static let cardShadow = Color.black.opacity(0.3)

    static func urgencyColor(daysRemaining: Int?) -> Color {
        guard let days = daysRemaining else { return gold }
        if days > 7 { return gold }
        if days <= 0 { return urgentRed }
        let t = Double(7 - days) / 7.0
        return Color(
            red: 0.83 * (1 - t) + 0.85 * t,
            green: 0.69 * (1 - t) + 0.15 * t,
            blue: 0.22 * (1 - t) + 0.10 * t
        )
    }
}

extension Color {
    init(hex: UInt, opacity: Double = 1.0) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: opacity
        )
    }
}
