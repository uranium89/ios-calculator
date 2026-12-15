import SwiftUI

/// User-facing appearance override.
enum AppearanceMode: String, CaseIterable, Identifiable {
    case system
    case dark
    case light

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: "System"
        case .dark: "Dark"
        case .light: "Light"
        }
    }

    /// `nil` follows the system appearance.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .dark: .dark
        case .light: .light
        }
    }
}

/// Apple-inspired color tokens that adapt to the active color scheme.
struct CalculatorTheme {
    let colorScheme: ColorScheme

    private var isDark: Bool { colorScheme == .dark }

    var background: Color {
        isDark ? Color(hex: 0x000000) : Color(hex: 0xFFFFFF)
    }

    var displayPrimaryText: Color {
        isDark ? Color(hex: 0xFFFFFF) : Color(hex: 0x000000)
    }

    var displaySecondaryText: Color {
        isDark ? Color(hex: 0x8E8E93) : Color(hex: 0x6C6C70)
    }

    var digitButtonBackground: Color {
        isDark ? Color(hex: 0x333333) : Color(hex: 0xE5E5EA)
    }

    var digitButtonForeground: Color {
        isDark ? Color(hex: 0xFFFFFF) : Color(hex: 0x000000)
    }

    var functionButtonBackground: Color {
        isDark ? Color(hex: 0xA5A5A5) : Color(hex: 0xD1D1D6)
    }

    var functionButtonForeground: Color {
        Color(hex: 0x000000)
    }

    var scientificButtonBackground: Color {
        isDark ? Color(hex: 0x1C1C1E) : Color(hex: 0xF2F2F7)
    }

    var scientificButtonForeground: Color {
        isDark ? Color(hex: 0xFFFFFF) : Color(hex: 0x000000)
    }

    var operatorButtonBackground: Color {
        isDark ? Color(hex: 0xFF9F0A) : Color(hex: 0xFF9500)
    }

    var operatorButtonForeground: Color {
        Color(hex: 0xFFFFFF)
    }

    var activeOperatorBackground: Color {
        isDark ? Color(hex: 0xFFFFFF) : Color(hex: 0xFF9500)
    }

    var activeOperatorForeground: Color {
        isDark ? Color(hex: 0xFF9F0A) : Color(hex: 0xFFFFFF)
    }

    var sidebarBackground: Color {
        isDark ? Color(hex: 0x1C1C1E) : Color(hex: 0xF2F2F7)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}
