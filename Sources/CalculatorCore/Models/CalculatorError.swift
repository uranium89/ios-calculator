import Foundation

/// Typed errors produced by the calculator engine.
public enum CalculatorError: Error, Equatable, Sendable {
    case divisionByZero
    case domainError
    case overflow
    case syntaxError
    case unbalancedParentheses
}

extension CalculatorError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .divisionByZero:
            return "Division by zero"
        case .domainError:
            return "Invalid input for this function"
        case .overflow:
            return "Result is too large"
        case .syntaxError:
            return "Invalid expression"
        case .unbalancedParentheses:
            return "Unbalanced parentheses"
        }
    }
}
