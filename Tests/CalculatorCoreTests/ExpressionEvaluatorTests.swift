import Foundation
import XCTest
@testable import CalculatorCore

final class ExpressionEvaluatorTests: XCTestCase {
    private let evaluator = ExpressionEvaluator()

    // MARK: - Helpers

    private func value(
        _ expression: String,
        angleUnit: AngleUnit = .radians,
        allowAutoClose: Bool = false,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws -> CalcValue {
        let result = evaluator.evaluate(expression, angleUnit: angleUnit, allowAutoClose: allowAutoClose)
        switch result {
        case .success(let value):
            return value
        case .failure(let error):
            XCTFail("Expected success for \(expression), got \(error)", file: file, line: line)
            throw error
        }
    }

    private func assertClose(
        _ expression: String,
        _ expected: Double,
        angleUnit: AngleUnit = .radians,
        allowAutoClose: Bool = false,
        accuracy: Double = 1e-9,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        do {
            let result = try value(expression, angleUnit: angleUnit, allowAutoClose: allowAutoClose, file: file, line: line)
            XCTAssertEqual(result.asDouble, expected, accuracy: accuracy, expression, file: file, line: line)
        } catch {
            // Failure already reported by `value`.
        }
    }

    private func assertError(
        _ expression: String,
        _ expected: CalculatorError,
        angleUnit: AngleUnit = .radians,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let result = evaluator.evaluate(expression, angleUnit: angleUnit)
        switch result {
        case .success(let value):
            XCTFail("Expected \(expected) for \(expression), got \(value)", file: file, line: line)
        case .failure(let error):
            XCTAssertEqual(error, expected, expression, file: file, line: line)
        }
    }

    // MARK: - Decimal arithmetic

    func testDecimalArithmeticIsExact() throws {
        let result = try value("0.1 + 0.2")
        guard case .decimal(let decimal) = result else {
            XCTFail("Expected a decimal result, got \(result)")
            return
        }
        XCTAssertEqual(decimal, Decimal(string: "0.3", locale: Locale(identifier: "en_US_POSIX"))!)
    }

    func testPEMDAS() {
        assertClose("2 + 3 * 4", 14)
        assertClose("(2 + 3) * 4", 20)
        assertClose("2 ^ 3 ^ 2", 512)
    }

    // MARK: - Contextual percent

    func testContextualPercent() {
        assertClose("100 + 10%", 110)
        assertClose("100 - 10%", 90)
        assertClose("100 * 10%", 10)
        assertClose("50%", 0.5)
    }

    // MARK: - Implicit multiplication

    func testImplicitMultiplication() {
        assertClose("2π", 2 * Double.pi)
        assertClose("2(3+4)", 14)
        assertClose("(1+2)(3+4)", 21)
    }

    // MARK: - Scientific functions

    func testScientificFunctions() {
        assertClose("sin(30)", 0.5, angleUnit: .degrees)
        assertClose("cos(90)", 0, angleUnit: .degrees)
        assertError("tan(90)", .domainError, angleUnit: .degrees)

        assertClose("sin(π/2)", 1)
        assertClose("asin(0.5)", 30, angleUnit: .degrees)
        assertClose("sinh(0)", 0)
        assertClose("ln(e)", 1)
        assertClose("log10(100)", 2)
        assertClose("log2(8)", 3)
        assertClose("5!", 120)
        assertClose("27^(1/3)", 3)
        assertClose("27 yroot 3", 3)
        assertClose("8 logbase 2", 3)
        assertClose("2 ee 3", 2000)
        assertClose("√(16)", 4)
        assertClose("∛(27)", 3)
    }

    // MARK: - Errors

    func testErrors() {
        assertError("1/0", .divisionByZero)
        assertError("√(-1)", .domainError)
        assertError("ln(0)", .domainError)
        assertError("(-1)!", .domainError)
        assertError("171!", .overflow)
        assertError("2 + (3", .unbalancedParentheses)
        assertError(
            String(repeating: "(", count: 65) + "1" + String(repeating: ")", count: 65),
            .syntaxError
        )
    }

    // MARK: - Live preview auto-close

    func testAutoCloseParentheses() {
        assertClose("2 + (3", 5, allowAutoClose: true)
    }
}
