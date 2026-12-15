import Foundation
import XCTest
@testable import CalculatorCore

final class CalculatorSessionTests: XCTestCase {
    // MARK: - Editing

    @MainActor
    func testLivePreviewUpdatesWhileTyping() {
        let session = CalculatorSession()
        session.press(.digit(1))
        session.press(.digit(2))
        XCTAssertEqual(session.expressionText, "12")
        XCTAssertEqual(session.previewResult, "12")

        session.press(.add)
        session.press(.digit(3))
        XCTAssertEqual(session.expressionText, "12+3")
        XCTAssertEqual(session.previewResult, "15")
    }

    @MainActor
    func testOperatorReplacement() {
        let session = CalculatorSession()
        session.press(.digit(5))
        session.press(.add)
        session.press(.multiply)
        session.press(.digit(2))
        XCTAssertEqual(session.expressionText, "5×2")
        session.press(.equals)
        XCTAssertEqual(session.displayResult, "10")
    }

    @MainActor
    func testDuplicateDecimalPointGuard() {
        let session = CalculatorSession()
        session.press(.digit(1))
        session.press(.decimalPoint)
        session.press(.decimalPoint)
        session.press(.digit(2))
        XCTAssertEqual(session.expressionText, "1.2")
    }

    @MainActor
    func testTokenAwareBackspace() {
        let session = CalculatorSession()
        session.press(.sin)
        session.press(.digit(3))
        session.press(.digit(0))
        XCTAssertEqual(session.expressionText, "sin(30")

        session.press(.backspace)
        XCTAssertEqual(session.expressionText, "sin(3")
        session.press(.backspace)
        XCTAssertEqual(session.expressionText, "sin(")
        session.press(.backspace)
        XCTAssertEqual(session.expressionText, "")
    }

    @MainActor
    func testToggleSign() {
        let session = CalculatorSession()
        session.press(.digit(5))
        session.press(.add)
        session.press(.digit(3))
        session.press(.toggleSign)
        XCTAssertEqual(session.expressionText, "5+−3")

        session.press(.equals)
        XCTAssertEqual(session.displayResult, "2")

        session.press(.toggleSign)
        XCTAssertEqual(session.displayResult, "-2")
    }

    // MARK: - Equals behavior

    @MainActor
    func testPostEqualsFlow() {
        let session = CalculatorSession()
        session.press(.digit(2))
        session.press(.add)
        session.press(.digit(3))
        session.press(.equals)
        XCTAssertEqual(session.displayResult, "5")

        session.press(.add)
        session.press(.digit(4))
        session.press(.equals)
        XCTAssertEqual(session.displayResult, "9")
    }

    @MainActor
    func testRepeatEquals() {
        let session = CalculatorSession()
        session.press(.digit(2))
        session.press(.add)
        session.press(.digit(3))
        session.press(.equals)
        XCTAssertEqual(session.displayResult, "5")

        session.press(.equals)
        XCTAssertEqual(session.displayResult, "8")
        session.press(.equals)
        XCTAssertEqual(session.displayResult, "11")
    }

    @MainActor
    func testDigitAfterEqualsStartsFresh() {
        let session = CalculatorSession()
        session.press(.digit(2))
        session.press(.add)
        session.press(.digit(3))
        session.press(.equals)

        session.press(.digit(7))
        XCTAssertEqual(session.expressionText, "7")
        XCTAssertFalse(session.hasCommittedResult)
    }

    // MARK: - Modes and memory

    @MainActor
    func testSecondFunctionAndAngleUnit() {
        let session = CalculatorSession()
        XCTAssertEqual(session.angleUnit, .radians)

        session.press(.toggleAngleUnit)
        XCTAssertEqual(session.angleUnit, .degrees)

        session.press(.secondFunction)
        XCTAssertTrue(session.isSecondActive)
        session.press(.sin)
        XCTAssertEqual(session.expressionText, "asin(")
    }

    @MainActor
    func testDegreesEvaluation() {
        let session = CalculatorSession()
        session.press(.toggleAngleUnit)
        session.press(.sin)
        session.press(.digit(3))
        session.press(.digit(0))
        session.press(.equals)
        XCTAssertEqual(session.displayResult, "0.5")
    }

    @MainActor
    func testMemoryRegister() {
        let session = CalculatorSession()
        session.press(.digit(5))
        session.press(.mPlus)
        XCTAssertEqual(session.memoryValue?.asDouble, 5)

        session.press(.allClear)
        session.press(.mr)
        XCTAssertEqual(session.expressionText, "5")

        session.press(.mMinus)
        XCTAssertEqual(session.memoryValue?.asDouble, 0)

        session.press(.mc)
        XCTAssertNil(session.memoryValue)
    }

    // MARK: - Commit callback

    @MainActor
    func testCommitCallback() {
        let session = CalculatorSession()
        var events: [(String, String, CalculatorMode)] = []
        session.onCalculationCommitted = { events.append(($0, $1, $2)) }

        session.press(.digit(2))
        session.press(.add)
        session.press(.digit(3))
        session.press(.equals)

        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events.first?.0, "2+3")
        XCTAssertEqual(events.first?.1, "5")
        XCTAssertEqual(events.first?.2, .basic)
    }

    @MainActor
    func testCallbackDoesNotFireOnError() {
        let session = CalculatorSession()
        var count = 0
        session.onCalculationCommitted = { _, _, _ in count += 1 }

        session.press(.digit(1))
        session.press(.divide)
        session.press(.digit(0))
        session.press(.equals)

        XCTAssertTrue(session.isError)
        XCTAssertEqual(count, 0)
    }

    // MARK: - Clipboard and history

    @MainActor
    func testPasteSanitizesAndRejectsOversizedInput() {
        let session = CalculatorSession()
        session.paste("12 + 3")
        XCTAssertEqual(session.expressionText, "12 + 3")
        session.press(.equals)
        XCTAssertEqual(session.displayResult, "15")

        session.paste(String(repeating: "1", count: 501))
        XCTAssertEqual(session.expressionText, "")

        session.paste("not a calculation")
        XCTAssertEqual(session.expressionText, "")
    }

    @MainActor
    func testRestoreFromHistory() {
        let session = CalculatorSession()
        session.restore(expression: "2+3", result: "5", asExpression: true)
        XCTAssertEqual(session.expressionText, "2+3")
        session.press(.equals)
        XCTAssertEqual(session.displayResult, "5")

        session.restore(expression: "7×6", result: "42", asExpression: false)
        XCTAssertTrue(session.hasCommittedResult)
        XCTAssertEqual(session.displayResult, "42")

        session.press(.add)
        session.press(.digit(8))
        session.press(.equals)
        XCTAssertEqual(session.displayResult, "50")
    }
}
