import SwiftUI

enum AppAppearance: String, CaseIterable {
    case dark
    case light

    var isDark: Bool { self == .dark }
}

/// Original Tessera design system:
/// - Dark Mode ("Obsidian Studio"): Deep midnight slate canvas, luminous electric teal & indigo accents.
/// - Light Mode ("Nordic Frost"): Architectural alabaster canvas, crisp white cards, ocean teal & cobalt accents.
struct TesseraTheme {
    let isDark: Bool

    // Surfaces
    var windowBackground: Color { isDark ? Color(hex: 0x0A0F17) : Color(hex: 0xEFF3F9) }
    var topBarBackground: Color { isDark ? Color(hex: 0x0E1521) : Color(hex: 0xF8FAFD) }
    var cardBackground: Color { isDark ? Color(hex: 0x111927) : Color(hex: 0xFFFFFF) }
    var cardElevated: Color { isDark ? Color(hex: 0x182336) : Color(hex: 0xEDF2F8) }
    var canvasBackground: Color { isDark ? Color(hex: 0x090E16) : Color(hex: 0xF4F7FC) }
    var drawerBackground: Color { isDark ? Color(hex: 0x0D1420) : Color(hex: 0xFAFBFD) }
    var modalBackground: Color { isDark ? Color(hex: 0x121B2B) : Color(hex: 0xFFFFFF) }

