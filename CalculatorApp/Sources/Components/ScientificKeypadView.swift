import CalculatorCore
import SwiftUI

/// Full Apple-parity Scientific keypad.
///
/// - Compact: scientific grid stacked above the Basic keypad.
/// - Regular: 6-column scientific grid beside the 4-column Basic keypad,
///   producing the wide 10-column layout for landscape/iPad.
struct ScientificKeypadView: View {
    let session: CalculatorSession
    let theme: CalculatorTheme
    var compact: Bool = true
    var onModeToggle: () -> Void = {}
    var onKeyFeedback: ((CalculatorKey) -> Void)?

    private let rows: [[CalculatorKey?]] = [
        [.leftParen, .rightParen, .mc, .mPlus, .mMinus, .mr],
        [.secondFunction, .xSquared, .xCubed, .xPowerY, .ePowerX, .tenPowerX],
        [.twoPowerX, .reciprocal, .sqrt, .cbrt, .yRootX, .ln],
        [.log10, .factorial, .sin, .cos, .tan, .sinh],
        [.cosh, .tanh, .log2, .logBaseY, .pi, .random],
        [.ee, .e, .toggleAngleUnit, nil, nil, nil]
    ]

    var body: some View {
        if compact {
            VStack(spacing: 10) {
                scientificGrid
                BasicKeypadView(
                    session: session,
                    theme: theme,
                    onModeToggle: onModeToggle,
                    onKeyFeedback: onKeyFeedback
                )
            }
        } else {
            HStack(alignment: .top, spacing: 10) {
                scientificGrid
                BasicKeypadView(
                    session: session,
                    theme: theme,
                    onModeToggle: onModeToggle,
                    onKeyFeedback: onKeyFeedback
                )
            }
        }
    }

    private var scientificGrid: some View {
        Grid(horizontalSpacing: 8, verticalSpacing: 8) {
            ForEach(rows.indices, id: \.self) { rowIndex in
                GridRow {
                    ForEach(rows[rowIndex].indices, id: \.self) { columnIndex in
                        if let key = rows[rowIndex][columnIndex] {
                            button(for: key)
                        } else {
                            Color.clear
                        }
                    }
                }
            }
        }
        .frame(maxHeight: .infinity)
    }

    private func button(for key: CalculatorKey) -> some View {
        let label = KeypadLabels.label(
            for: key,
            secondActive: session.isSecondActive,
            angleUnit: session.angleUnit
        )
        return CalculatorButton(
            title: label.title,
            accessibilityLabel: label.accessibilityLabel,
            role: .scientific,
            isActive: session.activeOperatorHighlight == key,
            isSecondActive: key == .secondFunction && session.isSecondActive,
            theme: theme,
            action: {
                session.press(key)
                onKeyFeedback?(key)
            }
        )
    }
}

private struct ScientificKeypadPreview: View {
    @State private var session = CalculatorSession()
    let colorScheme: ColorScheme
    let compact: Bool

    var body: some View {
        let theme = CalculatorTheme(colorScheme: colorScheme)
        ScientificKeypadView(session: session, theme: theme, compact: compact)
            .padding()
            .background(theme.background)
            .preferredColorScheme(colorScheme)
    }
}

#Preview("Scientific Portrait Dark") {
    ScientificKeypadPreview(colorScheme: .dark, compact: true)
}

#Preview("Scientific Portrait Light") {
    ScientificKeypadPreview(colorScheme: .light, compact: true)
}

#Preview("Scientific Landscape Dark") {
    ScientificKeypadPreview(colorScheme: .dark, compact: false)
}

#Preview("Scientific Landscape Light") {
    ScientificKeypadPreview(colorScheme: .light, compact: false)
}
