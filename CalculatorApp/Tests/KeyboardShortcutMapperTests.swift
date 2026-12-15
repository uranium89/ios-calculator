import CalculatorCore
import SwiftUI
import XCTest
@testable import CalculatorApp

final class KeyboardShortcutMapperTests: XCTestCase {
    func testDigitsAndDecimalPoint() {
        for digit in 0...9 {
            XCTAssertEqual(
                KeyboardShortcutMapper.action(for: KeyEquivalent(Character("\(digit)")), modifiers: []),
                .key(.digit(digit))
            )
        }
        XCTAssertEqual(KeyboardShortcutMapper.action(for: ".", modifiers: []), .key(.decimalPoint))
    }

    func testOperators() {
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "+", modifiers: []), .key(.add))
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "-", modifiers: []), .key(.subtract))
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "*", modifiers: []), .key(.multiply))
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "/", modifiers: []), .key(.divide))
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "^", modifiers: []), .key(.xPowerY))
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "%", modifiers: []), .key(.percent))
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "(", modifiers: []), .key(.leftParen))
        XCTAssertEqual(KeyboardShortcutMapper.action(for: ")", modifiers: []), .key(.rightParen))
    }

    func testReturnBackspaceEscape() {
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "\r", modifiers: []), .key(.equals))
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "=", modifiers: []), .key(.equals))
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "\u{7F}", modifiers: []), .key(.backspace))
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "\u{1B}", modifiers: []), .key(.allClear))
    }

    func testCommandShortcuts() {
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "c", modifiers: .command), .copyResult)
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "v", modifiers: .command), .paste)
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "h", modifiers: .command), .toggleHistory)
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "1", modifiers: .command), .setMode(.basic))
        XCTAssertEqual(KeyboardShortcutMapper.action(for: "2", modifiers: .command), .setMode(.scientific))
    }

    func testUnmappedKeys() {
        XCTAssertNil(KeyboardShortcutMapper.action(for: "q", modifiers: []))
        XCTAssertNil(KeyboardShortcutMapper.action(for: "7", modifiers: .command))
        XCTAssertNil(KeyboardShortcutMapper.action(for: "x", modifiers: .control))
    }
}
