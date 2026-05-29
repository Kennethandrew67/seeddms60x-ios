import SwiftUI

/// Mandiri Taspen brand tokens — mirrors the RN app's `lib/theme.ts`.
/// All colors are sRGB hex; spacing/radius/font sizes are CGFloat.
///
/// Use as:
///   Color.brandPrimary        // navy
///   Theme.Spacing.lg          // 16
///   Theme.FontSize.title      // 22
enum Theme {
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 6
        static let md: CGFloat = 10
        static let lg: CGFloat = 14
        static let xl: CGFloat = 18
        static let pill: CGFloat = 999
    }

    enum FontSize {
        static let caption: CGFloat = 11
        static let small: CGFloat = 13
        static let body: CGFloat = 15
        static let title: CGFloat = 17
        static let largeTitle: CGFloat = 22
    }
}

// MARK: - Brand color palette
extension Color {
    // Navy (primary) scale
    static let brandPrimary    = Color(hex: 0x003D7A)
    static let brandPrimary50  = Color(hex: 0xE8F0F8)
    static let brandPrimary100 = Color(hex: 0xC9DCEC)
    static let brandPrimary700 = Color(hex: 0x002D5C)
    static let brandPrimary900 = Color(hex: 0x001F4D)

    // Gold accent
    static let brandAccent   = Color(hex: 0xFFAB00)
    static let brandAccent50 = Color(hex: 0xFFF8E1)
    static let brandAccent600 = Color(hex: 0xE69500)

    // Surfaces
    static let brandBackground   = Color(hex: 0xF6F8FB)
    static let brandSurface      = Color(hex: 0xFFFFFF)
    static let brandSurfaceAlt   = Color(hex: 0xF9FAFB)

    // Borders
    static let brandBorder       = Color(hex: 0xE5E7EB)
    static let brandBorderStrong = Color(hex: 0xD1D5DB)

    // Text
    static let brandText       = Color(hex: 0x0F172A)
    static let brandTextBody   = Color(hex: 0x374151)
    static let brandTextMuted  = Color(hex: 0x6B7280)
    static let brandTextFaint  = Color(hex: 0x9CA3AF)

    // Semantic
    static let brandDanger  = Color(hex: 0xDC2626)
    static let brandDanger50 = Color(hex: 0xFEF2F2)
    static let brandWarning = Color(hex: 0xF59E0B)
    static let brandSuccess = Color(hex: 0x10B981)
    static let brandSuccess50 = Color(hex: 0xECFDF5)
    static let brandInfo    = Color(hex: 0x0891B2)
}

// MARK: - Hex color initializer
extension Color {
    /// Construct a `Color` from a 24-bit RGB hex literal: `Color(hex: 0xFFAB00)`.
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }
}
