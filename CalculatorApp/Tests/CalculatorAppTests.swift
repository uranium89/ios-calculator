import XCTest
@testable import CalculatorApp

final class CalculatorAppTests: XCTestCase {
    func testAppTargetLoads() {
        XCTAssertNotNil(ContentView())
    }
}
