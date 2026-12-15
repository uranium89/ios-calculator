import CalculatorCore
import SwiftUI

/// Standard 4×5 iOS Basic keypad.
struct BasicKeypadView: View {
    let session: CalculatorSession
    let theme: CalculatorTheme
    var onModeToggle: () -> Void = {}
    var onKeyFeedback: ((CalculatorKey) -> Void)?

    private var clearKey: CalculatorKey {
        session.expressionText.isEmpty ? .allClear : .backspace
    }

    private var rows: [[CalculatorKey?]] {
        [
            [clearKey, .toggleSign, .percent, .divide],
            [.digit(7), .digit(8), .digit(9), .multiply],
            [.digit(4), .digit(5), .digit(6), .subtract],
            [.digit(1), .digit(2), .digit(3), .add],
            [nil, .digit(0), .decimalPoint, .equals]
        ]
    }

    var body: some View {
        VStack(spacing: 10) {
            ForEach(rows.indices, id: \.self) { rowIndex in
                HStack(spacing: 10) {
                    ForEach(rows[rowIndex].indices, id: \.self) { columnIndex in
                        if let key = rows[rowIndex][columnIndex] {
                            button(for: key)
                        } else {
                            modeButton
                        }
                    }
                }
                .frame(maxHeight: .infinity)
            }
        }
    }

    private var modeButton: some View {
        CalculatorButton(
            title: session.mode == .basic ? "Sci" : "123",
            accessibilityLabel: session.mode == .basic ? "show scientific keypad" : "show basic keypad",
            role: .function,
            theme: theme,
            action: onModeToggle
        )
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
            role: role(for: key),
            isActive: session.activeOperatorHighlight == key,
            theme: theme,
            action: {
                session.press(key)
                onKeyFeedback?(key)
            }
        )
    }

    private func role(for key: CalculatorKey) -> CalculatorButton.Role {
        switch key {
        case .add, .subtract, .multiply, .divide, .equals:
            return .arithmeticOperator
        case .digit, .decimalPoint:
            return .digit
        default:
            return .function
        }
    }
}

private struct BasicKeypadPreview: View {
    @State private var session = CalculatorSession()
    let colorScheme: ColorScheme

    var body: some View {
        let theme = CalculatorTheme(colorScheme: colorScheme)
        BasicKeypadView(session: session, theme: theme)
            .aspectRatio(0.75, contentMode: .fit)
            .padding()
            .background(theme.background)
            .preferredColorScheme(colorScheme)
    }
}

#Preview("Basic Dark") {
    BasicKeypadPreview(colorScheme: .dark)
}

#Preview("Basic Light") {
    BasicKeypadPreview(colorScheme: .light)
}
