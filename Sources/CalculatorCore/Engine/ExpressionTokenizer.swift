import Foundation

/// Converts a calculator expression string into a stream of ``CalcToken`` values.
///
/// The tokenizer accepts the canonical calculator notation used by the app
/// (digits, `+ - * / ^`, parentheses, `%`, `!`, `²`, `³`, `√`, `∛`, `π`),
/// function names such as `sin`, `ln` or `log10`, and the infix words
/// `yroot`, `logbase` and `ee`. Implicit multiplication is inserted between
/// adjacent values, so `2(3)`, `2π` and `(2)(3)` all tokenize as products.
public struct ExpressionTokenizer: Sendable {
    /// Maximum number of tokens accepted for a single expression.
    public static let maximumTokenCount = 500

    public init() {}

    /// Tokenizes `input`, throwing ``CalculatorError/syntaxError`` for
    /// unrecognized characters or malformed numbers.
    public func tokenize(_ input: String) throws -> [CalcToken] {
        let characters = Array(input)
        var index = 0
        var tokens: [CalcToken] = []

        while index < characters.count {
            let character = characters[index]

            if character.isWhitespace {
                index += 1
                continue
            }

            if character.isNumber || character == "." {
                let (token, nextIndex) = try numberToken(characters, from: index)
                tokens.append(token)
                index = nextIndex
                continue
            }

            if character == "π" {
                tokens.append(.constant(.pi))
                index += 1
                continue
            }

            if character.isASCII && character.isLetter {
                let remaining = String(characters[index...]).lowercased()
                guard let match = Self.words.first(where: { remaining.hasPrefix($0.word) }) else {
                    throw CalculatorError.syntaxError
                }
                tokens.append(match.token)
                index += match.word.count
                continue
            }

            switch character {
            case "(":
                tokens.append(.leftParen)
            case ")":
                tokens.append(.rightParen)
            case "+":
                tokens.append(.binaryOperator(.add))
            case "-", "−":
                tokens.append(.binaryOperator(.subtract))
            case "*", "×", "·":
                tokens.append(.binaryOperator(.multiply))
            case "/", "÷":
                tokens.append(.binaryOperator(.divide))
            case "^":
                tokens.append(.binaryOperator(.power))
            case "%":
                tokens.append(.postfixOperator(.percent))
            case "!":
                tokens.append(.postfixOperator(.factorial))
            case "²":
                tokens.append(.postfixOperator(.square))
            case "³":
                tokens.append(.postfixOperator(.cube))
            case "√":
                tokens.append(.unaryFunction(.sqrt))
            case "∛":
                tokens.append(.unaryFunction(.cbrt))
            default:
                throw CalculatorError.syntaxError
            }
            index += 1
        }

        let expanded = Self.insertingImplicitMultiplication(tokens)
        guard expanded.count <= Self.maximumTokenCount else {
            throw CalculatorError.syntaxError
        }
        return expanded
    }

    // MARK: - Numbers

    private func numberToken(_ characters: [Character], from start: Int) throws -> (CalcToken, Int) {
        var index = start
        var lexeme = ""

        while index < characters.count, characters[index].isNumber || characters[index] == "." {
            lexeme.append(characters[index])
            index += 1
        }

        if index < characters.count, characters[index] == "E" || characters[index] == "e" {
            var lookahead = index + 1
            var exponent = String(characters[index])
            if lookahead < characters.count, characters[lookahead] == "+" || characters[lookahead] == "-" {
                exponent.append(characters[lookahead])
                lookahead += 1
            }
            if lookahead < characters.count, characters[lookahead].isNumber {
                while lookahead < characters.count, characters[lookahead].isNumber {
                    exponent.append(characters[lookahead])
                    lookahead += 1
                }
                lexeme += exponent
                index = lookahead
            }
        }

        if lexeme.hasPrefix(".") {
            lexeme = "0" + lexeme
        }
        if lexeme.hasSuffix(".") {
            lexeme = String(lexeme.dropLast())
        }

        guard !lexeme.isEmpty,
              let value = Decimal(string: lexeme, locale: Locale(identifier: "en_US_POSIX")) else {
            throw CalculatorError.syntaxError
        }
        return (.number(value), index)
    }

    // MARK: - Implicit multiplication

    private static func insertingImplicitMultiplication(_ tokens: [CalcToken]) -> [CalcToken] {
        var result: [CalcToken] = []
        for token in tokens {
            if let previous = result.last, endsValue(previous), startsValue(token) {
                result.append(.binaryOperator(.multiply))
            }
            result.append(token)
        }
        return result
    }

    private static func endsValue(_ token: CalcToken) -> Bool {
        switch token {
        case .number, .constant, .rightParen, .postfixOperator:
            return true
        default:
            return false
        }
    }

    private static func startsValue(_ token: CalcToken) -> Bool {
        switch token {
        case .number, .constant, .leftParen, .unaryFunction:
            return true
        default:
            return false
        }
    }

    // MARK: - Words

    private struct WordMatch: Sendable {
        let word: String
        let token: CalcToken
    }

    /// Longest words first so `sinh` wins over `sin` and `ee` over `e`.
    private static let words: [WordMatch] = [
        WordMatch(word: "reciprocal", token: .unaryFunction(.reciprocal)),
        WordMatch(word: "logbase", token: .binaryOperator(.logBase)),
        WordMatch(word: "yroot", token: .binaryOperator(.yRoot)),
        WordMatch(word: "asinh", token: .unaryFunction(.asinh)),
        WordMatch(word: "acosh", token: .unaryFunction(.acosh)),
        WordMatch(word: "atanh", token: .unaryFunction(.atanh)),
        WordMatch(word: "tenpow", token: .unaryFunction(.tenPow)),
        WordMatch(word: "twopow", token: .unaryFunction(.twoPow)),
        WordMatch(word: "negate", token: .unaryFunction(.negate)),
        WordMatch(word: "sinh", token: .unaryFunction(.sinh)),
        WordMatch(word: "cosh", token: .unaryFunction(.cosh)),
        WordMatch(word: "tanh", token: .unaryFunction(.tanh)),
        WordMatch(word: "asin", token: .unaryFunction(.asin)),
        WordMatch(word: "acos", token: .unaryFunction(.acos)),
        WordMatch(word: "atan", token: .unaryFunction(.atan)),
        WordMatch(word: "log10", token: .unaryFunction(.log10)),
        WordMatch(word: "log2", token: .unaryFunction(.log2)),
        WordMatch(word: "sqrt", token: .unaryFunction(.sqrt)),
        WordMatch(word: "cbrt", token: .unaryFunction(.cbrt)),
        WordMatch(word: "sin", token: .unaryFunction(.sin)),
        WordMatch(word: "cos", token: .unaryFunction(.cos)),
        WordMatch(word: "tan", token: .unaryFunction(.tan)),
        WordMatch(word: "log", token: .unaryFunction(.log10)),
        WordMatch(word: "exp", token: .unaryFunction(.exp)),
        WordMatch(word: "ln", token: .unaryFunction(.ln)),
        WordMatch(word: "pi", token: .constant(.pi)),
        WordMatch(word: "ee", token: .binaryOperator(.ee)),
        WordMatch(word: "e", token: .constant(.e))
    ]
}
