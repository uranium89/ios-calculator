import SwiftUI

/// A single calculator key. Purely presentational: tapping runs `action`.
struct CalculatorButton: View {
    enum Role {
        case digit
        case function
        case arithmeticOperator
        case scientific
    }

    let title: String
    var accessibilityLabel: String?
    var accessibilityHint: String?
    var role: Role = .digit
    var isActive: Bool = false
    var isSecondActive: Bool = false
    /// 1 renders a circle, anything wider renders a capsule.
    var span: Int = 1
    let theme: CalculatorTheme
    let action: () -> Void

    @ScaledMetric(relativeTo: .title) private var titleSize: CGFloat = 28

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: titleSize, weight: .regular, design: .rounded))
                .minimumScaleFactor(0.4)
                .lineLimit(1)
                .foregroundStyle(isActive || isSecondActive ? theme.activeOperatorForeground : foreground)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(isActive || isSecondActive ? theme.activeOperatorBackground : background)
                .clipShape(shape)
                .contentShape(shape)
        }
        .buttonStyle(CalculatorButtonPressStyle())
        .accessibilityLabel(Text(accessibilityLabel ?? title))
        .accessibilityHint(Text(accessibilityHint ?? ""))
    }

    private var shape: AnyShape {
        span > 1 ? AnyShape(Capsule()) : AnyShape(Circle())
    }

    private var background: Color {
        switch role {
        case .digit: theme.digitButtonBackground
        case .function: theme.functionButtonBackground
        case .arithmeticOperator: theme.operatorButtonBackground
        case .scientific: theme.scientificButtonBackground
        }
    }

    private var foreground: Color {
        switch role {
        case .digit: theme.digitButtonForeground
        case .function: theme.functionButtonForeground
        case .arithmeticOperator: theme.operatorButtonForeground
        case .scientific: theme.scientificButtonForeground
        }
    }
}

/// Scale/opacity press feedback that respects Reduce Motion.
struct CalculatorButtonPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        CalculatorButtonPressBody(configuration: configuration)
    }
}

private struct CalculatorButtonPressBody: View {
    let configuration: CalculatorButtonPressStyle.Configuration
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        configuration.label
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.94 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

#Preview("Buttons") {
    let theme = CalculatorTheme(colorScheme: .dark)
    HStack {
        CalculatorButton(title: "7", role: .digit, theme: theme) {}
        CalculatorButton(title: "×", role: .arithmeticOperator, theme: theme) {}
        CalculatorButton(title: "AC", role: .function, theme: theme) {}
        CalculatorButton(title: "sin", role: .scientific, theme: theme) {}
    }
    .frame(height: 70)
    .padding()
    .background(theme.background)
}
