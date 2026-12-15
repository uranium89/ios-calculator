import Foundation

/// Evaluates calculator expressions with a hybrid `Decimal`/`Double` strategy:
/// exact base-10 arithmetic for `+`, `-`, `×`, `÷` and integral powers, and
/// `Double` for transcendental functions.
public struct ExpressionEvaluator: Sendable {
    public init() {}

    /// Tokenizes, parses and evaluates `input`.
    ///
    /// - Parameters:
    ///   - input: The expression text.
    ///   - angleUnit: Unit used by trigonometric functions.
    ///   - allowAutoClose: Whether trailing parentheses may be closed implicitly,
    ///     as done while typing a live preview.
    public func evaluate(
        _ input: String,
        angleUnit: AngleUnit = .radians,
        allowAutoClose: Bool = false
    ) -> Result<CalcValue, CalculatorError> {
        do {
            let tokens = try ExpressionTokenizer().tokenize(input)
            guard !tokens.isEmpty else { throw CalculatorError.syntaxError }
            let tree = try ExpressionParser().parse(tokens, allowAutoClose: allowAutoClose)
            let value = try evaluate(tree, angleUnit: angleUnit)
            guard let normalized = value.normalized() else { throw CalculatorError.domainError }
            return .success(normalized)
        } catch let error as CalculatorError {
            return .failure(error)
        } catch {
            return .failure(.syntaxError)
        }
    }

    /// Evaluates an already parsed expression tree.
    public func evaluate(_ node: ExprNode, angleUnit: AngleUnit = .radians) throws -> CalcValue {
        try evaluateNode(node, angleUnit: angleUnit)
    }

    // MARK: - AST evaluation

    private func evaluateNode(_ node: ExprNode, angleUnit: AngleUnit) throws -> CalcValue {
        switch node {
        case .number(let value):
            return .decimal(value)
        case .constant(let constant):
            switch constant {
            case .pi: return .double(Double.pi)
            case .e: return .double(M_E)
            }
        case .group(let inner):
            return try evaluateNode(inner, angleUnit: angleUnit)
        case .negate(let inner):
            return try negate(evaluateNode(inner, angleUnit: angleUnit))
        case .unary(let function, let inner):
            return try apply(function, to: evaluateNode(inner, angleUnit: angleUnit), angleUnit: angleUnit)
        case .postfix(let op, let inner):
            return try applyPostfix(op, to: evaluateNode(inner, angleUnit: angleUnit))
        case .binary(let op, let lhs, let rhs):
            if op == .add || op == .subtract, let percentNode = percentOperand(rhs) {
                let base = try evaluateNode(lhs, angleUnit: angleUnit)
                let percent = try evaluateNode(percentNode, angleUnit: angleUnit)
                let delta = try divide(try multiply(base, percent), .decimal(100))
                return op == .add ? try add(base, delta) : try subtract(base, delta)
            }
            let left = try evaluateNode(lhs, angleUnit: angleUnit)
            let right = try evaluateNode(rhs, angleUnit: angleUnit)
            return try apply(op, to: left, and: right)
        }
    }

    /// Unwraps `B` from `B%` (or `(B%)`) so `A + B%` can be evaluated as `A + A×B/100`.
    private func percentOperand(_ node: ExprNode) -> ExprNode? {
        switch node {
        case .postfix(let op, let inner) where op == .percent:
            return inner
        case .group(let inner):
            return percentOperand(inner)
        default:
            return nil
        }
    }

    // MARK: - Binary operators

    private func apply(_ op: CalcToken.BinaryOperator, to lhs: CalcValue, and rhs: CalcValue) throws -> CalcValue {
        switch op {
        case .add: return try add(lhs, rhs)
        case .subtract: return try subtract(lhs, rhs)
        case .multiply: return try multiply(lhs, rhs)
        case .divide: return try divide(lhs, rhs)
        case .power: return try power(lhs, rhs)
        case .yRoot: return try power(lhs, try divide(.decimal(1), rhs))
        case .logBase: return try logarithm(of: lhs, base: rhs)
        case .ee: return try ee(lhs, rhs)
        }
    }

