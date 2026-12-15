import Foundation
import XCTest
@testable import CalculatorCore

final class NumberFormatterTests: XCTestCase {
    private let formatter = NumberFormatterService()

    func testGroupsThousandsAndTrimsZeros() {
        XCTAssertEqual(formatter.string(from: .decimal(Decimal(string: "1234.560")!)), "1,234.56")
        XCTAssertEqual(formatter.string(from: .decimal(Decimal(string: "1234.5")!)), "1,234.5")
        XCTAssertEqual(formatter.string(from: .decimal(Decimal(string: "1000000")!)), "1,000,000")
    }

    func testAvoidsFloatingPointNoise() {
        XCTAssertEqual(formatter.string(from: .double(0.30000000000000004)), "0.3")

        let result = ExpressionEvaluator().evaluate("0.1 + 0.2")
        guard case .success(let value) = result else {
            XCTFail("Expected a successful evaluation")
            return
        }
        XCTAssertEqual(formatter.string(from: value), "0.3")
    }

    func testScientificNotation() {
        XCTAssertEqual(formatter.string(from: .decimal(Decimal(string: "1234567890")!)), "1.23456789e9")
        XCTAssertEqual(formatter.string(from: .decimal(Decimal(string: "0.0000000001")!)), "1e-10")
    }

    func testNegativeAndZero() {
        XCTAssertEqual(formatter.string(from: .decimal(Decimal(string: "-1234.5")!)), "-1,234.5")
        XCTAssertEqual(formatter.string(from: .decimal(0)), "0")
        XCTAssertEqual(formatter.string(from: .double(-0.0)), "0")
    }
}
