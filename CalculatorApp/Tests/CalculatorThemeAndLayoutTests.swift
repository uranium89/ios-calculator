import CalculatorCore
import SwiftUI
import XCTest
@testable import CalculatorApp

final class CalculatorThemeAndLayoutTests: XCTestCase {
    func testSecondFunctionLabelsSwap() {
        XCTAssertEqual(KeypadLabels.label(for: .sin, secondActive: false, angleUnit: .radians).title, "sin")
        XCTAssertEqual(KeypadLabels.label(for: .sin, secondActive: true, angleUnit: .radians).title, "sin⁻¹")
        XCTAssertEqual(KeypadLabels.label(for: .cos, secondActive: true, angleUnit: .radians).title, "cos⁻¹")
        XCTAssertEqual(KeypadLabels.label(for: .tan, secondActive: true, angleUnit: .radians).title, "tan⁻¹")
        XCTAssertEqual(KeypadLabels.label(for: .cosh, secondActive: false, angleUnit: .radians).title, "cosh")
        XCTAssertEqual(KeypadLabels.label(for: .cosh, secondActive: true, angleUnit: .radians).title, "cosh⁻¹")
        XCTAssertEqual(KeypadLabels.label(for: .tanh, secondActive: true, angleUnit: .radians).title, "tanh⁻¹")
    }

    func testAngleUnitLabels() {
        XCTAssertEqual(KeypadLabels.label(for: .toggleAngleUnit, secondActive: false, angleUnit: .radians).title, "Rad")
        XCTAssertEqual(KeypadLabels.label(for: .toggleAngleUnit, secondActive: false, angleUnit: .degrees).title, "Deg")
    }

    func testOperatorAndDigitLabels() {
        XCTAssertEqual(KeypadLabels.label(for: .add, secondActive: false, angleUnit: .radians).title, "+")
        XCTAssertEqual(KeypadLabels.label(for: .multiply, secondActive: false, angleUnit: .radians).title, "×")
        XCTAssertEqual(KeypadLabels.label(for: .divide, secondActive: false, angleUnit: .radians).title, "÷")
        XCTAssertEqual(KeypadLabels.label(for: .digit(7), secondActive: false, angleUnit: .radians).title, "7")
        XCTAssertEqual(KeypadLabels.label(for: .backspace, secondActive: false, angleUnit: .radians).title, "⌫")
    }

    func testAccessibilityLabelsAreDescriptive() {
        XCTAssertEqual(KeypadLabels.label(for: .divide, secondActive: false, angleUnit: .radians).accessibilityLabel, "divide")
        XCTAssertEqual(KeypadLabels.label(for: .toggleSign, secondActive: false, angleUnit: .radians).accessibilityLabel, "plus or minus")
        XCTAssertEqual(KeypadLabels.label(for: .leftParen, secondActive: false, angleUnit: .radians).accessibilityLabel, "open parenthesis")
    }

    func testAppearanceModeMapping() {
        XCTAssertNil(AppearanceMode.system.colorScheme)
        XCTAssertEqual(AppearanceMode.dark.colorScheme, .dark)
        XCTAssertEqual(AppearanceMode.light.colorScheme, .light)
        XCTAssertEqual(AppearanceMode.allCases.map(\.label), ["System", "Dark", "Light"])
    }
}