    private func add(_ lhs: CalcValue, _ rhs: CalcValue) throws -> CalcValue {
        if case .decimal(let a) = lhs, case .decimal(let b) = rhs {
            return try decimalResult(a + b)
        }
        return try doubleResult(lhs.asDouble + rhs.asDouble)
    }

    private func subtract(_ lhs: CalcValue, _ rhs: CalcValue) throws -> CalcValue {
        if case .decimal(let a) = lhs, case .decimal(let b) = rhs {
            return try decimalResult(a - b)
        }
        return try doubleResult(lhs.asDouble - rhs.asDouble)
    }

    private func multiply(_ lhs: CalcValue, _ rhs: CalcValue) throws -> CalcValue {
        if case .decimal(let a) = lhs, case .decimal(let b) = rhs {
            return try decimalResult(a * b)
        }
        return try doubleResult(lhs.asDouble * rhs.asDouble)
    }

    private func divide(_ lhs: CalcValue, _ rhs: CalcValue) throws -> CalcValue {
        guard !rhs.isZero else { throw CalculatorError.divisionByZero }
        if case .decimal(let a) = lhs, case .decimal(let b) = rhs {
            return try decimalResult(a / b)
        }
        return try doubleResult(lhs.asDouble / rhs.asDouble)
    }

    private func power(_ base: CalcValue, _ exponent: CalcValue) throws -> CalcValue {
        if case .decimal(let decimalBase) = base {
            let e = exponent.asDouble
            if e == e.rounded(), e >= 0, e <= 64 {
                var result = Decimal(1)
                var remaining = Int(e)
                var factor = decimalBase
                while remaining > 0 {
                    if remaining % 2 == 1 {
                        result *= factor
                        guard !result.isNaN else { throw CalculatorError.overflow }
                    }
                    remaining /= 2
                    if remaining > 0 {
                        factor *= factor
                        guard !factor.isNaN else { throw CalculatorError.overflow }
                    }
                }
                return .decimal(result)
            }
        }

        let value = pow(base.asDouble, exponent.asDouble)
        guard value.isFinite else {
            if value.isNaN { throw CalculatorError.domainError }
            if base.isZero && exponent.asDouble < 0 { throw CalculatorError.divisionByZero }
            throw CalculatorError.overflow
        }
        return CalcValue.fromDouble(value) ?? .double(value)
    }

    private func logarithm(of value: CalcValue, base: CalcValue) throws -> CalcValue {
        let x = value.asDouble
        let b = base.asDouble
        guard x > 0, b > 0, b != 1 else { throw CalculatorError.domainError }
        let result: Double
        if b == 2 {
            result = log2(x)
        } else if b == 10 {
            result = log10(x)
        } else {
            result = log(x) / log(b)
        }
        return try doubleResult(snappedTrig(result))
    }

    private func ee(_ lhs: CalcValue, _ rhs: CalcValue) throws -> CalcValue {
        try doubleResult(lhs.asDouble * pow(10, rhs.asDouble))
    }

    // MARK: - Unary functions

