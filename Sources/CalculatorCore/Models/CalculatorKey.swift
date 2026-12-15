import Foundation

/// Which keypad configuration is active.
public enum CalculatorMode: String, Codable, CaseIterable, Sendable {
    case basic
    case scientific
}

/// Every intent the calculator UI can dispatch to ``CalculatorSession``.
public enum CalculatorKey: Equatable, Sendable {
    // Entry
    case digit(Int)
    case decimalPoint

    // Binary operators
    case add
    case subtract
    case multiply
    case divide
    case xPowerY
    case yRootX
    case logBaseY
    case ee

    // Commands
    case equals
    case percent
    case toggleSign
    case allClear
    case clearEntry
    case backspace
    case leftParen
    case rightParen

    // Memory
    case mc
    case mPlus
    case mMinus
    case mr

    // Modes
    case secondFunction
    case toggleAngleUnit

    // Scientific functions
    case xSquared
    case xCubed
    case ePowerX
    case tenPowerX
    case twoPowerX
    case reciprocal
    case sqrt
    case cbrt
    case ln
    case log10
    case log2
    case factorial
    case sin
    case cos
    case tan
    case asin
    case acos
    case atan
    case sinh
    case cosh
    case tanh
    case asinh
    case acosh
    case atanh

    // Constants
    case pi
    case e
    case random
}
