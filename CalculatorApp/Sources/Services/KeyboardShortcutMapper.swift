import CalculatorCore
import SwiftUI

/// App-level action produced by a hardware keyboard shortcut.
enum KeyboardAction: Equatable {
    case key(CalculatorKey)
    case copyResult
    case paste
    case toggleHistory
    case setMode(CalculatorMode)
}

/// Pure mapping from SwiftUI key presses to calculator actions, so the
/// hardware keyboard behavior is unit-testable without a keyboard.
struct KeyboardShortcutMapper {
    static func action(for key: KeyEquivalent, modifiers: EventModifiers) -> KeyboardAction? {
        if modifiers.contains(.command) {
            switch key.character {
            case "c", "C":
                return .copyResult
            case "v", "V":
                return .paste
            case "h", "H":
                return .toggleHistory
            case "1":
                return .setMode(.basic)
            case "2":
                return .setMode(.scientific)
            default:
                return nil
            }
        }

        if modifiers.contains(.control) || modifiers.contains(.option) {
            return nil
        }

        switch key.character {
        case "0"..."9":
            return key.character.wholeNumberValue.map { .key(.digit($0)) }
        case ".":
            return .key(.decimalPoint)
        case "+":
            return .key(.add)
        case "-":
            return .key(.subtract)
        case "*":
            return .key(.multiply)
        case "/":
            return .key(.divide)
        case "(":
            return .key(.leftParen)
        case ")":
            return .key(.rightParen)
        case "%":
            return .key(.percent)
        case "^":
            return .key(.xPowerY)
        case "=", "\r":
            return .key(.equals)
        case "\u{7F}", "\u{8}":
            return .key(.backspace)
        case "\u{1B}":
            return .key(.allClear)
        case "!":
            return .key(.factorial)
        default:
            return nil
        }
    }
}