    private func apply(
        _ function: CalcToken.UnaryFunction,
        to value: CalcValue,
        angleUnit: AngleUnit
    ) throws -> CalcValue {
        let x = value.asDouble

        switch function {
        case .sin:
            return try doubleResult(snapIfDegrees(sin(radians(from: x, in: angleUnit)), unit: angleUnit))
        case .cos:
            return try doubleResult(snapIfDegrees(cos(radians(from: x, in: angleUnit)), unit: angleUnit))
        case .tan:
            let raw = radians(from: x, in: angleUnit)
            let cosine = cos(raw)
            if abs(cosine) < (angleUnit == .degrees ? 1e-12 : 1e-15) {
                throw CalculatorError.domainError
            }
            return try doubleResult(snapIfDegrees(tan(raw), unit: angleUnit))
        case .asin:
            guard x >= -1, x <= 1 else { throw CalculatorError.domainError }
            return try angleResult(asin(x), unit: angleUnit)
        case .acos:
            guard x >= -1, x <= 1 else { throw CalculatorError.domainError }
            return try angleResult(acos(x), unit: angleUnit)
        case .atan:
            return try angleResult(atan(x), unit: angleUnit)
        case .sinh:
            return try doubleResult(sinh(x))
        case .cosh:
            return try doubleResult(cosh(x))
        case .tanh:
            return try doubleResult(tanh(x))
        case .asinh:
            return try doubleResult(asinh(x))
        case .acosh:
            guard x >= 1 else { throw CalculatorError.domainError }
            return try doubleResult(acosh(x))
        case .atanh:
            guard x > -1, x < 1 else { throw CalculatorError.domainError }
            return try doubleResult(atanh(x))
        case .ln:
            guard x > 0 else { throw CalculatorError.domainError }
            return try doubleResult(log(x))
        case .log10:
            guard x > 0 else { throw CalculatorError.domainError }
            return try doubleResult(log10(x))
        case .log2:
            guard x > 0 else { throw CalculatorError.domainError }
            return try doubleResult(log2(x))
        case .sqrt:
            guard x >= 0 else { throw CalculatorError.domainError }
            return try doubleResult(sqrt(x))
        case .cbrt:
            return try doubleResult(x < 0 ? -pow(-x, 1.0 / 3.0) : pow(x, 1.0 / 3.0))
        case .exp:
            return try doubleResult(exp(x))
        case .tenPow:
            return try doubleResult(pow(10, x))
        case .twoPow:
            return try doubleResult(pow(2, x))
        case .reciprocal:
            return try divide(.decimal(1), value)
        case .negate:
            return try negate(value)
        }
    }

    // MARK: - Postfix operators

    private func applyPostfix(_ op: CalcToken.PostfixOperator, to value: CalcValue) throws -> CalcValue {
        switch op {
        case .percent:
            return try divide(value, .decimal(100))
        case .factorial:
            return try factorial(value)
        case .square:
            return try multiply(value, value)
        case .cube:
            return try multiply(try multiply(value, value), value)
        }
    }

    private func factorial(_ value: CalcValue) throws -> CalcValue {
        let x = value.asDouble
        guard x >= 0, x == x.rounded() else { throw CalculatorError.domainError }
        guard x <= 170 else { throw CalculatorError.overflow }
        var result = 1.0
        var factor = 2.0
        while factor <= x {
            result *= factor
            factor += 1
        }
        return try doubleResult(result)
    }

    // MARK: - Helpers

    private func negate(_ value: CalcValue) throws -> CalcValue {
        switch value {
        case .decimal(let decimal):
            return .decimal(-decimal)
        case .double(let double):
            return try doubleResult(-double)
        }
    }

    private func decimalResult(_ value: Decimal) throws -> CalcValue {
        guard !value.isNaN else { throw CalculatorError.overflow }
        return .decimal(value)
    }

    private func doubleResult(_ value: Double) throws -> CalcValue {
        guard value.isFinite else {
            if value.isNaN { throw CalculatorError.domainError }
            throw CalculatorError.overflow
        }
        return CalcValue.fromDouble(value) ?? .double(value)
    }

    private func radians(from value: Double, in unit: AngleUnit) -> Double {
        unit == .degrees ? value * Double.pi / 180 : value
    }

    private func snapIfDegrees(_ value: Double, unit: AngleUnit) -> Double {
        unit == .degrees ? snappedTrig(value) : value
    }

    /// Removes floating point noise around common exact trig values.
    private func snappedTrig(_ value: Double) -> Double {
        let rounded = value.rounded()
        if abs(value - rounded) < 1e-12 { return rounded }
        let half = (value * 2).rounded() / 2
        if abs(value - half) < 1e-12 { return half }
        return value
    }

    private func angleResult(_ radians: Double, unit: AngleUnit) throws -> CalcValue {
        switch unit {
        case .degrees:
            return try doubleResult(snappedTrig(radians * 180 / Double.pi))
        case .radians:
            return try doubleResult(radians)
        }
    }
}
