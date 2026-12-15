import Foundation

/// Abstract syntax tree produced by ``ExpressionParser``.
public indirect enum ExprNode: Equatable, Sendable {
    case number(Decimal)
    case constant(CalcToken.Constant)
    case unary(CalcToken.UnaryFunction, ExprNode)
    case negate(ExprNode)
    case binary(CalcToken.BinaryOperator, ExprNode, ExprNode)
    case postfix(CalcToken.PostfixOperator, ExprNode)
    case group(ExprNode)
}

/// Parses a token stream into an ``ExprNode`` tree using standard
/// calculator precedence:
/// `()` > postfix (`!`, `%`, `²`, `³`) > unary prefix/functions >
/// `^`/`yroot`/`logbase`/`ee` (right-associative) > `×`/`÷` > `+`/`-`.
public struct ExpressionParser: Sendable {
    /// Maximum number of nested parentheses accepted.
    public static let maximumNestingDepth = 64

    public init() {}

    /// Parses `tokens`.
    ///
    /// - Parameter allowAutoClose: When `true`, trailing unclosed parentheses
    ///   are closed implicitly (used for live previews).
    public func parse(_ tokens: [CalcToken], allowAutoClose: Bool = false) throws -> ExprNode {
        var tokens = tokens

        if allowAutoClose {
            let balance = tokens.reduce(0) { partial, token -> Int in
                switch token {
                case .leftParen: return partial + 1
                case .rightParen: return partial - 1
                default: return partial
                }
            }
            if balance < 0 {
                throw CalculatorError.unbalancedParentheses
            }
            if balance > 0 {
                tokens.append(contentsOf: Array(repeating: CalcToken.rightParen, count: balance))
            }
        }

        var parser = TokenParser(tokens: tokens)
        let node = try parser.parseExpression(depth: 0)
        guard parser.isAtEnd else {
            throw CalculatorError.syntaxError
        }
        return node
    }
}

// MARK: - Recursive descent

private struct TokenParser {
    let tokens: [CalcToken]
    var index = 0

    var current: CalcToken? {
        index < tokens.count ? tokens[index] : nil
    }

    var isAtEnd: Bool {
        index >= tokens.count
    }

    @discardableResult
    mutating func advance() -> CalcToken? {
        guard let token = current else { return nil }
        index += 1
        return token
    }

    mutating func parseExpression(depth: Int) throws -> ExprNode {
        var node = try parseTerm(depth: depth)
        while let token = current, case .binaryOperator(let op) = token, op == .add || op == .subtract {
            advance()
            let rhs = try parseTerm(depth: depth)
            node = .binary(op, node, rhs)
        }
        return node
    }

    mutating func parseTerm(depth: Int) throws -> ExprNode {
        var node = try parsePower(depth: depth)
        while let token = current, case .binaryOperator(let op) = token, op == .multiply || op == .divide {
            advance()
            let rhs = try parsePower(depth: depth)
            node = .binary(op, node, rhs)
        }
        return node
    }

    mutating func parsePower(depth: Int) throws -> ExprNode {
        let lhs = try parseUnary(depth: depth)
        if let token = current, case .binaryOperator(let op) = token,
           op == .power || op == .yRoot || op == .logBase || op == .ee {
            advance()
            let rhs = try parsePower(depth: depth)
            return .binary(op, lhs, rhs)
        }
        return lhs
    }

    mutating func parseUnary(depth: Int) throws -> ExprNode {
        guard let token = current else {
            throw CalculatorError.syntaxError
        }
        switch token {
        case .binaryOperator(.subtract):
            advance()
            return .negate(try parseUnary(depth: depth))
        case .binaryOperator(.add):
            advance()
            return try parseUnary(depth: depth)
        case .unaryFunction(let function):
            advance()
            return .unary(function, try parseUnary(depth: depth))
        default:
            return try parsePostfix(depth: depth)
        }
    }

    mutating func parsePostfix(depth: Int) throws -> ExprNode {
        var node = try parsePrimary(depth: depth)
        while let token = current, case .postfixOperator(let op) = token {
            advance()
            node = .postfix(op, node)
        }
        return node
    }

    mutating func parsePrimary(depth: Int) throws -> ExprNode {
        guard let token = current else {
            throw CalculatorError.syntaxError
        }
        switch token {
        case .number(let value):
            advance()
            return .number(value)
        case .constant(let constant):
            advance()
            return .constant(constant)
        case .leftParen:
            advance()
            let newDepth = depth + 1
            guard newDepth <= ExpressionParser.maximumNestingDepth else {
                throw CalculatorError.syntaxError
            }
            let inner = try parseExpression(depth: newDepth)
            guard case .rightParen? = current else {
                throw CalculatorError.unbalancedParentheses
            }
            advance()
            return .group(inner)
        case .rightParen:
            throw CalculatorError.unbalancedParentheses
        default:
            throw CalculatorError.syntaxError
        }
    }
}