    // Borders & Sheens
    var border: Color { isDark ? Color(hex: 0x223047) : Color(hex: 0xD8E1EE) }
    var subtleBorder: Color { isDark ? Color(hex: 0x1A2538) : Color(hex: 0xE6ECF5) }
    var cardTopSheen: Color { isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.8) }

    // Primary Accent (Luminous Electric Teal / Ocean Teal) & Secondary Accent (Indigo)
    var accent: Color { isDark ? Color(hex: 0x14B8A6) : Color(hex: 0x0D9488) }
    var accentBright: Color { isDark ? Color(hex: 0x2DD4BF) : Color(hex: 0x14B8A6) }
    var secondaryAccent: Color { isDark ? Color(hex: 0x818CF8) : Color(hex: 0x4F46E5) }
    var accentSoftFill: Color { isDark ? Color(hex: 0x14B8A6).opacity(0.16) : Color(hex: 0x0D9488).opacity(0.12) }
    var accentRowHighlight: Color { isDark ? Color(hex: 0x12323A) : Color(hex: 0xE3F5F3) }
    var accentCalloutBorder: Color { isDark ? Color(hex: 0x1E5459) : Color(hex: 0x99E2D8) }
    var accentCalloutFill: Color { isDark ? Color(hex: 0x0E2229) : Color(hex: 0xEEFBF9) }
    var accentButtonGradient: LinearGradient {
        LinearGradient(
            colors: isDark
                ? [Color(hex: 0x14B8A6), Color(hex: 0x0EA5E9)]
                : [Color(hex: 0x0D9488), Color(hex: 0x0284C7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // Typography Colors
    var textPrimary: Color { isDark ? Color(hex: 0xF1F5F9) : Color(hex: 0x0F172A) }
    var textSecondary: Color { isDark ? Color(hex: 0x94A3B8) : Color(hex: 0x475569) }
    var textMuted: Color { isDark ? Color(hex: 0x64748B) : Color(hex: 0x8291A6) }

    // Pseudocode Surface (always crisp dark blueprint-navy for maximum code clarity)
    var codeBackground: Color { isDark ? Color(hex: 0x0B111C) : Color(hex: 0x131C2C) }
    var codeActiveRow: Color { isDark ? Color(hex: 0x112E38) : Color(hex: 0x183845) }
    var codeTextActive: Color { Color(hex: 0xF1F5F9) }
    var codeTextDimmed: Color { Color(hex: 0x64748B) }
    var codeLineNumber: Color { Color(hex: 0x475569) }
    var codeKeyword: Color { Color(hex: 0x38BDF8) }
    var codeOperator: Color { Color(hex: 0x2DD4BF) }
    var codeComment: Color { Color(hex: 0x64748B) }

    // Isometric 2.5D Architectural Palette
    var isoGridLine: Color { isDark ? Color(hex: 0x38BDF8).opacity(0.055) : Color(hex: 0x0F172A).opacity(0.055) }
    var isoGridDot: Color { isDark ? Color(hex: 0x2DD4BF).opacity(0.16) : Color(hex: 0x0D9488).opacity(0.18) }

    var isoTopLight: Color { isDark ? Color(hex: 0xE6EEF8) : Color(hex: 0xFFFFFF) }
    var isoTopAccent: Color { isDark ? Color(hex: 0x14B8A6) : Color(hex: 0x0D9488) }
    var isoTopDone: Color { isDark ? Color(hex: 0x6366F1) : Color(hex: 0x4F46E5) }
    var isoTopMuted: Color { isDark ? Color(hex: 0x243145) : Color(hex: 0xD5DFEC) }
    var isoTopRecessed: Color { isDark ? Color(hex: 0x151E2E) : Color(hex: 0xE2E9F3) }

    var isoLeftDark: Color { isDark ? Color(hex: 0x1A2538) : Color(hex: 0x1E293B) }
    var isoLeftLight: Color { isDark ? Color(hex: 0xC6D4E6) : Color(hex: 0xDCE5F2) }
    var isoLeftAccent: Color { isDark ? Color(hex: 0x0F766E) : Color(hex: 0x0F766E) }
    var isoLeftDone: Color { isDark ? Color(hex: 0x4338CA) : Color(hex: 0x3730A3) }
    var isoLeftMuted: Color { isDark ? Color(hex: 0x1B2638) : Color(hex: 0xC3CFE0) }

    var isoRightBase: Color { isDark ? Color(hex: 0xD4E2F2) : Color(hex: 0xEBF2FA) }
    var isoRightAccent: Color { isDark ? Color(hex: 0x0D5C57) : Color(hex: 0x115E59) }
    var isoRightDone: Color { isDark ? Color(hex: 0x312E81) : Color(hex: 0x312E81) }
    var isoRightMuted: Color { isDark ? Color(hex: 0x1F2C40) : Color(hex: 0xCBD6E5) }

    var isoFluteAccent: Color { isDark ? Color(hex: 0x2DD4BF).opacity(0.65) : Color(hex: 0x0D9488).opacity(0.45) }
    var isoFluteLight: Color { isDark ? Color(hex: 0x64748B).opacity(0.35) : Color(hex: 0x94A3B8).opacity(0.35) }
    var isoFluteMuted: Color { isDark ? Color(hex: 0x3B4C66).opacity(0.45) : Color(hex: 0x94A3B8).opacity(0.32) }

    var isoStroke: Color { isDark ? Color(hex: 0x0B1220) : Color(hex: 0x334155) }
    var isoTopGlint: Color { Color.white.opacity(isDark ? 0.42 : 0.72) }
    var isoCalloutBg: Color { isDark ? Color(hex: 0x131D2E) : Color(hex: 0x0F172A) }
    var isoCalloutBorder: Color { isDark ? Color(hex: 0x2A3D5A) : Color(hex: 0x334155) }
    var isoEdgeInactive: Color { isDark ? Color(hex: 0x475569) : Color(hex: 0x94A3B8) }
    var isoEdgeActive: Color { isDark ? Color(hex: 0x2DD4BF) : Color(hex: 0x0D9488) }
}

extension Color {
    init(hex: UInt32, opacity: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: opacity)
    }
}

struct TesseraCardModifier: ViewModifier {
    let theme: TesseraTheme
    var cornerRadius: CGFloat = 16
    var padding: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(theme.cardBackground)
                    .shadow(
                        color: Color.black.opacity(theme.isDark ? 0.22 : 0.05),
                        radius: theme.isDark ? 10 : 12,
                        y: theme.isDark ? 4 : 3
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(theme.border, lineWidth: 1)
            )
    }
}

extension View {
    func tesseraCard(_ theme: TesseraTheme, cornerRadius: CGFloat = 16, padding: CGFloat = 18) -> some View {
        modifier(TesseraCardModifier(theme: theme, cornerRadius: cornerRadius, padding: padding))
    }
}
