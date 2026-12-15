import CalculatorCore
import Foundation

/// A short keycap title plus the spoken VoiceOver label.
struct KeypadLabel: Equatable {
    let title: String
    let accessibilityLabel: String
}

/// Pure mapping from calculator keys to displayed and spoken labels.
/// Kept free of SwiftUI so it is unit-testable.
enum KeypadLabels {
    static func label(
        for key: CalculatorKey,
        secondActive: Bool,
        angleUnit: AngleUnit
    ) -> KeypadLabel {
        switch key {
        case .digit(let value):
            return KeypadLabel(title: "\(value)", accessibilityLabel: "\(value)")
        case .decimalPoint:
            return KeypadLabel(title: ".", accessibilityLabel: "decimal point")
        case .add:
            return KeypadLabel(title: "+", accessibilityLabel: "plus")
        case .subtract:
            return KeypadLabel(title: "−", accessibilityLabel: "minus")
        case .multiply:
            return KeypadLabel(title: "×", accessibilityLabel: "multiply")
        case .divide:
            return KeypadLabel(title: "÷", accessibilityLabel: "divide")
        case .xPowerY:
            return KeypadLabel(title: "xʸ", accessibilityLabel: "x to the power of y")
        case .yRootX:
            return KeypadLabel(title: "ʸ√x", accessibilityLabel: "y root of x")
        case .logBaseY:
            return KeypadLabel(title: "logᵧ", accessibilityLabel: "log base y")
        case .ee:
            return KeypadLabel(title: "EE", accessibilityLabel: "exponent")
        case .equals:
            return KeypadLabel(title: "=", accessibilityLabel: "equals")
        case .percent:
            return KeypadLabel(title: "%", accessibilityLabel: "percent")
        case .toggleSign:
            return KeypadLabel(title: "±", accessibilityLabel: "plus or minus")
        case .allClear:
            return KeypadLabel(title: "AC", accessibilityLabel: "all clear")
        case .clearEntry:
            return KeypadLabel(title: "C", accessibilityLabel: "clear entry")
        case .backspace:
            return KeypadLabel(title: "⌫", accessibilityLabel: "backspace")
        case .leftParen:
            return KeypadLabel(title: "(", accessibilityLabel: "open parenthesis")
        case .rightParen:
            return KeypadLabel(title: ")", accessibilityLabel: "close parenthesis")
        case .mc:
            return KeypadLabel(title: "mc", accessibilityLabel: "memory clear")
        case .mPlus:
            return KeypadLabel(title: "m+", accessibilityLabel: "memory add")
        case .mMinus:
            return KeypadLabel(title: "m−", accessibilityLabel: "memory subtract")
        case .mr:
            return KeypadLabel(title: "mr", accessibilityLabel: "memory recall")
        case .secondFunction:
            return KeypadLabel(title: "2nd", accessibilityLabel: "second function")
        case .toggleAngleUnit:
            return KeypadLabel(
                title: angleUnit == .radians ? "Rad" : "Deg",
                accessibilityLabel: angleUnit == .radians ? "switch to degrees" : "switch to radians"
            )
        case .xSquared:
            return KeypadLabel(title: "x²", accessibilityLabel: "square")
        case .xCubed:
            return KeypadLabel(title: "x³", accessibilityLabel: "cube")
        case .ePowerX:
            return KeypadLabel(title: "eˣ", accessibilityLabel: "e to the power of x")
        case .tenPowerX:
            return KeypadLabel(title: "10ˣ", accessibilityLabel: "ten to the power of x")
        case .twoPowerX:
            return KeypadLabel(title: "2ˣ", accessibilityLabel: "two to the power of x")
        case .reciprocal:
            return KeypadLabel(title: "1/x", accessibilityLabel: "reciprocal")
        case .sqrt:
            return KeypadLabel(title: "√x", accessibilityLabel: "square root")
        case .cbrt:
            return KeypadLabel(title: "∛x", accessibilityLabel: "cube root")
        case .ln:
            return KeypadLabel(title: "ln", accessibilityLabel: "natural log")
        case .log10:
            return KeypadLabel(title: "log₁₀", accessibilityLabel: "log base ten")
        case .log2:
            return KeypadLabel(title: "log₂", accessibilityLabel: "log base two")
        case .factorial:
            return KeypadLabel(title: "x!", accessibilityLabel: "factorial")
        case .sin:
            return KeypadLabel(
                title: secondActive ? "sin⁻¹" : "sin",
                accessibilityLabel: secondActive ? "inverse sine" : "sine"
            )
        case .cos:
            return KeypadLabel(
                title: secondActive ? "cos⁻¹" : "cos",
                accessibilityLabel: secondActive ? "inverse cosine" : "cosine"
            )
        case .tan:
            return KeypadLabel(
                title: secondActive ? "tan⁻¹" : "tan",
                accessibilityLabel: secondActive ? "inverse tangent" : "tangent"
            )
        case .asin:
            return KeypadLabel(title: "sin⁻¹", accessibilityLabel: "inverse sine")
        case .acos:
            return KeypadLabel(title: "cos⁻¹", accessibilityLabel: "inverse cosine")
        case .atan:
            return KeypadLabel(title: "tan⁻¹", accessibilityLabel: "inverse tangent")
        case .sinh:
            return KeypadLabel(
                title: secondActive ? "sinh⁻¹" : "sinh",
                accessibilityLabel: secondActive ? "inverse hyperbolic sine" : "hyperbolic sine"
            )
        case .cosh:
            return KeypadLabel(
                title: secondActive ? "cosh⁻¹" : "cosh",
                accessibilityLabel: secondActive ? "inverse hyperbolic cosine" : "hyperbolic cosine"
            )
        case .tanh:
            return KeypadLabel(
                title: secondActive ? "tanh⁻¹" : "tanh",
                accessibilityLabel: secondActive ? "inverse hyperbolic tangent" : "hyperbolic tangent"
            )
        case .asinh:
            return KeypadLabel(title: "sinh⁻¹", accessibilityLabel: "inverse hyperbolic sine")
        case .acosh:
            return KeypadLabel(title: "cosh⁻¹", accessibilityLabel: "inverse hyperbolic cosine")
        case .atanh:
            return KeypadLabel(title: "tanh⁻¹", accessibilityLabel: "inverse hyperbolic tangent")
        case .pi:
            return KeypadLabel(title: "π", accessibilityLabel: "pi")
        case .e:
            return KeypadLabel(title: "e", accessibilityLabel: "Euler's number")
        case .random:
            return KeypadLabel(title: "Rand", accessibilityLabel: "random number")
        }
    }
}
