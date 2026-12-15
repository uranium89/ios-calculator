import Foundation

/// A lexical token produced by ``ExpressionTokenizer``.
public enum CalcToken: Equatable, Sendable {
    case number(Decimal)
    case constant(Constant)
    case binaryOperator(BinaryOperator)
    case unaryFunction(UnaryFunction)
    case postfixOperator(PostfixOperator)
    case leftParen
    case rightParen

    /// Mathematical constants.
    public enum Constant: String, CaseIterable, Sendable {
        case pi
        case e
    }

    /// Infix operators, ordered by increasing precedence where relevant.
    public enum BinaryOperator: String, CaseIterable, Sendable {
        case add = "+"
        case subtract = "-"
        case multiply = "*"
        case divide = "/"
        case power = "^"
        case yRoot
        case logBase
        case ee
    }

    /// Prefix functions, including their inverse and hyperbolic variants.
    public enum UnaryFunction: String, CaseIterable, Sendable {
        case sin, cos, tan
        case asin, acos, atan
        case sinh, cosh, tanh
        case asinh, acosh, atanh
        case ln, log10, log2
        case sqrt, cbrt
        case exp, tenPow, twoPow
        case reciprocal, negate
    }

    /// Operators applied to a completed operand.
    public enum PostfixOperator: String, CaseIterable, Sendable {
        case percent
        case factorial
        case square
        case cube
    }
}
