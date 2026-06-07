import SwiftUI

/// The app's visual design tokens — a clean, modern **white & blue** theme.
///
/// Colors are defined programmatically (no asset catalog) so the package stays
/// self-contained. Read it from the environment via `@Environment(\.theme)`.
public struct Theme: Sendable {
    public var accent: Color
    public var accentStrong: Color
    public var accentSoft: Color
    public var background: Color
    public var surface: Color
    public var surfaceElevated: Color
    public var border: Color
    public var textPrimary: Color
    public var textSecondary: Color
    public var shadow: Color

    /// Diagonal blue gradient used for primary surfaces and cover placeholders.
    public var accentGradient: LinearGradient {
        LinearGradient(
            colors: [accentStrong, accent],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// Soft top-to-bottom window backdrop (near-white with a hint of blue).
    public var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [background, accentSoft.opacity(0.35)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

public extension Theme {
    /// The default white & blue light theme.
    static let light = Theme(
        accent: Color(.sRGB, red: 0.145, green: 0.388, blue: 0.922),       // #2563EB
        accentStrong: Color(.sRGB, red: 0.114, green: 0.306, blue: 0.847),  // #1D4ED8
        accentSoft: Color(.sRGB, red: 0.937, green: 0.965, blue: 1.0),      // #EFF6FF
        background: Color(.sRGB, red: 0.969, green: 0.976, blue: 0.988),    // #F7F9FC
        surface: Color.white,
        surfaceElevated: Color.white,
        border: Color(.sRGB, red: 0.886, green: 0.910, blue: 0.941),        // #E2E8F0
        textPrimary: Color(.sRGB, red: 0.059, green: 0.090, blue: 0.165),   // #0F172A
        textSecondary: Color(.sRGB, red: 0.392, green: 0.455, blue: 0.545), // #64748B
        shadow: Color(.sRGB, red: 0.145, green: 0.388, blue: 0.922).opacity(0.18)
    )
}

private struct ThemeKey: EnvironmentKey {
    static let defaultValue: Theme = .light
}

public extension EnvironmentValues {
    var theme: Theme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}
